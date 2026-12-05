import '../../../core/database/app_database.dart';
import '../domain/channel.dart';
import '../domain/history_repository.dart';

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
}
