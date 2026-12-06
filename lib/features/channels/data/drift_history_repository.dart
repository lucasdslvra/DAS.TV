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
  Stream<Channel?> watchLastWatched() {
    final channels = _db.channels;
    final sources = _db.sources;
    final history = _db.history;
    // Jointures internes : une entrée sans chaîne (disparue au
    // rafraîchissement) ou d'une source désactivée est écartée.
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
          ..orderBy([OrderingTerm.desc(history.vuLe)])
          ..limit(1);
    return query.watchSingleOrNull().map(
      (row) => row == null
          ? null
          : channelFromRows(row.readTable(channels), row.readTable(sources)),
    );
  }
}
