import 'dart:isolate';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/network/source_headers.dart';
import '../../../core/security/secure_vault.dart';
import '../../../core/utils/app_log.dart';
import '../../../core/utils/name_normalizer.dart';
import '../../sources/data/drift_playlist_importer.dart';
import '../../sources/data/xtream_api.dart';
import '../../sources/domain/playlist_importer.dart';
import '../../sources/domain/xtream_server.dart';
import '../domain/series_repository.dart';
import 'series_entry.dart';
import 'xtream_vod_catalog.dart';
import 'xtream_vod_info_fetcher.dart';

/// Lit la réponse de `get_series_info` d'une série. Lève une exception en
/// cas d'échec (réseau, coffre, série inconnue) : elle ne doit porter
/// aucune URL (ADR 0002).
typedef SeriesInfoFetcher = Future<String> Function(TvSeries series);

/// Détails et épisodes des séries Xtream (RG10), gardés
/// [seriesDetailsTtl] en base.
///
/// - Source Xtream : les épisodes de la série sont remplacés par ceux de
///   `get_series_info` (URL `/series/{id}.{ext}`, sans identifiants).
/// - Playlist M3U générée par un serveur Xtream : les épisodes restent ceux
///   de la playlist ; ceux que `get_series_info` connaît (même numéro de
///   flux) prennent son titre, sa vignette, sa durée, sa saison et son
///   numéro.
///
/// Le résumé de chaque épisode va dans `vod_details`, sur la clé stable
/// source + URL.
final class DriftSeriesDetailsRepository implements SeriesDetailsRepository {
  DriftSeriesDetailsRepository(
    this._db, {
    required this._fetchInfo,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final SeriesInfoFetcher _fetchInfo;
  final DateTime Function() _clock;

  /// Chargements en cours, par série : deux ouvertures rapprochées de la
  /// fiche partagent le même appel.
  final Map<int, Future<void>> _loading = {};

  @override
  Future<void> refresh(TvSeries series) {
    final xtreamId = series.xtreamId;
    if (xtreamId == null) return Future.value();
    final now = _clock().toUtc();
    final updated = series.detailsUpdatedAt;
    if (updated != null && now.difference(updated) < seriesDetailsTtl) {
      return Future.value();
    }
    return _loading[series.id] ??= _load(series, xtreamId, now).whenComplete(
      () {
        _loading.remove(series.id);
      },
    );
  }

  Future<void> _load(TvSeries series, String xtreamId, DateTime now) async {
    try {
      final body = await _fetchInfo(series);
      final info = parseSeriesInfo(body, seriesId: xtreamId);
      if (info == null) {
        AppLog.warning('Détails de la série illisibles');
        return;
      }
      await _save(series, info, now);
    } on Object catch (error) {
      // Hors ligne ou serveur en échec : la base garde ce qu'elle a.
      AppLog.warning('Détails de la série indisponibles', error: error);
    }
  }

  Future<void> _save(TvSeries series, SeriesInfo info, DateTime now) =>
      _db.transaction(() async {
        final source = await (_db.select(
          _db.sources,
        )..where((s) => s.id.equals(series.sourceId))).getSingleOrNull();
        if (source == null) return;
        final details = info.series;
        await (_db.update(
          _db.series,
        )..where((t) => t.id.equals(series.id))).write(
          SeriesCompanion(
            affiche: _present(details.poster),
            fond: _present(details.backdrop),
            synopsis: _present(details.synopsis),
            casting: _present(details.cast),
            annee: _present(details.year),
            note: _present(details.rating),
            genres: _present(details.genre),
            detailsMajLe: Value(now),
          ),
        );
        final List<(String, EpisodeEntry)> saved;
        if (source.type == SourceKind.xtream) {
          await (_db.delete(_db.vodItems)..where(
                (v) =>
                    v.seriesId.equals(series.id) &
                    v.type.equalsValue(VodKind.episode),
              ))
              .go();
          await _db.batch(
            (batch) => batch.insertAll(_db.vodItems, [
              for (final (i, episode) in info.episodes.indexed)
                episodeRow(series.sourceId, series.id, i, episode),
            ]),
          );
          saved = [for (final episode in info.episodes) (episode.url, episode)];
        } else {
          saved = await _mergeIntoPlaylist(series, info.episodes);
        }
        await _db.batch((batch) {
          for (final (url, episode) in saved) {
            final synopsis = episode.synopsis;
            if (synopsis == null) continue;
            batch.insert(
              _db.vodDetails,
              VodDetailsCompanion.insert(
                sourceId: series.sourceId,
                streamUrl: url,
                synopsis: Value(synopsis),
                dureeS: Value(episode.durationSeconds),
                note: Value(episode.rating),
                majLe: now,
              ),
              mode: InsertMode.insertOrReplace,
            );
          }
        });
      });

  /// Complète les épisodes de la playlist par ceux de `get_series_info`,
  /// rapprochés par numéro de flux ; renvoie ceux qui ont trouvé leur
  /// pendant, avec l'URL de la playlist.
  Future<List<(String, EpisodeEntry)>> _mergeIntoPlaylist(
    TvSeries series,
    List<EpisodeEntry> episodes,
  ) async {
    final items = _db.vodItems;
    final rows =
        await (_db.selectOnly(items)
              ..addColumns([items.id, items.streamUrl])
              ..where(
                items.seriesId.equals(series.id) &
                    items.type.equalsValue(VodKind.episode),
              ))
            .get();
    final byStream = <String, (int, String)>{
      for (final row in rows)
        ?xtreamStreamId(row.read(items.streamUrl)!): (
          row.read(items.id)!,
          row.read(items.streamUrl)!,
        ),
    };
    final saved = <(String, EpisodeEntry)>[];
    await _db.batch((batch) {
      for (final episode in episodes) {
        final match = byStream[xtreamStreamId(episode.url)];
        if (match == null) continue;
        final (id, url) = match;
        saved.add((url, episode));
        batch.update(
          items,
          VodItemsCompanion(
            titre: Value(episode.title),
            titreNormalise: Value(normalizeName(episode.title)),
            saison: Value(episode.season),
            episode: Value(episode.number),
            affiche: _present(episode.thumbnail),
            dureeS: _present(episode.durationSeconds),
            note: _present(episode.rating),
          ),
          where: (v) => v.id.equals(id),
        );
      }
    });
    return saved;
  }
}

Value<T> _present<T>(T? value) =>
    value == null ? const Value.absent() : Value(value);

/// `get_series_info` d'une série (RG10).
///
/// Source Xtream : serveur de la source, identifiants du coffre. Playlist
/// M3U générée par un serveur Xtream : serveur et identifiants viennent de
/// l'URL d'un épisode (`/series/{utilisateur}/{mot de passe}/{id}.{ext}`).
final class XtreamSeriesInfoFetcher {
  XtreamSeriesInfoFetcher(this._db, this._api, this._vault);

  final AppDatabase _db;
  final XtreamApi _api;
  final SecureVault _vault;

  /// Lève [VodInfoUnavailable], `PlaylistImportException` (réseau) ou
  /// `VaultException`.
  Future<String> call(TvSeries series) async {
    final xtreamId = series.xtreamId;
    if (xtreamId == null) throw const VodInfoUnavailable('stream');
    final source = await (_db.select(
      _db.sources,
    )..where((s) => s.id.equals(series.sourceId))).getSingleOrNull();
    if (source == null) throw const VodInfoUnavailable('source');
    final headers = SourceHeaders(
      userAgent: source.userAgent,
      referer: source.referer,
    );
    if (source.type != SourceKind.xtream) {
      final link = await xtreamSeriesLinkOf(_db, series.sourceId);
      if (link == null) throw const VodInfoUnavailable('stream');
      return _api.seriesInfo(
        link.server,
        link.credentials,
        xtreamId,
        headers: headers,
      );
    }
    final server = normalizeXtreamServer(source.url);
    if (server == null) throw const VodInfoUnavailable('source');
    final credentials = await _vault.read(series.sourceId);
    if (credentials == null) throw const VodInfoUnavailable('credentials');
    return _api.seriesInfo(server, credentials, xtreamId, headers: headers);
  }
}

/// Lien Xtream du premier épisode de la playlist [sourceId] dont l'URL a la
/// forme `/series/{utilisateur}/{mot de passe}/{id}.{ext}` ; `null` si
/// aucun.
Future<XtreamMovieLink?> xtreamSeriesLinkOf(
  AppDatabase db,
  int sourceId,
) async {
  final items = db.vodItems;
  final rows =
      await (db.selectOnly(items)
            ..addColumns([items.streamUrl])
            ..where(
              items.sourceId.equals(sourceId) &
                  items.type.equalsValue(VodKind.episode),
            )
            ..limit(_linkProbe))
          .get();
  for (final row in rows) {
    final link = XtreamMovieLink.parse(
      row.read(items.streamUrl)!,
      kind: 'series',
    );
    if (link != null) return link;
  }
  return null;
}

/// Épisodes lus pour trouver le serveur d'une playlist.
const int _linkProbe = 50;

/// Séries d'une playlist M3U générée par un serveur Xtream : après
/// l'import, le catalogue `get_series` du même serveur les complète,
/// rapprochées par nom (sans casse, accents ni année entre parenthèses).
/// Affiche (à la place du logo de la playlist), fond, synopsis, casting, année, note,
/// genre, date d'ajout, et `series_id` : la fiche lira ensuite
/// `get_series_info` (US07).
///
/// Un échec (réseau, réponse illisible) est journalisé sans URL et
/// n'annule rien : les séries gardent ce que la playlist donne.
final class XtreamM3uSeriesEnricher {
  XtreamM3uSeriesEnricher(this._db, this._api);

  final AppDatabase _db;
  final XtreamApi _api;

  /// Séries complétées.
  Future<int> call(int sourceId, SourceHeaders headers) async {
    try {
      return await _enrich(sourceId, headers);
    } on PlaylistImportException catch (error) {
      AppLog.warning('Catalogue Xtream des séries indisponible', error: error);
    } on Object catch (error) {
      // Rien de l'erreur : elle pourrait citer une URL.
      AppLog.warning(
        'Catalogue Xtream des séries illisible (${error.runtimeType})',
      );
    }
    return 0;
  }

  Future<int> _enrich(int sourceId, SourceHeaders headers) async {
    final link = await xtreamSeriesLinkOf(_db, sourceId);
    if (link == null) return 0;
    final table = _db.series;
    final rows =
        await (_db.selectOnly(table)
              ..addColumns([table.id, table.titre])
              ..where(table.sourceId.equals(sourceId)))
            .get();
    if (rows.isEmpty) return 0;

    final bytes = await _api.series(
      link.server,
      link.credentials,
      headers: headers,
    );
    final catalog = await _parseInIsolate(bytes);
    if (catalog == null) {
      AppLog.warning('Catalogue Xtream des séries illisible');
      return 0;
    }
    final byName = <String, SeriesEntry>{};
    for (final entry in catalog) {
      byName.putIfAbsent(seriesMatchKey(entry.title), () => entry);
    }

    var enriched = 0;
    await _db.batch((batch) {
      for (final row in rows) {
        final entry = byName[seriesMatchKey(row.read(table.titre)!)];
        if (entry == null) continue;
        enriched++;
        batch.update(
          table,
          SeriesCompanion(
            idXtream: Value(entry.providerId),
            // L'affiche du fournisseur passe avant le logo de la playlist,
            // souvent l'image du premier épisode recadrée.
            affiche: _present(entry.poster),
            fond: _present(entry.backdrop),
            synopsis: _present(entry.synopsis),
            casting: _present(entry.cast),
            annee: _present(entry.year),
            note: _present(entry.rating),
            genres: _present(entry.genre),
            ajouteLe: _present(entry.addedAt),
          ),
          where: (t) => t.id.equals(row.read(table.id)!),
        );
      }
    });
    return enriched;
  }
}

/// Clé de rapprochement d'un titre de série : sans casse, accents, ni
/// année entre parenthèses ou crochets (« Kilomètre 0 (2025) » →
/// « kilometre 0 »).
String seriesMatchKey(String title) =>
    normalizeName(title.replaceAll(_trailingYear, ''));

final RegExp _trailingYear = RegExp(r'\s*[(\[]\s*(?:19|20)\d{2}\s*[)\]]\s*$');

/// Fonction de premier niveau : la fermeture envoyée à l'isolate ne doit
/// capturer que [bytes] (pas la base).
Future<List<SeriesEntry>?> _parseInIsolate(Uint8List bytes) => Isolate.run(
  () => prepareXtreamSeries(series: bytes, categories: Uint8List(0)),
);
