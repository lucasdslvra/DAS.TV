// dart format width=80
import 'package:dastv/core/database/app_database.dart';
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v3.dart' as v3;
import 'generated/schema_v4.dart' as v4;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('migrations sans données', () {
    // Chaque montée de version mène exactement au schéma exporté.
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('depuis $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('vers $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = _AppDatabaseAt(schema.newConnection(), toVersion);
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  test(
    'v1 → v2 recalcule nom_normalise sans toucher au reste (US03)',
    () async {
      const source = v1.SourcesData(
        id: 1,
        nom: 'Salon',
        type: 'm3u',
        url: 'http://playlist.example.test/salon.m3u',
        active: 1,
      );
      v1.ChannelsData channel(int id, String nom, String ancien) =>
          v1.ChannelsData(
            id: id,
            sourceId: 1,
            streamUrl: 'http://stream.example.test/$id.m3u8',
            nom: nom,
            nomNormalise: ancien,
            groupe: 'Info',
            position: id,
          );
      // Valeurs calculées par la normalisation de T07, qui ignorait ces lettres
      // et les accents combinants.
      final oldChannels = [
        channel(1, 'Canal Nord', 'canal nord'),
        channel(2, 'Kanal Güneş', 'kanal günes'),
        channel(3, 'Te\u0301le\u0301 Atlas', 'te\u0301le\u0301 atlas'),
        channel(4, 'Știri Ţară', 'știri ţară'),
      ];
      v2.ChannelsData expected(v1.ChannelsData row, String normalise) =>
          v2.ChannelsData(
            id: row.id,
            sourceId: row.sourceId,
            streamUrl: row.streamUrl,
            nom: row.nom,
            nomNormalise: normalise,
            groupe: row.groupe,
            position: row.position,
          );
      final expectedChannels = [
        expected(oldChannels[0], 'canal nord'),
        expected(oldChannels[1], 'kanal gunes'),
        expected(oldChannels[2], 'tele atlas'),
        expected(oldChannels[3], 'stiri tara'),
      ];
      const favorite = v1.FavoritesData(
        sourceId: 1,
        streamUrl: 'http://stream.example.test/2.m3u8',
        ajouteLe: 1764950400,
      );

      await verifier.testWithDataIntegrity(
        oldVersion: 1,
        newVersion: 2,
        createOld: v1.DatabaseAtV1.new,
        createNew: v2.DatabaseAtV2.new,
        openTestedDatabase: (executor) => _AppDatabaseAt(executor, 2),
        createItems: (batch, oldDb) {
          batch
            ..insert(oldDb.sources, source)
            ..insertAll(oldDb.channels, oldChannels)
            ..insert(oldDb.favorites, favorite);
        },
        validateItems: (newDb) async {
          expect(await newDb.select(newDb.channels).get(), expectedChannels);
          expect(await newDb.select(newDb.favorites).get(), [
            const v2.FavoritesData(
              sourceId: 1,
              streamUrl: 'http://stream.example.test/2.m3u8',
              ajouteLe: 1764950400,
            ),
          ]);
        },
      );
    },
  );

  test(
    'v2 → v3 retire la table FTS5 et ses triggers, garde les chaînes (US16)',
    () async {
      const source = v2.SourcesData(
        id: 1,
        nom: 'Salon',
        type: 'm3u',
        url: 'http://playlist.example.test/salon.m3u',
        active: 1,
      );
      const channel = v2.ChannelsData(
        id: 1,
        sourceId: 1,
        streamUrl: 'http://stream.example.test/1.m3u8',
        nom: 'Canal Nord',
        nomNormalise: 'canal nord',
        position: 0,
      );

      await verifier.testWithDataIntegrity(
        oldVersion: 2,
        newVersion: 3,
        createOld: v2.DatabaseAtV2.new,
        createNew: v3.DatabaseAtV3.new,
        openTestedDatabase: (executor) => _AppDatabaseAt(executor, 3),
        createItems: (batch, oldDb) {
          batch
            ..insert(oldDb.sources, source)
            ..insert(oldDb.channels, channel);
        },
        validateItems: (newDb) async {
          expect(await newDb.select(newDb.channels).get(), [
            const v3.ChannelsData(
              id: 1,
              sourceId: 1,
              streamUrl: 'http://stream.example.test/1.m3u8',
              nom: 'Canal Nord',
              nomNormalise: 'canal nord',
              position: 0,
            ),
          ]);
          final fts = await newDb
              .customSelect(
                "SELECT name FROM sqlite_schema WHERE name LIKE '%fts%'",
              )
              .get();
          expect(fts, isEmpty);
        },
      );
    },
  );

  test('v3 → v4 garde sources, chaînes et favoris ; compte Xtream vide, '
      'guide vide (US05)', () async {
    const source = v3.SourcesData(
      id: 1,
      nom: 'Salon',
      type: 'm3u',
      url: 'http://playlist.example.test/salon.m3u',
      epgUrl: 'http://guide.example.test/salon.xml',
      majLe: 1764950400,
      active: 1,
    );
    const channel = v3.ChannelsData(
      id: 1,
      sourceId: 1,
      streamUrl: 'http://stream.example.test/1.m3u8',
      nom: 'Canal Nord',
      nomNormalise: 'canal nord',
      tvgId: 'canalnord.test',
      position: 0,
    );
    const favorite = v3.FavoritesData(
      sourceId: 1,
      streamUrl: 'http://stream.example.test/1.m3u8',
      ajouteLe: 1764950400,
    );

    await verifier.testWithDataIntegrity(
      oldVersion: 3,
      newVersion: 4,
      createOld: v3.DatabaseAtV3.new,
      createNew: v4.DatabaseAtV4.new,
      openTestedDatabase: (executor) => _AppDatabaseAt(executor, 4),
      createItems: (batch, oldDb) {
        batch
          ..insert(oldDb.sources, source)
          ..insert(oldDb.channels, channel)
          ..insert(oldDb.favorites, favorite);
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.sources).get(), [
          const v4.SourcesData(
            id: 1,
            nom: 'Salon',
            type: 'm3u',
            url: 'http://playlist.example.test/salon.m3u',
            epgUrl: 'http://guide.example.test/salon.xml',
            majLe: 1764950400,
            active: 1,
          ),
        ]);
        expect(await newDb.select(newDb.channels).get(), hasLength(1));
        expect(await newDb.select(newDb.favorites).get(), hasLength(1));
        expect(await newDb.select(newDb.epgChannels).get(), isEmpty);
        expect(await newDb.select(newDb.programmes).get(), isEmpty);
      },
    );
  });
}

/// Base de l'app arrêtée à [schemaVersion] : une migration vers une version
/// intermédiaire n'applique que ses étapes, pour être comparée au schéma
/// exporté de cette version.
///
/// Jusqu'à la v2, la base contient la table virtuelle `channels_fts` (T04,
/// retirée par US16) : le vérificateur de drift doit la connaître pour
/// ignorer ses tables internes (`channels_fts_data`…).
class _AppDatabaseAt extends AppDatabase {
  _AppDatabaseAt(super.executor, this.schemaVersion);

  @override
  final int schemaVersion;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => [
    ...super.allTables,
    if (schemaVersion < 3) v2.ChannelsFts(this),
  ];
}
