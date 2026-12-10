import 'dart:convert';
import 'dart:io';

import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/core/network/network_client.dart';
import 'package:dastv/core/security/secure_vault.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/epg/data/drift_epg_importer.dart';
import 'package:dastv/features/sources/data/drift_playlist_importer.dart';
import 'package:dastv/features/sources/data/drift_xtream_importer.dart';
import 'package:dastv/features/sources/data/xtream_api.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:dastv/features/sources/domain/xtream_importer.dart';
import 'package:dastv/features/sources/domain/xtream_server.dart';
import 'package:dastv/features/vod/data/drift_playback_progress_repository.dart';
import 'package:dastv/features/vod/domain/playback_progress.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../sources/data/xtream_fake_server.dart';

/// US08, critère 3 : la progression survit au rafraîchissement de la
/// source. Films et épisodes sont recréés avec de nouveaux ids ; la
/// progression tient par la clé stable source + URL (ADR 0002, 0027).

const _before = '''
#EXTM3U
#EXTINF:-1 group-title="Films",Le Dernier Phare
http://vod.example.test/movie/u/p/501.mkv
#EXTINF:-1 group-title="Films",Nuit blanche
http://vod.example.test/movie/u/p/502.mkv
#EXTINF:-1 group-title="Séries",Kilomètre 0 S01E01 - Le départ
http://vod.example.test/series/u/p/901.mkv
#EXTINF:-1 group-title="Séries",Kilomètre 0 S01E02 - Le col
http://vod.example.test/series/u/p/902.mkv
''';

/// Après rafraîchissement : un film arrive en tête, l'ordre change.
const _after = '''
#EXTM3U
#EXTINF:-1 group-title="Films",Basse saison
http://vod.example.test/movie/u/p/503.mkv
#EXTINF:-1 group-title="Films",Nuit blanche
http://vod.example.test/movie/u/p/502.mkv
#EXTINF:-1 group-title="Films",Le Dernier Phare
http://vod.example.test/movie/u/p/501.mkv
#EXTINF:-1 group-title="Séries",Kilomètre 0 S01E02 - Le col
http://vod.example.test/series/u/p/902.mkv
#EXTINF:-1 group-title="Séries",Kilomètre 0 S01E01 - Le départ
http://vod.example.test/series/u/p/901.mkv
''';

/// Le Dernier Phare a disparu de la playlist.
const _without = '''
#EXTM3U
#EXTINF:-1 group-title="Films",Nuit blanche
http://vod.example.test/movie/u/p/502.mkv
''';

const _phare = 'http://vod.example.test/movie/u/p/501.mkv';
const _col = 'http://vod.example.test/series/u/p/902.mkv';
const _length = Duration(minutes: 104);

void main() {
  late AppDatabase db;
  late DateTime now;

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 12, 10, 20);
  });
  tearDown(() => db.close());

  group('Playlist M3U (US08)', () {
    late DriftPlaylistImporter importer;
    late DriftPlaybackProgressRepository progress;
    late int sourceId;

    Future<void> refresh(String playlist) async {
      now = now.add(const Duration(days: 1));
      await importer.refreshSource(
        sourceId: sourceId,
        bytes: utf8.encode(playlist),
        untitledName: 'Chaîne {n}',
      );
    }

    setUp(() async {
      importer = DriftPlaylistImporter(db, clock: () => now);
      progress = DriftPlaybackProgressRepository(db, clock: () => now);
      sourceId = (await importer.importNewSource(
        draft: const M3uSourceDraft(
          name: 'Maison',
          url: 'http://playlist.example.test/maison.m3u',
        ),
        bytes: utf8.encode(_before),
        untitledName: 'Chaîne {n}',
      )).sourceId;
      await progress.save(
        ChannelKey(sourceId, _phare),
        position: const Duration(minutes: 42, seconds: 10),
        duration: _length,
      );
      now = now.add(const Duration(minutes: 5));
      await progress.save(
        ChannelKey(sourceId, _col),
        position: const Duration(minutes: 18),
        duration: const Duration(minutes: 51),
      );
    });

    test('rafraîchie : même position, mêmes contenus, nouveaux ids', () async {
      final before = await progress.watchResume().first;
      final ids = [for (final entry in before) entry.item.id];

      await refresh(_after);

      final after = await progress.watchResume().first;
      expect(
        [for (final e in after) e.item.title],
        ['Le col', 'Le Dernier Phare'],
      );
      expect([for (final e in after) e.item.id], isNot(ids));
      expect(
        [for (final e in after) e.progress.position],
        [const Duration(minutes: 18), const Duration(minutes: 42, seconds: 10)],
      );
      final position = await progress.watch(ChannelKey(sourceId, _phare)).first;
      expect(position?.position, const Duration(minutes: 42, seconds: 10));
      expect(position?.isResumable, isTrue);
    });

    test('film retiré par le fournisseur : il quitte la rangée, et revient '
        'avec sa position s\'il réapparaît', () async {
      await refresh(_without);
      expect(
        await progress.watchResume(kind: ResumeKind.movies).first,
        isEmpty,
      );

      await refresh(_after);
      final movies = await progress.watchResume(kind: ResumeKind.movies).first;
      expect(movies.single.item.title, 'Le Dernier Phare');
      expect(
        movies.single.progress.position,
        const Duration(minutes: 42, seconds: 10),
      );
    });

    test('source supprimée : sa progression part avec elle', () async {
      await (db.delete(db.sources)..where((s) => s.id.equals(sourceId))).go();
      expect(await db.select(db.playbackProgress).get(), isEmpty);
    });
  });

  group('Compte Xtream (US08)', () {
    late FakeXtreamServer server;
    late NetworkClient client;
    late Directory temp;

    setUp(() async {
      FlutterSecureStorage.setMockInitialValues({});
      server = await FakeXtreamServer.start();
      client = NetworkClient(defaultHeaders: () => const SourceHeaders());
      temp = Directory.systemTemp.createTempSync('dastv-progress-test');
    });

    tearDown(() async {
      client.close();
      await server.close();
      temp.deleteSync(recursive: true);
    });

    DriftXtreamImporter importer() => DriftXtreamImporter(
      db,
      XtreamApi(client),
      SecureVault(),
      DriftEpgImporter(
        db,
        client,
        temporaryDirectory: () async => temp,
        clock: () => now,
      ),
      playlists: DriftPlaylistImporter(db, clock: () => now),
      clock: () => now,
    );

    test('rafraîchi : la position du film est intacte', () async {
      final report = await importer().importNewSource(
        draft: XtreamSourceDraft(
          name: 'Fournisseur',
          server: normalizeXtreamServer(server.base.toString())!,
          credentials: const SourceCredentials(
            username: fakeUsername,
            password: fakePassword,
          ),
        ),
        untitledName: 'Chaîne {n}',
      );
      final progress = DriftPlaybackProgressRepository(db, clock: () => now);
      // URL Xtream stockée sans identifiants (ADR 0002).
      final key = ChannelKey(report.sourceId, '/movie/501.mkv');
      await progress.save(
        key,
        position: const Duration(minutes: 30),
        duration: _length,
      );

      now = now.add(const Duration(days: 1));
      await importer().refreshSource(
        sourceId: report.sourceId,
        untitledName: 'Chaîne {n}',
      );

      final entry =
          (await progress.watchResume(kind: ResumeKind.movies).first).single;
      expect(entry.item.key, key);
      expect(entry.progress.position, const Duration(minutes: 30));
    });
  });
}
