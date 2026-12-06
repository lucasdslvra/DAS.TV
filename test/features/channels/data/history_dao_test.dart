import 'dart:io';

import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/features/channels/data/drift_history_repository.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/channels/domain/history_repository.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DriftHistoryRepository history;
  late int sourceId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    history = DriftHistoryRepository(db);
    sourceId = await db
        .into(db.sources)
        .insert(
          SourcesCompanion.insert(
            nom: 'Maison',
            type: SourceKind.m3u,
            url: 'http://playlist.example.test/maison.m3u',
          ),
        );
  });
  tearDown(() => db.close());

  ChannelKey key(int n) =>
      ChannelKey(sourceId, 'http://stream.example.test/live/$n.ts');

  DateTime at(int minute) =>
      DateTime.utc(2026, 12, 5, 20).add(Duration(minutes: minute));

  Future<List<HistoryRow>> rows() => (db.select(
    db.history,
  )..orderBy([(h) => OrderingTerm.desc(h.vuLe)])).get();

  Future<void> addChannel(int source, int n, String name) => db
      .into(db.channels)
      .insert(
        ChannelsCompanion.insert(
          sourceId: source,
          streamUrl: 'http://stream.example.test/live/$n.ts',
          nom: name,
          nomNormalise: name.toLowerCase(),
          position: n,
        ),
      );

  Future<int> addSource(String name) => db
      .into(db.sources)
      .insert(
        SourcesCompanion.insert(
          nom: name,
          type: SourceKind.m3u,
          url: 'http://playlist.example.test/$name.m3u',
        ),
      );

  group('Historique de lecture (US02)', () {
    test('une lecture ajoute la clé stable source + URL', () async {
      await history.recordView(key(1), at: at(0));
      final all = await rows();
      expect(all, hasLength(1));
      expect(all.single.sourceId, sourceId);
      expect(all.single.streamUrl, key(1).streamUrl);
      expect(all.single.vuLe.isAtSameMomentAs(at(0)), isTrue);
    });

    test('sans doublon : revoir une chaîne met sa date à jour', () async {
      await history.recordView(key(1), at: at(0));
      await history.recordView(key(2), at: at(1));
      await history.recordView(key(1), at: at(2));
      final all = await rows();
      expect(all, hasLength(2));
      expect(all.first.streamUrl, key(1).streamUrl);
      expect(all.first.vuLe.isAtSameMomentAs(at(2)), isTrue);
    });

    test('50 entrées au plus : les plus anciennes partent', () async {
      for (var i = 0; i < maxHistoryEntries + 5; i++) {
        await history.recordView(key(i), at: at(i));
      }
      final all = await rows();
      expect(all, hasLength(maxHistoryEntries));
      expect(all.first.streamUrl, key(54).streamUrl);
      expect(all.last.streamUrl, key(5).streamUrl);
    });

    test('une chaîne ancienne revue reste dans les 50', () async {
      for (var i = 0; i < maxHistoryEntries; i++) {
        await history.recordView(key(i), at: at(i));
      }
      await history.recordView(key(0), at: at(100));
      await history.recordView(key(999), at: at(101));
      final urls = (await rows()).map((r) => r.streamUrl).toList();
      expect(urls, hasLength(maxHistoryEntries));
      expect(urls, contains(key(0).streamUrl));
      expect(urls, isNot(contains(key(1).streamUrl)));
    });

    test('supprimer la source vide son historique', () async {
      await history.recordView(key(1), at: at(0));
      await (db.delete(db.sources)..where((s) => s.id.equals(sourceId))).go();
      expect(await rows(), isEmpty);
    });
  });

  group('Dernière chaîne regardée (US14)', () {
    Future<String?> lastName() async =>
        (await history.watchLastWatched().first)?.name;

    setUp(() async {
      await addChannel(sourceId, 1, 'Canal Nord');
      await addChannel(sourceId, 2, 'Atlas Info');
    });

    test('aucune lecture : rien', () async {
      expect(await lastName(), isNull);
    });

    test('la plus récente, avec son nom et sa clé stable', () async {
      await history.recordView(key(1), at: at(0));
      await history.recordView(key(2), at: at(1));
      final channel = await history.watchLastWatched().first;
      expect(channel?.name, 'Atlas Info');
      expect(channel?.key, key(2));
      await history.recordView(key(1), at: at(2));
      expect(await lastName(), 'Canal Nord');
    });

    test(
      'une chaîne disparue est ignorée, la précédente la remplace',
      () async {
        await history.recordView(key(1), at: at(0));
        await history.recordView(key(3), at: at(1));
        expect(await lastName(), 'Canal Nord');
      },
    );

    test('les chaînes des sources désactivées n\'apparaissent pas', () async {
      final other = await db
          .into(db.sources)
          .insert(
            SourcesCompanion.insert(
              nom: 'Bureau',
              type: SourceKind.m3u,
              url: 'http://playlist.example.test/bureau.m3u',
            ),
          );
      await addChannel(other, 9, 'Horizon Sport');
      await history.recordView(key(1), at: at(0));
      await history.recordView(
        ChannelKey(other, 'http://stream.example.test/live/9.ts'),
        at: at(1),
      );
      expect(await lastName(), 'Horizon Sport');
      await (db.update(db.sources)..where((s) => s.id.equals(other))).write(
        const SourcesCompanion(active: Value(false)),
      );
      expect(await lastName(), 'Canal Nord');
    });

    test('suit les nouvelles lectures', () async {
      final names = history.watchLastWatched().map((c) => c?.name);
      final expectation = expectLater(
        names,
        emitsInOrder([null, 'Atlas Info']),
      );
      await Future<void>.delayed(Duration.zero);
      await history.recordView(key(2), at: at(0));
      await expectation;
    });
  });

  group('Chaînes récentes (US12)', () {
    Future<List<String>> recentNames([HistoryRepository? repo]) async => [
      for (final channel in await (repo ?? history).watchRecent().first)
        channel.name,
    ];

    setUp(() async {
      await addChannel(sourceId, 1, 'Canal Nord');
      await addChannel(sourceId, 2, 'Atlas Info');
      await addChannel(sourceId, 3, 'Méridien');
    });

    test('aucune lecture : liste vide', () async {
      expect(await recentNames(), isEmpty);
    });

    test('de la plus récente à la plus ancienne, avec la clé stable', () async {
      await history.recordView(key(1), at: at(0));
      await history.recordView(key(3), at: at(1));
      await history.recordView(key(2), at: at(2));
      expect(await recentNames(), ['Atlas Info', 'Méridien', 'Canal Nord']);
      await history.recordView(key(1), at: at(3));
      final recent = await history.watchRecent().first;
      expect(recent.map((c) => c.name), [
        'Canal Nord',
        'Atlas Info',
        'Méridien',
      ]);
      expect(recent.first.key, key(1));
    });

    test('une chaîne disparue est ignorée', () async {
      await history.recordView(key(1), at: at(0));
      await history.recordView(key(9), at: at(1));
      expect(await recentNames(), ['Canal Nord']);
    });

    test('sources désactivées ou supprimées exclues', () async {
      final other = await addSource('bureau');
      await addChannel(other, 7, 'Horizon Sport');
      await history.recordView(key(1), at: at(0));
      await history.recordView(
        ChannelKey(other, 'http://stream.example.test/live/7.ts'),
        at: at(1),
      );
      expect(await recentNames(), ['Horizon Sport', 'Canal Nord']);
      await (db.update(db.sources)..where((s) => s.id.equals(other))).write(
        const SourcesCompanion(active: Value(false)),
      );
      expect(await recentNames(), ['Canal Nord']);
      await (db.update(db.sources)..where((s) => s.id.equals(other))).write(
        const SourcesCompanion(active: Value(true)),
      );
      expect(await recentNames(), ['Horizon Sport', 'Canal Nord']);
      await (db.delete(db.sources)..where((s) => s.id.equals(other))).go();
      expect(await recentNames(), ['Canal Nord']);
    });

    test('suit les nouvelles lectures', () async {
      final names = history.watchRecent().map(
        (channels) => [for (final c in channels) c.name],
      );
      final expectation = expectLater(
        names,
        emitsInOrder([
          isEmpty,
          ['Méridien'],
        ]),
      );
      await Future<void>.delayed(Duration.zero);
      await history.recordView(key(3), at: at(0));
      await expectation;
    });

    test('persiste après redémarrage', () async {
      final dir = await Directory.systemTemp.createTemp('dastv_us12_');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/dastv.sqlite');

      var disk = AppDatabase(NativeDatabase(file));
      final source = await disk
          .into(disk.sources)
          .insert(
            SourcesCompanion.insert(
              nom: 'Maison',
              type: SourceKind.m3u,
              url: 'http://playlist.example.test/maison.m3u',
            ),
          );
      for (final (n, name) in [(1, 'Canal Nord'), (2, 'Atlas Info')]) {
        await disk
            .into(disk.channels)
            .insert(
              ChannelsCompanion.insert(
                sourceId: source,
                streamUrl: 'http://stream.example.test/live/$n.ts',
                nom: name,
                nomNormalise: name.toLowerCase(),
                position: n,
              ),
            );
      }
      final before = DriftHistoryRepository(disk);
      await before.recordView(
        ChannelKey(source, 'http://stream.example.test/live/2.ts'),
        at: at(0),
      );
      await before.recordView(
        ChannelKey(source, 'http://stream.example.test/live/1.ts'),
        at: at(1),
      );
      await disk.close();

      disk = AppDatabase(NativeDatabase(file));
      addTearDown(disk.close);
      expect(await recentNames(DriftHistoryRepository(disk)), [
        'Canal Nord',
        'Atlas Info',
      ]);
    });
  });
}
