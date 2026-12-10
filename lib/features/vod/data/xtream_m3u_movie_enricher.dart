import 'dart:isolate';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/network/source_headers.dart';
import '../../../core/utils/app_log.dart';
import '../../sources/data/drift_playlist_importer.dart';
import '../../sources/data/xtream_api.dart';
import '../../sources/domain/playlist_importer.dart';
import '../domain/vod_repository.dart';
import 'movie_entry.dart';
import 'xtream_vod_catalog.dart';
import 'xtream_vod_info_fetcher.dart';

/// Films d'une playlist M3U générée par un serveur Xtream (URL
/// `/movie/{utilisateur}/{mot de passe}/{id}.{ext}`) : après l'import, le
/// catalogue `get_vod_streams` du même serveur les complète, par numéro de
/// flux. Date d'ajout du fournisseur (« Ajoutés récemment »), note, année,
/// date de sortie (badge « Nouveau »), genres en plus de ceux de la
/// playlist, affiche si la playlist n'en a pas (ADR 0027).
///
/// Un échec (réseau, réponse illisible) est journalisé sans URL et
/// n'annule rien : les films gardent ce que la playlist donne.
final class XtreamM3uMovieEnricher {
  XtreamM3uMovieEnricher(this._db, this._api);

  final AppDatabase _db;
  final XtreamApi _api;

  /// Films complétés.
  Future<int> call(int sourceId, SourceHeaders headers) async {
    try {
      return await _enrich(sourceId, headers);
    } on PlaylistImportException catch (error) {
      AppLog.warning('Catalogue Xtream des films indisponible', error: error);
    } on Object catch (error) {
      // Rien de l'erreur : elle pourrait citer une URL.
      AppLog.warning(
        'Catalogue Xtream des films illisible (${error.runtimeType})',
      );
    }
    return 0;
  }

  Future<int> _enrich(int sourceId, SourceHeaders headers) async {
    final items = _db.vodItems;
    final query = _db.selectOnly(items)
      ..addColumns([items.id, items.streamUrl, items.genres, items.affiche])
      ..where(
        items.sourceId.equals(sourceId) & items.type.equalsValue(VodKind.movie),
      );
    XtreamMovieLink? server;
    final rowsById = <String, List<TypedResult>>{};
    for (final row in await query.get()) {
      final link = XtreamMovieLink.parse(row.read(items.streamUrl)!);
      if (link == null) continue;
      server ??= link;
      // Un seul compte interrogé : celui du premier film.
      if (link.server != server.server ||
          link.credentials != server.credentials) {
        continue;
      }
      rowsById.putIfAbsent(link.vodId, () => []).add(row);
    }
    if (server == null) return 0;

    final bytes = await _api.vodStreams(
      server.server,
      server.credentials,
      headers: headers,
    );
    final catalog = await _parseInIsolate(bytes);
    if (catalog == null) {
      AppLog.warning('Catalogue Xtream des films illisible');
      return 0;
    }

    var enriched = 0;
    await _db.batch((batch) {
      for (final entry in catalog) {
        final id = xtreamStreamId(entry.url);
        for (final row in rowsById[id] ?? const <TypedResult>[]) {
          final genres = {
            ...MovieGenre.decode(row.read(items.genres)),
            ...entry.genres,
          };
          batch.update(
            items,
            VodItemsCompanion(
              ajouteLe: _present(entry.addedAt),
              note: _present(entry.rating),
              annee: _present(entry.year),
              sortieLe: _present(entry.releasedAt),
              genres: genres.isEmpty
                  ? const Value.absent()
                  : Value(MovieGenre.encode(genres)),
              affiche: row.read(items.affiche) == null
                  ? _present(entry.poster)
                  : const Value.absent(),
            ),
            where: (v) => v.id.equals(row.read(items.id)!),
          );
          enriched++;
        }
      }
    });
    // Les détails déjà chargés (`get_vod_info`) restent les plus précis.
    await mergeMovieDetails(_db, sourceId);
    return enriched;
  }

  static Value<T> _present<T>(T? value) =>
      value == null ? const Value.absent() : Value(value);
}

/// Fonction de premier niveau : la fermeture envoyée à l'isolate ne doit
/// capturer que [bytes] (pas la base).
Future<List<MovieEntry>?> _parseInIsolate(Uint8List bytes) => Isolate.run(
  () => prepareXtreamMovies(streams: bytes, categories: Uint8List(0)),
);
