// dart format width=80
import 'package:dastv/core/database/app_database.dart';
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;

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
            final db = AppDatabase(schema.newConnection());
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
        openTestedDatabase: AppDatabase.new,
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
}
