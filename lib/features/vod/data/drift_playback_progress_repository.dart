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
      ResumeKind.movies => "AND v.type = 'movie' ",
      ResumeKind.series => "AND v.type = 'episode' ",
    };
    // Entamé (ADR 0029) : 30 s au moins, et moins de 90 % de la durée
    // quand elle est connue (celle du lecteur, sinon celle du fournisseur).
    // Le calcul en entiers évite les arrondis : 10 × position < 9 × durée.
    return _db
        .customSelect(
          'SELECT v.*, s.nom AS source_nom, s.type AS source_type, '
          's.user_agent AS source_ua, s.referer AS source_referer, '
          'p.position_s AS p_position, p.duree_s AS p_duree, '
          'p.maj_le AS p_maj, d.fond AS film_fond, se.titre AS serie_titre, '
          'se.affiche AS serie_affiche, se.fond AS serie_fond '
          'FROM playback_progress p '
          'INNER JOIN vod_items v ON v.source_id = p.source_id '
          'AND v.stream_url = p.stream_url '
          'INNER JOIN sources s ON s.id = v.source_id '
          'LEFT JOIN vod_details d ON d.source_id = v.source_id '
          'AND d.stream_url = v.stream_url '
          'LEFT JOIN series se ON se.id = v.series_id '
          "WHERE s.active = 1 AND (v.type = 'movie' OR se.id IS NOT NULL) "
          '$kindFilter'
          'AND p.position_s >= ? '
          'AND (coalesce(p.duree_s, v.duree_s, 0) <= 0 '
          'OR 10 * p.position_s < 9 * coalesce(p.duree_s, v.duree_s)) '
          'ORDER BY p.maj_le DESC, v.source_id, v.position',
          variables: [Variable.withInt(resumeMinimum.inSeconds)],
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
          // Une entrée par série : son épisode entamé le plus récent.
          final seriesSeen = <int>{};
          for (final row in rows) {
            if (entries.length >= limit) break;
            final item = _db.vodItems.map(row.data);
            final progress = playbackPositionFromRow(
              row,
              fallbackDuration: item.dureeS,
            );
            if (progress == null) continue;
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
            } else if (seriesSeen.add(item.seriesId ?? -1)) {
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
