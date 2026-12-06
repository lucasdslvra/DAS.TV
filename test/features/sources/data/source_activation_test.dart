import 'dart:convert';

import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/core/security/secure_vault.dart';
import 'package:dastv/features/channels/data/drift_channel_repository.dart';
import 'package:dastv/features/channels/data/drift_favorites_repository.dart';
import 'package:dastv/features/channels/data/drift_history_repository.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/player/domain/live_queue.dart';
import 'package:dastv/features/sources/data/drift_playlist_importer.dart';
import 'package:dastv/features/sources/data/drift_source_repository.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

const _maison = '''
#EXTM3U
#EXTINF:-1 group-title="Info",Canal Nord
http://stream.example.test/maison/1.ts
#EXTINF:-1 group-title="Sport",Horizon Sport
http://stream.example.test/maison/2.ts
''';

const _bureau = '''
#EXTM3U
#EXTINF:-1 group-title="Info",Atlas Info
http://stream.example.test/bureau/1.ts
#EXTINF:-1 group-title="Docs",Découverte HD
http://stream.example.test/bureau/2.ts
''';

/// US11 : désactiver une source masque ses chaînes partout (liste,
/// groupes, recherche, favoris, accueil, zapping) sans supprimer ses
/// données ; la réactiver les rétablit.
void main() {
  late AppDatabase db;
  late DriftSourceRepository sources;
  late DriftChannelRepository channels;
  late DriftFavoritesRepository favorites;
  late DriftHistoryRepository history;
  late int maison;
  late int bureau;

  Future<int> import(String name, String playlist) async {
    final report = await DriftPlaylistImporter(db).importNewSource(
      draft: M3uSourceDraft(name: name, url: 'http://$name.example.test/'),
      bytes: utf8.encode(playlist),
      untitledName: 'Chaîne {n}',
    );
    return report.sourceId;
  }

  Future<List<String>> names(ChannelFilter filter) async => [
    for (final channel in await channels.watchChannels(filter).first)
      channel.name,
  ];

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    sources = DriftSourceRepository(db, SecureVault());
    channels = DriftChannelRepository(db);
    favorites = DriftFavoritesRepository(db);
    history = DriftHistoryRepository(db);
    maison = await import('Maison', _maison);
    bureau = await import('Bureau', _bureau);
    final at = DateTime.utc(2026, 12, 6, 20);
    await favorites.add(
      ChannelKey(bureau, 'http://stream.example.test/bureau/1.ts'),
      at: at,
    );
    await favorites.add(
      ChannelKey(maison, 'http://stream.example.test/maison/1.ts'),
      at: at.add(const Duration(minutes: 1)),
    );
    await history.recordView(
      ChannelKey(maison, 'http://stream.example.test/maison/2.ts'),
      at: at,
    );
    await history.recordView(
      ChannelKey(bureau, 'http://stream.example.test/bureau/2.ts'),
      at: at.add(const Duration(minutes: 5)),
    );
  });
  tearDown(() => db.close());

  test('désactiver masque les chaînes partout, sans rien effacer', () async {
    await sources.setActive(bureau, active: false);

    expect(await names(const AllChannels()), ['Canal Nord', 'Horizon Sport']);
    expect(await channels.watchGroups().first, ['Info', 'Sport']);
    expect(await channels.watchCount().first, 2);
    expect(await names(const SearchChannels('atlas')), isEmpty);
    expect(await names(const FavoriteChannels()), ['Canal Nord']);
    // Accueil : la dernière chaîne regardée de Bureau est ignorée.
    expect((await history.watchLastWatched().first)?.name, 'Horizon Sport');
    // Zapping : la file part de la liste affichée, sans Bureau.
    final queue = LiveQueue(
      await channels.watchChannels(const AllChannels()).first,
    );
    expect(queue.nextChannel.name, 'Horizon Sport');
    expect(queue.next().nextChannel.name, 'Canal Nord');

    // Les données restent : chaînes, favoris, historique.
    expect(await db.channels.count().getSingle(), 4);
    expect(await db.favorites.count().getSingle(), 2);
    expect(await db.history.count().getSingle(), 2);
    final listed = await sources.watchSources().first;
    expect(
      [for (final s in listed) (s.name, s.active, s.channelCount)],
      [('Maison', true, 2), ('Bureau', false, 2)],
    );
    expect(await sources.watchActiveCount().first, 1);
  });

  test('réactiver rétablit chaînes, favoris et accueil', () async {
    await sources.setActive(bureau, active: false);
    await sources.setActive(bureau, active: true);

    expect(await names(const AllChannels()), [
      'Canal Nord',
      'Horizon Sport',
      'Atlas Info',
      'Découverte HD',
    ]);
    expect(await names(const SearchChannels('atlas')), ['Atlas Info']);
    expect(await names(const FavoriteChannels()), ['Atlas Info', 'Canal Nord']);
    expect((await history.watchLastWatched().first)?.name, 'Découverte HD');
  });

  test('la liste se met à jour dès le changement', () async {
    final updates = channels
        .watchChannels(const AllChannels())
        .map((list) => list.length);
    final expectation = expectLater(updates, emitsInOrder([4, 2, 4]));
    await pumpEventQueue();
    await sources.setActive(maison, active: false);
    await pumpEventQueue();
    await sources.setActive(maison, active: true);
    await expectation;
  });
}
