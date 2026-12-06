import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/channel.dart';
import '../domain/history_repository.dart';
import 'drift_channel_repository.dart';

/// Historique de lecture dans drift : une ligne par chaîne, 50 au plus.
final class DriftHistoryRepository implements HistoryRepository {
  DriftHistoryRepository(this._db);

  final AppDatabase _db;

  @override
  Future<void> recordView(ChannelKey key, {required DateTime at}) =>
      _db.transaction(() async {
        await _db
            .into(_db.history)
            .insertOnConflictUpdate(
              HistoryCompanion.insert(
                sourceId: key.sourceId,
                streamUrl: key.streamUrl,
                vuLe: at.toUtc(),
              ),
            );
        await _db.customStatement(
          'DELETE FROM history WHERE rowid NOT IN ('
          'SELECT rowid FROM history ORDER BY vu_le DESC, rowid DESC '
          'LIMIT ?)',
          [maxHistoryEntries],
        );
      });

  @override
  Stream<Channel?> watchLastWatched() =>
      _watched(limit: 1).map((channels) => channels.firstOrNull);

  @override
  Stream<List<Channel>> watchRecent() => _watched();

  /// Chaînes de l'historique, la plus récente d'abord. Jointures internes :
  /// une entrée sans chaîne (disparue au rafraîchissement) ou d'une source
  /// désactivée est écartée.
  Stream<List<Channel>> _watched({int? limit}) {
    final channels = _db.channels;
    final sources = _db.sources;
    final history = _db.history;
    final query =
        _db.select(history).join([
            innerJoin(
              channels,
              channels.sourceId.equalsExp(history.sourceId) &
                  channels.streamUrl.equalsExp(history.streamUrl),
            ),
            innerJoin(sources, sources.id.equalsExp(channels.sourceId)),
          ])
          ..where(sources.active.equals(true))
          ..orderBy([
            OrderingTerm.desc(history.vuLe),
            OrderingTerm.desc(history.rowId),
          ]);
    if (limit != null) query.limit(limit);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          channelFromRows(row.readTable(channels), row.readTable(sources)),
      ],
    );
  }
}
