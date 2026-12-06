import 'dart:convert';

import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/core/security/secure_vault.dart';
import 'package:dastv/features/channels/data/drift_channel_repository.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/sources/data/drift_playlist_importer.dart';
import 'package:dastv/features/sources/data/drift_source_repository.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Playlist de test : noms fictifs, accents, casse et jokers SQL.
const _playlist = '''
#EXTM3U
#EXTINF:-1 group-title="Généralistes",Canal Nord HD
http://stream.example.test/live/1.ts
#EXTINF:-1 group-title="Info",Atlas Info
http://stream.example.test/live/2.ts
#EXTINF:-1 group-title="Généralistes",Découverte HD
http://stream.example.test/live/3.ts
#EXTINF:-1 group-title="Sport",ÉTÉ SPORT
http://stream.example.test/live/4.ts
#EXTINF:-1 group-title="Sport",Horizon Sport
http://stream.example.test/live/5.ts
#EXTINF:-1 group-title="Musique",Musique 100%
http://stream.example.test/live/6.ts
#EXTINF:-1 group-title="Musique",Musique 1000
http://stream.example.test/live/7.ts
#EXTINF:-1 group-title="Musique",Radio_Nord
http://stream.example.test/live/8.ts
#EXTINF:-1 group-title="Musique",Radio Nord
http://stream.example.test/live/9.ts
''';

void main() {
  late AppDatabase db;
  late DriftChannelRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = DriftChannelRepository(db);
  });
  tearDown(() => db.close());

  Future<int> import(String name, String playlist) async =>
      (await DriftPlaylistImporter(db).importNewSource(
        draft: M3uSourceDraft(
          name: name,
          url: 'http://playlist.example.test/$name.m3u',
        ),
        bytes: Uint8List.fromList(utf8.encode(playlist)),
        untitledName: 'Chaîne {n}',
      )).sourceId;

  Future<List<String>> search(String query) async => [
    for (final channel
        in await repository.watchChannels(SearchChannels(query)).first)
      channel.name,
  ];

  group('Recherche de chaînes (US03)', () {
    setUp(() => import('Maison', _playlist));

    test('rien avant le 2e caractère', () async {
      expect(await search(''), isEmpty);
      expect(await search('c'), isEmpty);
      expect(await search('  é  '), isEmpty);
    });

    test('filtre dès le 2e caractère, au milieu des mots aussi', () async {
      expect(
        await search('or'),
        [
          'Canal Nord HD',
          'Horizon Sport',
          'ÉTÉ SPORT',
          'Radio_Nord',
          'Radio Nord',
        ]..sort(_byPlaylist),
      );
      expect(await search('at'), ['Atlas Info']);
    });

    test('insensible à la casse', () async {
      expect(await search('CANAL'), ['Canal Nord HD']);
      expect(await search('atlas INFO'), ['Atlas Info']);
    });

    test('insensible aux accents, dans les deux sens', () async {
      expect(await search('decouverte'), ['Découverte HD']);
      expect(await search('DÉCOUVERTE'), ['Découverte HD']);
      expect(await search('ete'), ['ÉTÉ SPORT']);
      expect(await search('Été sport'), ['ÉTÉ SPORT']);
      // Forme décomposée (« e » + accent combinant).
      expect(await search('De\u0301couverte'), ['Découverte HD']);
    });

    test('espaces regroupés et ignorés en bord de saisie', () async {
      expect(await search('  horizon   sport '), ['Horizon Sport']);
    });

    test('% et _ cherchés tels quels, pas comme jokers', () async {
      expect(await search('100%'), ['Musique 100%']);
      expect(await search('o_n'), ['Radio_Nord']);
      expect(await search(r'\n'), isEmpty);
    });

    test('ignore le groupe et garde l\'ordre des playlists', () async {
      final second = await import('Bureau', '''
#EXTM3U
#EXTINF:-1 group-title="Info",Atlas Monde
http://stream.example.test/bureau/1.ts
''');
      final results = await repository
          .watchChannels(const SearchChannels('atlas'))
          .first;
      expect(results.map((c) => c.name), ['Atlas Info', 'Atlas Monde']);
      expect(results.last.sourceId, second);
    });

    test('limitée aux sources actives', () async {
      final second = await import('Bureau', '''
#EXTM3U
#EXTINF:-1,Atlas Monde
http://stream.example.test/bureau/1.ts
''');
      await (db.update(db.sources)..where((s) => s.id.equals(second))).write(
        const SourcesCompanion(active: Value(false)),
      );
      expect(await search('atlas'), ['Atlas Info']);
    });

    test('suit les changements de la base', () async {
      final stream = repository.watchChannels(const SearchChannels('nord'));
      expect(stream.map((list) => list.length), emitsInOrder([3, 2]));
      await Future<void>.delayed(Duration.zero);
      await (db.delete(
        db.channels,
      )..where((c) => c.nom.equals('Radio Nord'))).go();
    });
  });

  group('Recherche globale (US16)', () {
    const bureau = '''
#EXTM3U
#EXTINF:-1 group-title="Info",Canal Nord HD
http://stream.example.test/live/1.ts
#EXTINF:-1 group-title="Info",Canal Sud
http://stream.example.test/bureau/2.ts
''';

    test('la même chaîne dans deux sources : deux résultats, chacun avec '
        'sa source (RG2)', () async {
      await import('Maison', _playlist);
      await import('Bureau', bureau);
      final results = await repository
          .watchChannels(const SearchChannels('CANAL'))
          .first;
      expect(
        [for (final channel in results) (channel.name, channel.sourceName)],
        [
          ('Canal Nord HD', 'Maison'),
          ('Canal Nord HD', 'Bureau'),
          ('Canal Sud', 'Bureau'),
        ],
      );
      // Même URL de flux, deux clés distinctes.
      expect(results[0].streamUrl, results[1].streamUrl);
      expect(results[0].key, isNot(results[1].key));
    });

    test('nombre de sources actives', () async {
      final sources = DriftSourceRepository(db, SecureVault());
      expect(await sources.watchActiveCount().first, 0);
      await import('Maison', _playlist);
      final second = await import('Bureau', bureau);
      expect(await sources.watchActiveCount().first, 2);
      await (db.update(db.sources)..where((s) => s.id.equals(second))).write(
        const SourcesCompanion(active: Value(false)),
      );
      expect(await sources.watchActiveCount().first, 1);
      expect(await search('canal'), ['Canal Nord HD']);
    });
  });

  // Mesure indicative (PC : environ 5 ms) ; seuil large pour la CI.
  test('10 000 chaînes : une recherche en moins de 200 ms', () async {
    final buffer = StringBuffer('#EXTM3U\n');
    for (var i = 0; i < 10000; i++) {
      buffer
        ..writeln('#EXTINF:-1 group-title="G${i % 40}",Chaîne Été $i')
        ..writeln('http://stream.example.test/charge/$i.ts');
    }
    await import('Charge', buffer.toString());
    await search('zz'); // Préparation de la requête.
    final watch = Stopwatch()..start();
    final results = await search('ete 99');
    watch.stop();
    expect(results, hasLength(111)); // 99, 990–999, 9900–9999.
    // ignore: avoid_print
    print('Recherche sur 10 000 chaînes : ${watch.elapsedMilliseconds} ms');
    expect(watch.elapsedMilliseconds, lessThan(200));
  });
}

/// Ordre de la playlist de test.
int _byPlaylist(String a, String b) =>
    _order.indexOf(a).compareTo(_order.indexOf(b));

final _order = [
  for (final line in _playlist.split('\n'))
    if (line.startsWith('#EXTINF')) line.substring(line.indexOf(',') + 1),
];
