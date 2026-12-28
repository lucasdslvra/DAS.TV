import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../channels/domain/channel.dart';
import '../domain/playback_progress.dart';
import 'drift_series_repository.dart';
import 'drift_vod_repository.dart';

/// Progression de lecture dans drift (RG9), et rangée « Reprendre » (US08).
///
/// Tout tient par la clé stable source + URL de flux : la progression
/// survit au rafraîchissement de la source, qui recrée les films et les
/// épisodes avec de nouveaux ids (ADR 0027, 0028).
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

  @override
  Stream<PlaybackPosition?> watch(ChannelKey key) {
    final progress = _db.playbackProgress;
    final items = _db.vodItems;
    final select =
        _db.select(progress).join([
          leftOuterJoin(
            items,
            items.sourceId.equalsExp(progress.sourceId) &
                items.streamUrl.equalsExp(progress.streamUrl),
          ),
        ])..where(
          progress.sourceId.equals(key.sourceId) &
              progress.streamUrl.equals(key.streamUrl),
        );
    return select
        .watchSingleOrNull()
        .map(
          (row) => row == null
              ? null
              : playbackPositionFromData(
                  row.readTable(progress),
                  fallbackDuration: row.readTableOrNull(items)?.dureeS,
                ),
        )
        .distinct();
  }

  @override
  Stream<List<ResumeEntry>> watchResume({
    ResumeKind kind = ResumeKind.all,
    int limit = resumeRailLimit,
  }) {
    final kindFilter = switch (kind) {
      ResumeKind.all => '',
      ResumeKind.movies => "AND w.type = 'movie' ",
      ResumeKind.series => "AND w.type = 'episode' ",
    };
    // `vus` : contenus regardés 30 s au moins, le plus récent de chaque
    // série au rang 1. Fini (ADR 0029) : 90 % au moins de la durée quand
    // elle est connue (celle du lecteur, sinon celle du fournisseur). Le
    // calcul en entiers évite les arrondis : 10 × position >= 9 × durée.
    //
    // Un contenu entamé se propose lui-même ; un épisode fini laisse la
    // place à celui qui le suit, dans l'ordre de `watchEpisodes` ; un film
    // fini, ou le dernier épisode, ne donne rien. L'épisode suivant n'est
    // cherché que pour le rang 1.
    return _db
        .customSelect(
          'WITH vus AS ('
          'SELECT w.id, w.type, w.series_id, w.saison, w.episode, '
          'w.position, w.source_id, p.maj_le, '
          '(coalesce(p.duree_s, w.duree_s, 0) > 0 AND '
          '10 * p.position_s >= 9 * coalesce(p.duree_s, w.duree_s)) AS fini, '
          'ROW_NUMBER() OVER (PARTITION BY w.type, '
          "CASE WHEN w.type = 'episode' THEN w.series_id ELSE w.id END "
          'ORDER BY p.maj_le DESC, w.position) AS rang '
          'FROM playback_progress p '
          'INNER JOIN vod_items w ON w.source_id = p.source_id '
          'AND w.stream_url = p.stream_url '
          'INNER JOIN sources s ON s.id = w.source_id '
          'WHERE s.active = 1 $kindFilter'
          'AND p.position_s >= ?) '
          'SELECT v.*, s.nom AS source_nom, s.type AS source_type, '
          's.user_agent AS source_ua, s.referer AS source_referer, '
          'p.position_s AS p_position, p.duree_s AS p_duree, '
          'p.maj_le AS p_maj, vus.maj_le AS vu_le, d.fond AS film_fond, '
          'se.titre AS serie_titre, '
          'se.affiche AS serie_affiche, se.fond AS serie_fond '
          'FROM vus '
          'INNER JOIN vod_items v ON v.id = CASE '
          'WHEN NOT vus.fini THEN vus.id '
          "WHEN vus.type = 'episode' THEN ("
          'SELECT n.id FROM vod_items n '
          "WHERE n.series_id = vus.series_id AND n.type = 'episode' "
          'AND (coalesce(n.saison, -1), coalesce(n.episode, -1), n.position) '
          '> (coalesce(vus.saison, -1), coalesce(vus.episode, -1), '
          'vus.position) '
          'ORDER BY n.saison, n.episode, n.position LIMIT 1) END '
          'INNER JOIN sources s ON s.id = v.source_id '
          'LEFT JOIN playback_progress p ON p.source_id = v.source_id '
          'AND p.stream_url = v.stream_url '
          'LEFT JOIN vod_details d ON d.source_id = v.source_id '
          'AND d.stream_url = v.stream_url '
          'LEFT JOIN series se ON se.id = v.series_id '
          "WHERE vus.rang = 1 AND (v.type = 'movie' OR se.id IS NOT NULL) "
          'ORDER BY vus.maj_le DESC, vus.source_id, vus.position LIMIT ?',
          variables: [
            Variable.withInt(resumeMinimum.inSeconds),
            Variable.withInt(limit),
          ],
          readsFrom: {
            _db.playbackProgress,
            _db.vodItems,
            _db.sources,
            _db.vodDetails,
            _db.series,
          },
        )
        .watch()
        .map((rows) {
          final entries = <ResumeEntry>[];
          for (final row in rows) {
            final item = _db.vodItems.map(row.data);
            final saved = playbackPositionFromRow(
              row,
              fallbackDuration: item.dureeS,
            );
            // Épisode suivant jamais entamé, ou déjà vu : depuis le début.
            final progress = saved != null && saved.isResumable
                ? saved
                : PlaybackPosition(
                    position: Duration.zero,
                    duration: saved?.duration ?? _duration(item.dureeS),
                    updatedAt: row.read<DateTime>('vu_le').toUtc(),
                  );
            final userAgent = row.readNullable<String>('source_ua');
            final referer = row.readNullable<String>('source_referer');
            if (item.type == VodKind.movie) {
              entries.add(
                ResumeMovie(
                  movieFromItem(
                    item,
                    sourceName: row.readNullable<String>('source_nom'),
                    xtreamSource:
                        row.readNullable<String>('source_type') ==
                        SourceKind.xtream.name,
                    userAgent: userAgent,
                    referer: referer,
                    progress: progress,
                  ),
                  progress,
                  backdrop: row.readNullable<String>('film_fond'),
                ),
              );
            } else {
              entries.add(
                ResumeEpisode(
                  episodeFromRow(
                    item,
                    seriesTitle: row.read<String>('serie_titre'),
                    progress: progress,
                    userAgent: userAgent,
                    referer: referer,
                  ),
                  progress,
                  seriesPoster: row.readNullable<String>('serie_affiche'),
                  seriesBackdrop: row.readNullable<String>('serie_fond'),
                ),
              );
            }
          }
          return entries;
        });
  }
}

/// Position d'une ligne de `playback_progress` ; `null` sans ligne.
/// [fallbackDuration] : durée du fournisseur, en secondes, quand le lecteur
/// n'en a pas enregistré.
PlaybackPosition? playbackPositionFromData(
  PlaybackProgressRow? row, {
  int? fallbackDuration,
}) {
  if (row == null) return null;
  return PlaybackPosition(
    position: Duration(seconds: row.positionS),
    duration: _duration(row.dureeS ?? fallbackDuration),
    updatedAt: row.majLe.toUtc(),
  );
}

/// Position lue dans les colonnes `p_position`, `p_duree` et `p_maj` d'une
/// requête ; `null` si la jointure n'a rien trouvé.
PlaybackPosition? playbackPositionFromRow(
  QueryRow row, {
  int? fallbackDuration,
}) {
  final position = row.readNullable<int>('p_position');
  final updatedAt = row.readNullable<DateTime>('p_maj');
  if (position == null || updatedAt == null) return null;
  return PlaybackPosition(
    position: Duration(seconds: position),
    duration: _duration(row.readNullable<int>('p_duree') ?? fallbackDuration),
    updatedAt: updatedAt.toUtc(),
  );
}

Duration? _duration(int? seconds) =>
    seconds == null || seconds <= 0 ? null : Duration(seconds: seconds);
