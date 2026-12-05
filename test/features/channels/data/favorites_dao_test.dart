import 'dart:io';

import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/features/channels/data/drift_channel_repository.dart';
import 'package:dastv/features/channels/data/drift_favorites_repository.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/sources/data/drift_playlist_importer.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../sources/data/m3u_fixtures.dart';

void main() {
  late AppDatabase db;
  late DriftFavoritesRepository favorites;
  late DriftChannelRepository channels;

  setUpAll(() {
    // Le test de redémarrage ouvre deux fois la même base, l'une après
    // l'autre.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  void open(QueryExecutor executor) {
    db = AppDatabase(executor);
    favorites = DriftFavoritesRepository(db);
    channels = DriftChannelRepository(db);
  }

  Future<int> import(String name) async =>
      (await DriftPlaylistImporter(db).importNewSource(
        draft: M3uSourceDraft(
          name: name,
          url: 'http://playlist.example.test/$name.m3u',
        ),
        bytes: fixtureBytes('valide.m3u'),
        untitledName: 'Chaîne {n}',
      )).sourceId;

  ChannelKey key(int sourceId, int n) => ChannelKey(
    sourceId,
    'http://stream.example.test:8080/live/user/pass/$n.ts',
  );

  DateTime at(int minute) =>
      DateTime.utc(2026, 12, 5, 20).add(Duration(minutes: minute));

  Future<List<String>> favoriteNames() async => [
    for (final channel
        in await channels.watchChannels(const FavoriteChannels()).first)
      channel.name,
  ];

  group('Favoris en base (US03)', () {
    late int sourceId;

    setUp(() async {
      open(NativeDatabase.memory());
      sourceId = await import('Maison');
    });
    tearDown(() => db.close());

    test('un ajout enregistre la clé stable source + URL', () async {
      await favorites.add(key(sourceId, 2), at: at(0));
      final rows = await db.select(db.favorites).get();
      expect(rows, hasLength(1));
      expect(rows.single.sourceId, sourceId);
      expect(rows.single.streamUrl, key(sourceId, 2).streamUrl);
      expect(rows.single.ajouteLe.isAtSameMomentAs(at(0)), isTrue);
      expect(await favorites.watchKeys().first, {key(sourceId, 2)});
    });

    test('onglet trié par date d\'ajout, le plus ancien en premier', () async {
      await favorites.add(key(sourceId, 4), at: at(0));
      await favorites.add(key(sourceId, 1), at: at(1));
      await favorites.add(key(sourceId, 3), at: at(2));
      expect(await favoriteNames(), [
        'Découverte HD',
        'Canal Nord HD',
        'Horizon Sport',
      ]);
    });

    test('ajouter de nouveau garde la date du premier ajout', () async {
      await favorites.add(key(sourceId, 1), at: at(0));
      await favorites.add(key(sourceId, 2), at: at(1));
      await favorites.add(key(sourceId, 1), at: at(2));
      expect(await favoriteNames(), ['Canal Nord HD', 'Atlas Info']);
    });

    test('retirer un favori', () async {
      await favorites.add(key(sourceId, 1), at: at(0));
      await favorites.add(key(sourceId, 2), at: at(1));
      await favorites.remove(key(sourceId, 1));
      await favorites.remove(key(sourceId, 5)); // Absent : sans effet.
      expect(await favoriteNames(), ['Atlas Info']);
      expect(await favorites.watchKeys().first, {key(sourceId, 2)});
    });

    test(
      'même chaîne dans deux sources : deux favoris distincts (RG2)',
      () async {
        final other = await import('Bureau');
        await favorites.add(key(other, 1), at: at(0));
        final list = await channels
            .watchChannels(const FavoriteChannels())
            .first;
        expect(list.single.sourceId, other);
      },
    );

    test('survit au rafraîchissement de la source (RG4), masqué tant que '
        'sa chaîne manque', () async {
      await favorites.add(key(sourceId, 1), at: at(0));
      await favorites.add(key(sourceId, 2), at: at(1));

      // Rafraîchissement : les chaînes sont remplacées, ids internes neufs ;
      // la chaîne 2 n'est plus dans la playlist.
      final before = await db.select(db.channels).get();
      await db.delete(db.channels).go();
      await db.batch((batch) {
        batch.insertAll(db.channels, [
          for (final row in before)
            if (row.streamUrl != key(sourceId, 2).streamUrl)
              row.toCompanion(true).copyWith(id: const Value.absent()),
        ]);
      });
      expect(await favoriteNames(), ['Canal Nord HD']);
      expect(await favorites.watchKeys().first, hasLength(2));

      // La chaîne revient : son favori aussi, à sa place.
      final atlas = before.firstWhere(
        (row) => row.streamUrl == key(sourceId, 2).streamUrl,
      );
      await db
          .into(db.channels)
          .insert(atlas.toCompanion(true).copyWith(id: const Value.absent()));
      expect(await favoriteNames(), ['Canal Nord HD', 'Atlas Info']);
    });

    test('masqués avec leur source désactivée, supprimés avec elle', () async {
      await favorites.add(key(sourceId, 1), at: at(0));
      await (db.update(db.sources)..where((s) => s.id.equals(sourceId))).write(
        const SourcesCompanion(active: Value(false)),
      );
      expect(await favoriteNames(), isEmpty);
      expect(await favorites.watchKeys().first, hasLength(1));

      await (db.delete(db.sources)..where((s) => s.id.equals(sourceId))).go();
      expect(await db.select(db.favorites).get(), isEmpty);
    });

    test('la liste suit les ajouts et retraits', () async {
      final stream = channels
          .watchChannels(const FavoriteChannels())
          .map((list) => list.map((c) => c.name).toList());
      expect(
        stream,
        emitsInOrder([
          isEmpty,
          ['Atlas Info'],
          isEmpty,
        ]),
      );
      await Future<void>.delayed(Duration.zero);
      await favorites.add(key(sourceId, 2), at: at(0));
      await Future<void>.delayed(Duration.zero);
      await favorites.remove(key(sourceId, 2));
    });
  });

  test('persistent après redémarrage (base sur disque, US03)', () async {
    final directory = await Directory.systemTemp.createTemp('dastv_favoris_');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/dastv.sqlite');

    open(NativeDatabase(file));
    final sourceId = await import('Maison');
    await favorites.add(key(sourceId, 3), at: at(0));
    await favorites.add(key(sourceId, 1), at: at(1));
    await db.close();

    open(NativeDatabase(file));
    addTearDown(() => db.close());
    expect(await favoriteNames(), ['Horizon Sport', 'Canal Nord HD']);
  });
}
