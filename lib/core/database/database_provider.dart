import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// Base locale de l'app, fermée à la libération du provider. Les tests la
/// remplacent par `AppDatabase(NativeDatabase.memory())`.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase.open();
  ref.onDispose(database.close);
  return database;
});
