import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/name_normalizer.dart';
import '../../channels/domain/channel.dart';
import '../domain/playback_progress.dart';
import '../domain/series_repository.dart';

/// Séries dans drift (US07), limitées aux sources actives.
///
/// Recherche sur `titre_normalise` par `LIKE`, comme les films (ADR 0019,
/// 0027). Chaque série vient avec son nombre de saisons et d'épisodes
/// connus, lus dans `vod_items` (index `vod_items_series`).
final class DriftSeriesRepository implements SeriesRepository {
  DriftSeriesRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  DateTime get _recentSince => _clock().toUtc().subtract(recentlyAddedWindow);

  static const _from =
      'FROM series se INNER JOIN sources s ON s.id = se.source_id';

  @override
  Stream<SeriesCatalog> watchCatalog() => _db
      .customSelect(
        'SELECT COUNT(*) AS n, SUM(se.ajoute_le >= ?) AS recents, '
        'SUM(se.id IN (SELECT serie_vue FROM ($_watchedSeries))) AS vues '
        '$_from WHERE s.active = 1',
        variables: [Variable.withDateTime(_recentSince)],
        readsFrom: {
          _db.series,
          _db.sources,
          _db.vodItems,
          _db.playbackProgress,
        },
      )
      .watchSingle()
      .asyncMap((row) async {
        final count = row.read<int>('n');
        if (count == 0) return SeriesCatalog.empty;
        final categories = await _db
            .customSelect(
              'SELECT se.categorie AS categorie $_from WHERE s.active = 1 '
              'GROUP BY se.categorie ORDER BY se.categorie IS NULL, '
              'MIN(se.source_id), MIN(se.position)',
            )
            .map((row) => row.readNullable<String>('categorie'))
            .get();
        return SeriesCatalog(
          count: count,
          categories: categories,
          recentCount: row.readNullable<int>('recents') ?? 0,
          watchedCount: row.readNullable<int>('vues') ?? 0,
        );
      })
      .distinct();

  @override
  Stream<int> watchCount(SeriesQuery query) {
    final (where, variables) = _where(query);
    return _db
        .customSelect(
          'SELECT COUNT(*) AS n $_from ${_joins(query)} WHERE $where',
          variables: variables,
          readsFrom: {
            _db.series,
            _db.sources,
            _db.favorites,
            _db.vodItems,
            _db.playbackProgress,
          },
        )
        .watchSingle()
        .map((row) => row.read<int>('n'));
  }

  @override
  Future<List<TvSeries>> seriesPage(
    SeriesQuery query, {
    required int offset,
    required int limit,
  }) async {
    final (where, variables) = _where(query);
    final rows = await _db
        .customSelect(
          '$_select ${_joins(query)} WHERE $where '
          'ORDER BY ${_order(query)} LIMIT ? OFFSET ?',
          variables: [
            ...variables,
            Variable.withInt(limit),
            Variable.withInt(offset),
          ],
          readsFrom: {
            _db.series,
            _db.sources,
            _db.favorites,
            _db.vodItems,
            _db.playbackProgress,
          },
        )
        .get();
    return [for (final row in rows) _series(row)];
  }

  @override
  Stream<TvSeries?> watchSeries(int id) => _db
      .customSelect(
        '$_select WHERE se.id = ? AND s.active = 1',
        variables: [Variable.withInt(id)],
        readsFrom: {_db.series, _db.sources, _db.vodItems},
      )
      .watchSingleOrNull()
      .map((row) => row == null ? null : _series(row));

  @override
  Stream<List<Episode>> watchEpisodes(int seriesId) => _db
      .customSelect(
        'SELECT v.*, se.titre AS serie_titre, s.user_agent AS source_ua, '
        's.referer AS source_referer, d.synopsis AS resume, p.vu AS vu '
        'FROM vod_items v '
        'INNER JOIN series se ON se.id = v.series_id '
        'INNER JOIN sources s ON s.id = v.source_id '
        'LEFT JOIN vod_details d ON d.source_id = v.source_id '
        'AND d.stream_url = v.stream_url '
        'LEFT JOIN playback_progress p ON p.source_id = v.source_id '
        'AND p.stream_url = v.stream_url '
        "WHERE v.series_id = ? AND v.type = 'episode' AND s.active = 1 "
        'ORDER BY v.saison, v.episode, v.position',
        variables: [Variable.withInt(seriesId)],
        readsFrom: {
          _db.vodItems,
          _db.series,
          _db.sources,
          _db.vodDetails,
          _db.playbackProgress,
        },
      )
      .watch()
      .map(
        (rows) => [
          for (final row in rows)
            episodeFromRow(
              _db.vodItems.map(row.data),
              seriesTitle: row.read<String>('serie_titre'),
              synopsis: row.readNullable<String>('resume'),
              seen: (row.readNullable<int>('vu') ?? 0) == 1,
              userAgent: row.readNullable<String>('source_ua'),
              referer: row.readNullable<String>('source_referer'),
            ),
        ],
      );

  /// Colonnes d'une série, de sa source, et nombre de saisons et
  /// d'épisodes connus.
  static const _select =
      'SELECT se.*, s.nom AS source_nom, '
      '(SELECT COUNT(DISTINCT v.saison) FROM vod_items v '
      "WHERE v.series_id = se.id AND v.type = 'episode') AS nb_saisons, "
      '(SELECT COUNT(*) FROM vod_items v '
      "WHERE v.series_id = se.id AND v.type = 'episode') AS nb_episodes "
      '$_from';

  /// Séries dont un épisode a une position enregistrée, avec la date de la
  /// dernière lecture (« Vues récemment »).
  static const _watchedSeries =
      'SELECT v.series_id AS serie_vue, MAX(p.maj_le) AS vu_le '
      'FROM playback_progress p INNER JOIN vod_items v '
      'ON v.source_id = p.source_id AND v.stream_url = p.stream_url '
      "WHERE v.type = 'episode' GROUP BY v.series_id";

  /// Favoris : jointure interne, un favori dont la série a disparu reste
  /// masqué. Vues récemment : séries dont un épisode a été regardé.
  String _joins(SeriesQuery query) {
    if (query.isSearching) return '';
    return switch (query.section) {
      MovieSection.favorites =>
        'INNER JOIN favorites f ON f.source_id = se.source_id '
            "AND f.stream_url = '$seriesFavoritePrefix' || se.id_fournisseur",
      MovieSection.watched =>
        'INNER JOIN ($_watchedSeries) w ON w.serie_vue = se.id',
      _ => '',
    };
  }

  (String, List<Variable<Object>>) _where(SeriesQuery query) {
    var where = 's.active = 1';
    final variables = <Variable<Object>>[];
    if (query.isSearching) {
      where += " AND se.titre_normalise LIKE ? ESCAPE '\\'";
      variables.add(
        Variable.withString('%${_escapeLike(normalizeName(query.search))}%'),
      );
    } else if (query.section == MovieSection.recent) {
      where += ' AND se.ajoute_le >= ?';
      variables.add(Variable.withDateTime(_recentSince));
    } else if (query.section == MovieSection.category) {
      final category = query.category;
      if (category == null) {
        where += ' AND se.categorie IS NULL';
      } else {
        where += ' AND se.categorie = ?';
        variables.add(Variable.withString(category));
      }
    }
    return (where, variables);
  }

  String _order(SeriesQuery query) {
    const providerOrder = 'se.source_id, se.position';
    if (query.isSearching) return providerOrder;
    return switch (query.section) {
      // Derniers ajoutés d'abord ; en SQLite, `DESC` met les séries sans
      // date à la fin. L'ordre suit l'index `series_latest`.
      MovieSection.recent ||
      MovieSection.all => 'se.ajoute_le DESC, $providerOrder',
      MovieSection.favorites => 'f.ajoute_le DESC, $providerOrder',
      MovieSection.watched => 'w.vu_le DESC, $providerOrder',
      MovieSection.category => providerOrder,
    };
  }

  TvSeries _series(QueryRow row) {
    final data = _db.series.map(row.data);
    return TvSeries(
      id: data.id,
      sourceId: data.sourceId,
      providerId: data.idFournisseur,
      title: data.titre,
      poster: data.affiche,
      backdrop: data.fond,
      category: data.categorie,
      synopsis: data.synopsis,
      cast: data.casting,
      year: data.annee,
      rating: data.note,
      genre: data.genres,
      addedAt: data.ajouteLe?.toUtc(),
      seasonCount: row.read<int>('nb_saisons'),
      episodeCount: row.read<int>('nb_episodes'),
      sourceName: row.readNullable<String>('source_nom'),
      xtreamId: data.idXtream,
      detailsUpdatedAt: data.detailsMajLe?.toUtc(),
    );
  }

  /// Protège les jokers de `LIKE` : « 50% » cherche « 50% », pas « 50 ».
  static String _escapeLike(String text) =>
      text.replaceAllMapped(RegExp(r'[\\%_]'), (match) => '\\${match[0]}');
}

/// Épisode d'une ligne de `vod_items`.
Episode episodeFromRow(
  VodItemRow row, {
  required String seriesTitle,
  String? synopsis,
  bool seen = false,
  String? userAgent,
  String? referer,
}) {
  final seconds = row.dureeS;
  return Episode(
    id: row.id,
    sourceId: row.sourceId,
    streamUrl: row.streamUrl,
    seriesId: row.seriesId ?? 0,
    seriesTitle: seriesTitle,
    season: row.saison ?? 1,
    number: row.episode ?? 0,
    title: row.titre,
    thumbnail: row.affiche,
    duration: seconds == null || seconds <= 0
        ? null
        : Duration(seconds: seconds),
    synopsis: synopsis,
    seen: seen,
    userAgent: userAgent,
    referer: referer,
  );
}

/// Progression de lecture dans drift (RG9).
final class DriftPlaybackProgressRepository
    implements PlaybackProgressRepository {
  DriftPlaybackProgressRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  @override
  Future<void> save(
    ChannelKey key, {
    required Duration position,
    Duration? duration,
  }) => _db.customInsert(
    'INSERT INTO playback_progress '
    '(source_id, stream_url, position_s, duree_s, vu, maj_le) '
    'VALUES (?, ?, ?, ?, ?, ?) '
    'ON CONFLICT (source_id, stream_url) DO UPDATE SET '
    'position_s = excluded.position_s, '
    'duree_s = coalesce(excluded.duree_s, duree_s), '
    // Vu le reste : revoir un épisode depuis le début ne l'efface pas.
    'vu = max(vu, excluded.vu), '
    'maj_le = excluded.maj_le',
    variables: [
      Variable.withInt(key.sourceId),
      Variable.withString(key.streamUrl),
      Variable.withInt(position.inSeconds),
      Variable(duration?.inSeconds),
      Variable.withBool(isSeen(position, duration)),
      Variable.withDateTime(_clock().toUtc()),
    ],
    updates: {_db.playbackProgress},
  );
}
