import 'dart:convert';

import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/core/security/secure_vault.dart';
import 'package:dastv/features/channels/data/drift_channel_repository.dart';
import 'package:dastv/features/channels/data/drift_favorites_repository.dart';
import 'package:dastv/features/channels/data/drift_history_repository.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/epg/domain/epg_importer.dart';
import 'package:dastv/features/epg/presentation/epg_providers.dart';
import 'package:dastv/features/sources/data/drift_playlist_importer.dart';
import 'package:dastv/features/sources/data/drift_source_repository.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:dastv/features/sources/domain/playlist_loader.dart';
import 'package:dastv/features/sources/domain/source_naming.dart';
import 'package:dastv/features/sources/presentation/source_refresh_controller.dart';
import 'package:dastv/features/sources/presentation/sources_providers.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../presentation/sources_fakes.dart';

const _avant = '''
#EXTM3U url-tvg="http://guide.example.test/avant.xml"
#EXTINF:-1 group-title="Info",Canal Nord
http://stream.example.test/1.ts
#EXTINF:-1 group-title="Info",Atlas Info
http://stream.example.test/2.ts
#EXTINF:-1 group-title="Sport",Horizon Sport
http://stream.example.test/3.ts
''';

/// Après rafraîchissement : Atlas Info a disparu, Découverte HD arrive,
/// Canal Nord change de nom et de groupe.
const _apres = '''
#EXTM3U url-tvg="http://guide.example.test/apres.xml"
#EXTINF:-1 group-title="Sport",Horizon Sport
http://stream.example.test/3.ts
#EXTINF:-1 group-title="Généralistes",Canal Nord HD
http://stream.example.test/1.ts
#EXTINF:-1 group-title="Docs",Découverte HD
http://stream.example.test/4.ts
''';

final _importedAt = DateTime.utc(2026, 12, 5, 8);
final _refreshedAt = DateTime.utc(2026, 12, 6, 9);

void main() {
  late AppDatabase db;
  late DateTime now;
  late DriftPlaylistImporter importer;
  late DriftChannelRepository channels;
  late DriftFavoritesRepository favorites;
  late DriftHistoryRepository history;
  late int sourceId;

  Future<SourceRow> sourceRow() =>
      (db.select(db.sources)..where((s) => s.id.equals(sourceId))).getSingle();

  Future<List<String>> names([
    ChannelFilter filter = const AllChannels(),
  ]) async => [
    for (final channel in await channels.watchChannels(filter).first)
      channel.name,
  ];

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    now = _importedAt;
    importer = DriftPlaylistImporter(db, clock: () => now);
    channels = DriftChannelRepository(db);
    favorites = DriftFavoritesRepository(db);
    history = DriftHistoryRepository(db);
    sourceId = (await importer.importNewSource(
      draft: const M3uSourceDraft(
        name: 'Maison',
        url: 'http://playlist.example.test/maison.m3u',
      ),
      bytes: utf8.encode(_avant),
      untitledName: 'Chaîne {n}',
    )).sourceId;
    await favorites.add(
      ChannelKey(sourceId, 'http://stream.example.test/1.ts'),
      at: _importedAt,
    );
    await favorites.add(
      ChannelKey(sourceId, 'http://stream.example.test/2.ts'),
      at: _importedAt,
    );
    await history.recordView(
      ChannelKey(sourceId, 'http://stream.example.test/1.ts'),
      at: _importedAt,
    );
    now = _refreshedAt;
  });
  tearDown(() => db.close());

  group('Rafraîchir (US11, RG4)', () {
    test('remplace les chaînes, garde favoris et historique', () async {
      final report = await importer.refreshSource(
        sourceId: sourceId,
        bytes: utf8.encode(_apres),
        untitledName: 'Chaîne {n}',
      );

      expect(report.sourceId, sourceId);
      expect(report.channelCount, 3);
      expect(await names(), [
        'Horizon Sport',
        'Canal Nord HD',
        'Découverte HD',
      ]);
      expect(await channels.watchGroups().first, [
        'Sport',
        'Généralistes',
        'Docs',
      ]);
      // Favoris et historique tiennent par la clé stable source + URL.
      expect(await db.favorites.count().getSingle(), 2);
      expect(await db.history.count().getSingle(), 1);
      expect(await names(const FavoriteChannels()), ['Canal Nord HD']);
      expect((await history.watchLastWatched().first)?.name, 'Canal Nord HD');
      // Le favori d'Atlas Info reste en base : il revient avec la chaîne.
      await importer.refreshSource(
        sourceId: sourceId,
        bytes: utf8.encode(_avant),
        untitledName: 'Chaîne {n}',
      );
      expect(await names(const FavoriteChannels()), [
        'Canal Nord',
        'Atlas Info',
      ]);
    });

    test('les chaînes récentes survivent au rafraîchissement (US12)', () async {
      await history.recordView(
        ChannelKey(sourceId, 'http://stream.example.test/2.ts'),
        at: _refreshedAt,
      );
      Future<List<String>> recent() async => [
        for (final channel in await history.watchRecent().first) channel.name,
      ];
      expect(await recent(), ['Atlas Info', 'Canal Nord']);
      await importer.refreshSource(
        sourceId: sourceId,
        bytes: utf8.encode(_apres),
        untitledName: 'Chaîne {n}',
      );
      // Atlas Info a disparu : son entrée reste, la chaîne n'est plus listée.
      expect(await recent(), ['Canal Nord HD']);
      await importer.refreshSource(
        sourceId: sourceId,
        bytes: utf8.encode(_avant),
        untitledName: 'Chaîne {n}',
      );
      expect(await recent(), ['Atlas Info', 'Canal Nord']);
    });

    test('met à jour maj_le, garde l\'URL du guide enregistrée', () async {
      await importer.refreshSource(
        sourceId: sourceId,
        bytes: utf8.encode(_apres),
        untitledName: 'Chaîne {n}',
      );
      final row = await sourceRow();
      expect(row.majLe?.toUtc(), _refreshedAt);
      expect(row.epgUrl, 'http://guide.example.test/avant.xml');
      expect(row.url, 'http://playlist.example.test/maison.m3u');
      expect(row.nom, 'Maison');
    });

    test('sans URL du guide, reprend celle de la playlist', () async {
      await (db.update(db.sources)..where((s) => s.id.equals(sourceId))).write(
        const SourcesCompanion(epgUrl: Value(null)),
      );
      await importer.refreshSource(
        sourceId: sourceId,
        bytes: utf8.encode(_apres),
        untitledName: 'Chaîne {n}',
      );
      expect((await sourceRow()).epgUrl, 'http://guide.example.test/apres.xml');
    });

    test('fichier local choisi de nouveau : l\'URL suit le fichier', () async {
      await importer.refreshSource(
        sourceId: sourceId,
        bytes: utf8.encode(_apres),
        untitledName: 'Chaîne {n}',
        url: localFileSourceUrl('maison-v2.m3u'),
      );
      expect((await sourceRow()).url, 'file:///maison-v2.m3u');
    });

    test(
      'grande playlist : même résultat hors de l\'isolate principal',
      () async {
        final buffer = StringBuffer('#EXTM3U\n');
        for (var i = 0; i < 1200; i++) {
          buffer
            ..writeln('#EXTINF:-1 group-title="G",Chaîne Test $i')
            ..writeln('http://stream.example.test/$i.ts');
        }
        var isolated = 0;
        final big = DriftPlaylistImporter(
          db,
          clock: () => now,
          compute: <R>(database, computation) async {
            isolated++;
            return computation(database);
          },
        );
        final report = await big.refreshSource(
          sourceId: sourceId,
          bytes: utf8.encode(buffer.toString()),
          untitledName: 'Chaîne {n}',
        );
        expect(isolated, 1);
        expect(report.channelCount, 1200);
        expect(await channels.watchCount().first, 1200);
        expect(await db.favorites.count().getSingle(), 2);
      },
    );

    test('échec : les chaînes et maj_le restent', () async {
      await expectLater(
        importer.refreshSource(
          sourceId: sourceId,
          bytes: utf8.encode('<html>portail</html>'),
          untitledName: 'Chaîne {n}',
        ),
        throwsA(
          isA<PlaylistImportException>().having(
            (e) => e.failure,
            'failure',
            PlaylistImportFailure.notM3u,
          ),
        ),
      );
      expect(await names(), ['Canal Nord', 'Atlas Info', 'Horizon Sport']);
      expect((await sourceRow()).majLe?.toUtc(), _importedAt);
    });

    test('source supprimée entre temps : sourceMissing', () async {
      await expectLater(
        importer.refreshSource(
          sourceId: sourceId + 99,
          bytes: utf8.encode(_apres),
          untitledName: 'Chaîne {n}',
        ),
        throwsA(
          isA<PlaylistImportException>().having(
            (e) => e.failure,
            'failure',
            PlaylistImportFailure.sourceMissing,
          ),
        ),
      );
    });
  });

  group('Rafraîchir depuis l\'écran (contrôleur)', () {
    late FakeLoader loader;
    late FakeEpgImporter epg;
    late ProviderContainer container;
    PickedPlaylistFile? picked;

    setUp(() {
      loader = FakeLoader();
      epg = FakeEpgImporter();
      picked = null;
      container = ProviderContainer(
        overrides: [
          sourceRepositoryProvider.overrideWithValue(
            DriftSourceRepository(db, SecureVault()),
          ),
          playlistImporterProvider.overrideWithValue(importer),
          playlistLoaderProvider.overrideWithValue(loader),
          playlistFilePickerProvider.overrideWithValue(() async => picked),
          epgImporterProvider.overrideWithValue(epg),
        ],
      );
      addTearDown(container.dispose);
    });

    SourceRefreshController controller() =>
        container.read(sourceRefreshControllerProvider.notifier);

    Map<int, SourceActivity> activity() =>
        container.read(sourceRefreshControllerProvider);

    Future<RefreshOutcome> refresh() async {
      final source = await container
          .read(sourceRepositoryProvider)
          .find(sourceId);
      return controller().refresh(source!, untitledName: 'Chaîne {n}');
    }

    test('télécharge avec les en-têtes de la source et remplace les '
        'chaînes', () async {
      await (db.update(db.sources)..where((s) => s.id.equals(sourceId))).write(
        const SourcesCompanion(
          userAgent: Value('Lecteur-Test/2.0'),
          referer: Value('http://portail.example.test/'),
        ),
      );
      final outcome = refresh();
      await pumpEventQueue();
      expect(activity()[sourceId], isA<SourceRefreshing>());
      expect(loader.requests.single, (
        Uri.parse('http://playlist.example.test/maison.m3u'),
        'Lecteur-Test/2.0',
        'http://portail.example.test/',
      ));
      loader.last!.completer.complete(utf8.encode(_apres));

      final result = await outcome;
      expect(
        result,
        isA<RefreshSucceeded>()
            .having((r) => r.sourceName, 'sourceName', 'Maison')
            .having((r) => r.report.channelCount, 'channelCount', 3),
      );
      expect(activity(), isEmpty);
      expect(await names(const FavoriteChannels()), ['Canal Nord HD']);
    });

    test('hors ligne : les chaînes restent consultables, la source passe '
        'en erreur, « Réessayer » relance', () async {
      final outcome = refresh();
      await pumpEventQueue();
      loader.last!.completer.completeError(
        const PlaylistImportException(PlaylistImportFailure.unreachable),
      );

      expect(await outcome, isA<RefreshFailed>());
      final failed = activity()[sourceId];
      expect(
        failed,
        isA<SourceFailed>().having(
          (f) => f.error.failure,
          'failure',
          PlaylistImportFailure.unreachable,
        ),
      );
      expect(await names(), ['Canal Nord', 'Atlas Info', 'Horizon Sport']);
      expect(await names(const SearchChannels('atlas')), ['Atlas Info']);
      expect((await sourceRow()).majLe?.toUtc(), _importedAt);

      // Réessayer, réseau revenu.
      final retry = refresh();
      await pumpEventQueue();
      expect(activity()[sourceId], isA<SourceRefreshing>());
      loader.last!.completer.complete(utf8.encode(_apres));
      expect(await retry, isA<RefreshSucceeded>());
      expect(activity(), isEmpty);
    });

    test('fichier local : redemande le fichier ; sélecteur fermé, rien ne '
        'change', () async {
      await (db.update(db.sources)..where((s) => s.id.equals(sourceId))).write(
        SourcesCompanion(url: Value(localFileSourceUrl('maison.m3u'))),
      );

      expect(await refresh(), isA<RefreshSkipped>());
      expect(loader.requests, isEmpty);
      expect(activity(), isEmpty);

      picked = pickedFile('maison-v2.m3u', content: _apres);
      expect(await refresh(), isA<RefreshSucceeded>());
      expect(loader.requests, isEmpty);
      expect((await sourceRow()).url, 'file:///maison-v2.m3u');
      expect(await names(), [
        'Horizon Sport',
        'Canal Nord HD',
        'Découverte HD',
      ]);
    });

    test('source supprimée pendant le téléchargement : annulé, sans '
        'erreur', () async {
      final outcome = refresh();
      await pumpEventQueue();
      controller().forget(sourceId);
      expect(loader.last!.cancelled, isTrue);
      expect(await outcome, isA<RefreshSkipped>());
      expect(activity(), isEmpty);
    });

    test('un seul rafraîchissement à la fois par source', () async {
      final first = refresh();
      await pumpEventQueue();
      expect(await refresh(), isA<RefreshSkipped>());
      loader.last!.completer.complete(utf8.encode(_apres));
      expect(await first, isA<RefreshSucceeded>());
      expect(loader.requests, hasLength(1));
    });

    Future<GuideOutcome?> importGuideFile() async {
      final source = await container
          .read(sourceRepositoryProvider)
          .find(sourceId);
      return controller().importGuideFile(source!, pickedGuide);
    }

    test('guide local (US04) : lu avec sa progression, puis la fiche '
        'revient au repos', () async {
      final outcome = importGuideFile();
      await pumpEventQueue();
      expect(
        activity()[sourceId],
        isA<SourceRefreshing>().having((r) => r.guide, 'guide', isTrue),
      );
      expect(epg.files.single, (sourceId, pickedGuide.path));
      epg.onProgress!(0.4);
      expect(
        activity()[sourceId],
        isA<SourceRefreshing>()
            .having((r) => r.progress, 'progress', 0.4)
            .having((r) => r.guide, 'guide', isTrue),
      );
      epg.pending!.complete(120);
      expect((await outcome)?.programmeCount, 120);
      expect(activity(), isEmpty);
    });

    test('guide local illisible : badge « Guide illisible », effacé par le '
        'rafraîchissement suivant', () async {
      final outcome = importGuideFile();
      await pumpEventQueue();
      epg.pending!.completeError(
        const EpgImportException(EpgImportFailure.unreadable),
      );
      expect((await outcome)?.failed, isTrue);
      expect(activity()[sourceId], isA<SourceGuideFailed>());

      final refreshed = refresh();
      await pumpEventQueue();
      loader.last!.completer.complete(utf8.encode(_apres));
      expect(await refreshed, isA<RefreshSucceeded>());
      expect(activity(), isEmpty);
    });

    test('guide local après un rafraîchissement : attend son tour', () async {
      final refreshed = refresh();
      final guide = importGuideFile();
      await pumpEventQueue();
      expect(epg.files, isEmpty, reason: 'la playlist passe d\'abord');
      expect(
        activity()[sourceId],
        isA<SourceRefreshing>().having((r) => r.guide, 'guide', isFalse),
      );
      loader.last!.completer.complete(utf8.encode(_apres));
      expect(await refreshed, isA<RefreshSucceeded>());
      await pumpEventQueue();
      expect(epg.files.single, (sourceId, pickedGuide.path));
      epg.pending!.complete(3);
      expect((await guide)?.programmeCount, 3);
      expect(activity(), isEmpty);
    });

    test('source supprimée avant son tour : guide local abandonné', () async {
      final refreshed = refresh();
      final guide = importGuideFile();
      await pumpEventQueue();
      controller().forget(sourceId);
      expect(await refreshed, isA<RefreshSkipped>());
      expect(await guide, isNull);
      expect(epg.files, isEmpty);
      expect(activity(), isEmpty);
    });
  });
}
