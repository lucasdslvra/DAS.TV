import 'dart:io';

import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/core/database/migrations.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_database/generated/schema.dart';

void main() {
  late SchemaVerifier verifier;

  setUpAll(() {
    // Plusieurs bases ouvertes à la fois, chacune sur sa propre connexion.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test('le schéma de la version courante est exporté dans drift_schemas/', () {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final version = db.schemaVersion;
    expect(
      File('drift_schemas/app_database/drift_schema_v$version.json')
          .existsSync(),
      isTrue,
      reason: 'lancer `dart run drift_dev make-migrations`',
    );
    expect(GeneratedHelper.versions, contains(version));
  });

  test('une installation neuve crée exactement le schéma exporté', () async {
    final schema = await verifier.schemaAt(_current);
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, _current);
  });

  test('une base v1 existante s\'ouvre après migration, sans perte', () async {
    final schema = await verifier.schemaAt(1);
    schema.rawDatabase.execute(
      "INSERT INTO sources (nom, type, url) VALUES ('A', 'm3u', 'http://p.test')",
    );
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    expect(await db.select(db.sources).get(), hasLength(1));
  });

  group('runMigrationSteps', () {
    Future<List<int>> run(int from, int to, List<int> available) async {
      final applied = <int>[];
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await runMigrationSteps(
        db.createMigrator(),
        from: from,
        to: to,
        steps: {
          for (final version in available)
            version: (m) async => applied.add(version),
        },
      );
      return applied;
    }

    test('applique les étapes dans l\'ordre, de from à to', () async {
      expect(await run(1, 4, [3, 1, 2]), [1, 2, 3]);
      expect(await run(2, 3, [1, 2, 3]), [2]);
      expect(await run(3, 3, []), isEmpty);
    });

    test('refuse une étape manquante', () async {
      await expectLater(run(1, 3, [1]), throwsStateError);
    });

    test('refuse une base plus récente que l\'app', () async {
      await expectLater(run(3, 1, [1, 2]), throwsStateError);
    });

    test('une étape manquante laisse la base intacte', () async {
      final schema = await verifier.schemaAt(_current);
      schema.rawDatabase
        ..execute(
          "INSERT INTO sources (nom, type, url) VALUES ('A', 'm3u', 'http://p.test')",
        )
        ..execute('PRAGMA user_version = $_current');
      final db = _AppDatabaseNext(schema.newConnection());
      addTearDown(db.close);

      await expectLater(db.select(db.sources).get(), throwsStateError);

      expect(schema.rawDatabase.select('PRAGMA user_version').single.values, [
        _current,
      ]);
      expect(
        schema.rawDatabase.select('SELECT nom FROM sources'),
        hasLength(1),
      );
    });

    test('la migration d\'une version à la suivante s\'applique', () async {
      final schema = await verifier.schemaAt(_current);
      final db = _AppDatabaseNext(
        schema.newConnection(),
        steps: {
          _current: (m) => m.database.customStatement(
            'CREATE TABLE migration_probe (id INTEGER PRIMARY KEY)',
          ),
        },
      );
      addTearDown(db.close);

      await db.customSelect('SELECT 1').get();

      final probe = schema.rawDatabase.select(
        "SELECT name FROM sqlite_schema WHERE name = 'migration_probe'",
      );
      expect(probe, hasLength(1));
      expect(schema.rawDatabase.select('PRAGMA user_version').single.values, [
        _current + 1,
      ]);
    });
  });
}

/// Dernière version exportée du schéma.
final int _current = GeneratedHelper.versions.last;

/// Version suivante fictive de la base, pour éprouver la stratégie de
/// migration.
class _AppDatabaseNext extends AppDatabase {
  _AppDatabaseNext(super.executor, {Map<int, MigrationStep>? steps})
    : super(migrationSteps: steps ?? const {});

  @override
  int get schemaVersion => _current + 1;
}
