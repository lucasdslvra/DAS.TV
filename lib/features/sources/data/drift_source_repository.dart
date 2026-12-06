import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/source_repository.dart';
import 'drift_playlist_importer.dart' show isSourceNameTaken;

/// Sources dans drift (RG1).
final class DriftSourceRepository implements SourceRepository {
  DriftSourceRepository(this._db);

  final AppDatabase _db;

  @override
  Future<bool> isNameTaken(String name) => isSourceNameTaken(_db, name);

  @override
  Future<String> availableName(String base) async {
    if (!await isNameTaken(base)) return base;
    for (var n = 2; ; n++) {
      final candidate = '$base ($n)';
      if (!await isNameTaken(candidate)) return candidate;
    }
  }

  @override
  Stream<bool> watchHasSources() =>
      _db.sources.count().watchSingle().map((count) => count > 0);

  @override
  Stream<int> watchActiveCount() =>
      _db.sources.count(where: (s) => s.active.equals(true)).watchSingle();
}
