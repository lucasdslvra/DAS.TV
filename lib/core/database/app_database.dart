import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

import 'migrations.dart';
import 'tables.dart';

export 'tables.dart';

part 'app_database.g.dart';

/// Nom du fichier de la base, dans le dossier privé de l'app.
const databaseFileName = 'dastv.sqlite';

/// Base locale de l'app (spec § Modèle de données SQLite).
///
/// Les URL de flux M3U y sont stockées telles quelles et peuvent contenir
/// des identifiants (ADR 0002) : la base ne quitte jamais le dossier privé
/// de l'app. Aucun identifiant Xtream ici (RG6).
@DriftDatabase(
  tables: [
    Sources,
    Channels,
    Favorites,
    History,
    Settings,
    EpgChannels,
    Programmes,
    VodItems,
    VodDetails,
    Series,
    PlaybackProgress,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Base sur [executor] : `NativeDatabase.memory()` dans les tests.
  AppDatabase(super.executor, {Map<int, MigrationStep>? migrationSteps})
    : _migrationSteps = migrationSteps ?? appMigrationSteps;

  /// Base de l'app, ouverte au premier accès dans un isolate d'arrière-plan.
  factory AppDatabase.open() => AppDatabase(
    LazyDatabase(() async {
      final directory = await getApplicationSupportDirectory();
      final file = File(
        '${directory.path}${Platform.pathSeparator}$databaseFileName',
      );
      return NativeDatabase.createInBackground(file);
    }),
  );

  final Map<int, MigrationStep> _migrationSteps;

  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) =>
        runMigrationSteps(m, from: from, to: to, steps: _migrationSteps),
    beforeOpen: (details) async {
      // SQLite désactive les clés étrangères par défaut, à chaque connexion.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
