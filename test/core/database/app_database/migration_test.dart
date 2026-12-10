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
import 'generated/schema_v5.dart' as v5;
import 'generated/schema_v6.dart' as v6;
import 'generated/schema_v7.dart' as v7;
import 'generated/schema_v8.dart' as v8;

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

  test('v4 → v5 calcule les clés RG3 et le titre normalisé, rapproche les '
      'chaînes du guide de leur source (US04)', () async {
    const sources = [
      v4.SourcesData(
        id: 1,
        nom: 'Salon',
        type: 'xtream',
        url: 'http://xtream.example.test',
        active: 1,
      ),
      v4.SourcesData(
        id: 2,
        nom: 'Chambre',
        type: 'm3u',
        url: 'http://playlist.example.test/chambre.m3u',
        active: 1,
      ),
    ];
    v4.ChannelsData channel(int id, int sourceId, String nom, String? tvg) =>
        v4.ChannelsData(
          id: id,
          sourceId: sourceId,
          streamUrl: 'http://stream.example.test/$id.ts',
          nom: nom,
          nomNormalise: nom.toLowerCase(),
          tvgId: tvg,
          position: id,
        );
    final channels = [
      channel(1, 1, 'Canal Nord HD', 'canalnord.test'),
      channel(2, 1, 'Atlas Info FHD', null),
      channel(3, 1, 'Méridien', 'inconnu.test'),
      channel(4, 2, 'Canal Nord', 'canalnord.test'),
    ];
    const epgChannels = [
      v4.EpgChannelsData(id: 1, sourceId: 1, tvgId: 'canalnord.test'),
      v4.EpgChannelsData(
        id: 2,
        sourceId: 1,
        tvgId: 'atlas.test',
        nom: 'Atlas Info',
      ),
    ];
    const programme = v4.ProgrammesData(
      id: 1,
      epgChannelId: 1,
      debutUtc: 1764950400,
      finUtc: 1764954000,
      titre: 'Journal du soir élargi',
    );

    await verifier.testWithDataIntegrity(
      oldVersion: 4,
      newVersion: 5,
      createOld: v4.DatabaseAtV4.new,
      createNew: v5.DatabaseAtV5.new,
      openTestedDatabase: (executor) => _AppDatabaseAt(executor, 5),
      createItems: (batch, oldDb) {
        batch
          ..insertAll(oldDb.sources, sources)
          ..insertAll(oldDb.channels, channels)
          ..insertAll(oldDb.epgChannels, epgChannels)
          ..insert(oldDb.programmes, programme);
      },
      validateItems: (newDb) async {
        final rows = await (newDb.select(
          newDb.channels,
        )..orderBy([(c) => OrderingTerm(expression: c.id)])).get();
        expect(
          [for (final row in rows) (row.cleEpg, row.epgChannelId)],
          [
            ('canalnord', 1),
            ('atlasinfo', 2),
            ('meridien', null),
            // Le guide de la source 1 ne sert pas à la source 2.
            ('canalnord', null),
          ],
        );
        final guide = await newDb.select(newDb.epgChannels).get();
        expect([for (final row in guide) row.cle], [null, 'atlasinfo']);
        final programmes = await newDb.select(newDb.programmes).get();
        expect(programmes.single.titreNormalise, 'journal du soir elargi');
        expect(programmes.single.titre, 'Journal du soir élargi');
      },
    );
  });
  test('v5 → v6 garde sources, chaînes et favoris ; tables des films '
      'vides (US06)', () async {
    const source = v5.SourcesData(
      id: 1,
      nom: 'Salon',
      type: 'm3u',
      url: 'http://playlist.example.test/salon.m3u',
      active: 1,
    );
    const channel = v5.ChannelsData(
      id: 1,
      sourceId: 1,
      streamUrl: 'http://stream.example.test/1.m3u8',
      nom: 'Canal Nord',
      nomNormalise: 'canal nord',
      position: 0,
    );
    const favorite = v5.FavoritesData(
      sourceId: 1,
      streamUrl: 'http://stream.example.test/1.m3u8',
      ajouteLe: 1764950400,
    );
    await verifier.testWithDataIntegrity(
      oldVersion: 5,
      newVersion: 6,
      createOld: v5.DatabaseAtV5.new,
      createNew: v6.DatabaseAtV6.new,
      openTestedDatabase: (executor) => _AppDatabaseAt(executor, 6),
      createItems: (batch, oldDb) {
        batch
          ..insert(oldDb.sources, source)
          ..insert(oldDb.channels, channel)
          ..insert(oldDb.favorites, favorite);
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.sources).get(), hasLength(1));
        expect(await newDb.select(newDb.channels).get(), hasLength(1));
        expect(await newDb.select(newDb.favorites).get(), hasLength(1));
        expect(await newDb.select(newDb.vodItems).get(), isEmpty);
        expect(await newDb.select(newDb.vodDetails).get(), isEmpty);
      },
    );
  });

  test('v6 → v7 garde les films ; index de l\'ordre « derniers ajoutés '
      'd\'abord » (US06)', () async {
    const source = v6.SourcesData(
      id: 1,
      nom: 'Salon',
      type: 'm3u',
      url: 'http://playlist.example.test/salon.m3u',
      active: 1,
    );
    const movie = v6.VodItemsData(
      id: 1,
      sourceId: 1,
      type: 'movie',
      streamUrl: 'http://vod.example.test/movie/1.mkv',
      titre: 'Le Dernier Phare',
      titreNormalise: 'le dernier phare',
      position: 0,
    );
    await verifier.testWithDataIntegrity(
      oldVersion: 6,
      newVersion: 7,
      createOld: v6.DatabaseAtV6.new,
      createNew: v7.DatabaseAtV7.new,
      openTestedDatabase: (executor) => _AppDatabaseAt(executor, 7),
      createItems: (batch, oldDb) {
        batch
          ..insert(oldDb.sources, source)
          ..insert(oldDb.vodItems, movie);
      },
      validateItems: (newDb) async {
        final movies = await newDb.select(newDb.vodItems).get();
        expect(movies.single.titre, 'Le Dernier Phare');
        final index = await newDb
            .customSelect(
              "SELECT name FROM sqlite_master WHERE name = 'vod_items_latest'",
            )
            .get();
        expect(index, hasLength(1));
      },
    );
  });

  test('v7 → v8 garde films et favoris ; tables des séries et de la '
      'progression vides (US07)', () async {
    const source = v7.SourcesData(
      id: 1,
      nom: 'Salon',
      type: 'm3u',
      url: 'http://playlist.example.test/salon.m3u',
      active: 1,
    );
    const movie = v7.VodItemsData(
      id: 1,
      sourceId: 1,
      type: 'movie',
      streamUrl: 'http://vod.example.test/movie/1.mkv',
      titre: 'Le Dernier Phare',
      titreNormalise: 'le dernier phare',
      position: 0,
    );
    final favorite = v7.FavoritesData(
      sourceId: 1,
      streamUrl: 'http://vod.example.test/movie/1.mkv',
      ajouteLe: DateTime.utc(2026, 12, 1).millisecondsSinceEpoch ~/ 1000,
    );
    await verifier.testWithDataIntegrity(
      oldVersion: 7,
      newVersion: 8,
      createOld: v7.DatabaseAtV7.new,
      createNew: v8.DatabaseAtV8.new,
      openTestedDatabase: (executor) => _AppDatabaseAt(executor, 8),
      createItems: (batch, oldDb) {
        batch
          ..insert(oldDb.sources, source)
          ..insert(oldDb.vodItems, movie)
          ..insert(oldDb.favorites, favorite);
      },
      validateItems: (newDb) async {
        expect(
          (await newDb.select(newDb.vodItems).get()).single.titre,
          'Le Dernier Phare',
        );
        expect(await newDb.select(newDb.favorites).get(), hasLength(1));
        expect(await newDb.select(newDb.series).get(), isEmpty);
        expect(await newDb.select(newDb.playbackProgress).get(), isEmpty);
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
