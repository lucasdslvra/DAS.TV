import 'dart:convert';

import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/features/channels/data/drift_channel_repository.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/sources/data/drift_playlist_importer.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../sources/data/m3u_fixtures.dart';

void main() {
  late AppDatabase db;
  late DriftChannelRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = DriftChannelRepository(db);
  });
  tearDown(() => db.close());

  Future<int> import(String fixtureName, String name) async =>
      (await DriftPlaylistImporter(db).importNewSource(
        draft: M3uSourceDraft(
          name: name,
          url: 'http://playlist.example.test/$name.m3u',
        ),
        bytes: fixtureBytes(fixtureName),
        untitledName: 'Chaîne {n}',
      )).sourceId;

  group('Chaînes groupées par group-title (US01)', () {
    test(
      'groupes dans l\'ordre d\'apparition, « Sans groupe » en dernier',
      () async {
        await import('valide.m3u', 'Maison');
        expect(await repository.watchGroups().first, [
          'Généralistes',
          'Info',
          'Sport',
          null,
        ]);
      },
    );

    test('toutes les chaînes, dans l\'ordre de la playlist', () async {
      await import('valide.m3u', 'Maison');
      final channels = await repository
          .watchChannels(const AllChannels())
          .first;
      expect(channels.map((c) => c.name), [
        'Canal Nord HD',
        'Atlas Info',
        'Horizon Sport',
        'Découverte HD',
        'Méridien',
        'Atlas Info Régions',
      ]);
      expect(channels.first.logo, 'http://logos.example.test/cn.png');
      expect(await repository.watchCount().first, 6);
    });

    test('filtre par groupe, et « Sans groupe »', () async {
      await import('valide.m3u', 'Maison');
      final info = await repository
          .watchChannels(const GroupChannels('Info'))
          .first;
      expect(info.map((c) => c.name), ['Atlas Info', 'Atlas Info Régions']);
      final ungrouped = await repository
          .watchChannels(const GroupChannels(null))
          .first;
      expect(ungrouped.map((c) => c.name), ['Méridien']);
    });

    test('groupes communs à deux sources fusionnés', () async {
      await import('valide.m3u', 'Maison');
      await import('doublons.m3u', 'Bureau');
      expect(await repository.watchGroups().first, [
        'Généralistes',
        'Info',
        'Sport',
        null,
      ]);
      final info = await repository
          .watchChannels(const GroupChannels('Info'))
          .first;
      expect(info, hasLength(4));
    });

    test('groupes et nombre de chaînes de chacun (Direct TV, T10)', () async {
      await import('valide.m3u', 'Maison');
      await import('doublons.m3u', 'Bureau');
      final counts = await repository.watchGroupCounts().first;
      expect(
        counts.map((group) => group.group),
        await repository.watchGroups().first,
      );
      final info = counts.firstWhere((group) => group.group == 'Info');
      expect(info.count, 4);
      expect(
        counts.fold<int>(0, (sum, group) => sum + group.count),
        await repository.watchCount().first,
      );
    });

    test('source désactivée : ses chaînes et groupes disparaissent', () async {
      final maison = await import('valide.m3u', 'Maison');
      await import('bom_crlf.m3u', 'Bureau');
      await (db.update(db.sources)..where((s) => s.id.equals(maison))).write(
        const SourcesCompanion(active: Value(false)),
      );
      expect(await repository.watchGroups().first, ['Info', 'Sport']);
      expect(await repository.watchCount().first, 2);
      expect(await repository.watchGroupCounts().first, const [
        ChannelGroupCount('Info', 1),
        ChannelGroupCount('Sport', 1),
      ]);
    });

    test('la liste suit un nouvel import', () async {
      final stream = repository.watchCount();
      final counts = <int>[];
      final subscription = stream.listen(counts.add);
      addTearDown(subscription.cancel);
      await pumpEventQueue();
      await import('valide.m3u', 'Maison');
      await pumpEventQueue();
      expect(counts.first, 0);
      expect(counts.last, 6);
    });

    test('10 000 chaînes chargées', () async {
      final bytes = utf8.encode(
        '#EXTM3U\n${[for (var i = 0; i < 10000; i++) '#EXTINF:-1 group-title="G${i % 8}",Canal Nord $i\nhttp://stream.example.test/$i.ts'].join('\n')}\n',
      );
      await DriftPlaylistImporter(db).importNewSource(
        draft: const M3uSourceDraft(
          name: 'Maison',
          url: 'http://playlist.example.test/liste.m3u',
        ),
        bytes: bytes,
        untitledName: 'Chaîne {n}',
      );
      final channels = await repository
          .watchChannels(const AllChannels())
          .first;
      expect(channels, hasLength(10000));
      expect(await repository.watchGroups().first, hasLength(8));
    });
  });

  group('En-têtes HTTP du flux (US02)', () {
    test('chaîne (#EXTVLCOPT), puis source, sinon rien', () async {
      await DriftPlaylistImporter(db).importNewSource(
        draft: const M3uSourceDraft(
          name: 'Maison',
          url: 'http://playlist.example.test/maison.m3u',
          userAgent: 'Source-Test/2.0',
        ),
        bytes: fixtureBytes('valide.m3u'),
        untitledName: 'Chaîne {n}',
      );
      final channels = await repository
          .watchChannels(const AllChannels())
          .first;
      final horizon = channels.firstWhere((c) => c.name == 'Horizon Sport');
      expect(horizon.userAgent, 'Lecteur-Test/1.0');
      expect(horizon.referer, 'http://portail.example.test/');
      final atlas = channels.firstWhere((c) => c.name == 'Atlas Info');
      expect(atlas.userAgent, 'Source-Test/2.0');
      expect(atlas.referer, isNull);
    });
  });
}
