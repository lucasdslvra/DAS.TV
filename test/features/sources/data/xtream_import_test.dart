import 'dart:io';

import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/core/network/network_client.dart';
import 'package:dastv/core/security/secure_vault.dart';
import 'package:dastv/features/epg/data/drift_epg_importer.dart';
import 'package:dastv/features/sources/data/drift_playlist_importer.dart';
import 'package:dastv/features/sources/data/drift_xtream_importer.dart';
import 'package:dastv/features/sources/data/xtream_api.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:dastv/features/sources/domain/source_naming.dart';
import 'package:dastv/features/sources/domain/xtream_importer.dart';
import 'package:dastv/features/sources/domain/xtream_server.dart';
import 'package:dastv/features/vod/data/drift_vod_details_repository.dart';
import 'package:dastv/features/vod/data/drift_vod_repository.dart';
import 'package:dastv/features/vod/data/xtream_m3u_movie_enricher.dart';
import 'package:dastv/features/vod/data/xtream_vod_info_fetcher.dart';
import 'package:dastv/features/vod/domain/vod_repository.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'xtream_fake_server.dart';

/// Coffre qui refuse d'écrire (trousseau verrouillé).
final class _LockedStorage extends FlutterSecureStorage {
  const _LockedStorage();

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => throw PlatformException(code: 'locked');
}

/// Connexion Xtream de bout en bout (US05) : serveur local, base en
/// mémoire, coffre simulé, guide `xmltv.php`.
void main() {
  late AppDatabase db;
  late FakeXtreamServer server;
  late NetworkClient client;
  late SecureVault vault;
  late Directory temp;
  final importedAt = DateTime(2026, 11, 27, 12);

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    server = await FakeXtreamServer.start();
    client = NetworkClient(defaultHeaders: () => const SourceHeaders());
    vault = SecureVault();
    temp = Directory.systemTemp.createTempSync('dastv-xtream-test');
  });

  tearDown(() async {
    client.close();
    await server.close();
    await db.close();
    temp.deleteSync(recursive: true);
  });

  DriftXtreamImporter importer({SecureVault? withVault}) => DriftXtreamImporter(
    db,
    XtreamApi(client),
    withVault ?? vault,
    DriftEpgImporter(
      db,
      client,
      temporaryDirectory: () async => temp,
      clock: () => importedAt,
    ),
    playlists: DriftPlaylistImporter(db, clock: () => importedAt),
    clock: () => importedAt,
  );

  XtreamSourceDraft draft({
    String name = 'Fournisseur',
    String password = fakePassword,
    String? epgUrl,
  }) => XtreamSourceDraft(
    name: name,
    server: normalizeXtreamServer(server.base.toString())!,
    credentials: SourceCredentials(username: fakeUsername, password: password),
    epgUrl: epgUrl,
  );

  Future<ImportReport> add({
    XtreamSourceDraft? source,
    List<XtreamImportProgress>? progress,
    SecureVault? withVault,
  }) => importer(withVault: withVault).importNewSource(
    draft: source ?? draft(),
    untitledName: 'Chaîne {n}',
    onProgress: progress?.add,
  );

  Matcher failure(PlaylistImportFailure failure) =>
      isA<PlaylistImportException>().having(
        (e) => e.failure,
        'failure',
        failure,
      );

  test(
    'nouvelle source : compte, chaînes sans identifiants, coffre, guide',
    () async {
      final progress = <XtreamImportProgress>[];
      final report = await add(progress: progress);

      expect(report.channelCount, 4);
      expect(report.duplicateCount, 1);
      expect(report.ignoredCount, 2);
      expect(report.guide?.programmeCount, 6);

      final source = await db.select(db.sources).getSingle();
      expect(source.type, SourceKind.xtream);
      expect(source.url, server.base.toString());
      expect(source.epgUrl, isNull);
      expect(source.statutCompte, 'active');
      expect(source.expireLe?.toUtc(), DateTime.utc(2026, 12, 1));
      expect(source.connexionsMax, 2);
      expect(source.majLe?.toUtc(), importedAt.toUtc());

      final channels = await (db.select(
        db.channels,
      )..orderBy([(c) => OrderingTerm(expression: c.position)])).get();
      expect(channels.map((c) => c.streamUrl), [
        '/live/1001.ts',
        '/live/1002.ts',
        '/live/1003.ts',
        '/live/1004.ts',
      ]);
      expect(channels.map((c) => c.nom), [
        'Canal Nord',
        'Atlas Info',
        'Découverte HD',
        'Chaîne 4',
      ]);
      expect(channels.map((c) => c.groupe), [
        'Information',
        'Information',
        'Découverte',
        null,
      ]);
      expect(channels.first.tvgId, 'canalnord.fr');
      expect(channels.first.logo, 'http://logos.example.test/canalnord.png');
      expect(channels.first.catchupJours, 7);
      expect(channels[1].logo, isNull);

      expect(
        await vault.read(source.id),
        const SourceCredentials(username: fakeUsername, password: fakePassword),
      );
      expect(server.calls, [
        'player_api.php',
        'player_api.php get_live_categories',
        'player_api.php get_live_streams',
        'player_api.php get_vod_categories',
        'player_api.php get_vod_streams',
        'player_api.php get_series_categories',
        'player_api.php get_series',
        'xmltv.php',
      ]);
      expect(
        progress.map((p) => p.step).toSet(),
        XtreamImportStep.values.toSet(),
      );
      expect(progress.last.progress, lessThanOrEqualTo(1));
    },
  );

  test('`ts` non autorisé : flux en HLS', () async {
    server.account = server.account.replaceFirst(
      '"allowed_output_formats":["m3u8","ts","rtmp"]',
      '"allowed_output_formats":["m3u8"]',
    );
    await add();
    final channel = await (db.select(db.channels)..limit(1)).getSingle();
    expect(channel.streamUrl, '/live/1001.m3u8');
  });

  test(
    'identifiants refusés : aucune source créée, rien dans le coffre',
    () async {
      await expectLater(
        add(source: draft(password: 'faux')),
        throwsA(failure(PlaylistImportFailure.rejected)),
      );
      expect(await db.select(db.sources).get(), isEmpty);
      expect(await vault.read(1), isNull);
    },
  );

  test('nom déjà pris', () async {
    await add();
    await expectLater(add(), throwsA(failure(PlaylistImportFailure.nameTaken)));
  });

  test('coffre inaccessible : la source est retirée', () async {
    await expectLater(
      add(withVault: SecureVault(const _LockedStorage())),
      throwsA(failure(PlaylistImportFailure.vault)),
    );
    expect(await db.select(db.sources).get(), isEmpty);
    expect(await db.select(db.channels).get(), isEmpty);
  });

  test('guide en échec : la source est ajoutée quand même', () async {
    server.xmltvStatus = 500;
    final report = await add();
    expect(report.channelCount, 4);
    expect(report.guide?.failed, isTrue);
    expect(await db.select(db.sources).get(), hasLength(1));
  });

  test('URL du guide saisie : utilisée à la place de xmltv.php', () async {
    final custom = server.base.replace(path: '/guide-perso.xml').toString();
    final report = await add(source: draft(epgUrl: custom));
    expect(report.guide?.programmeCount, 6);
    expect(server.calls.last, 'guide-perso.xml');
    expect((await db.select(db.sources).getSingle()).epgUrl, custom);
  });

  test('guide local (US04) : ni xmltv.php ni le fichier ne sont lus, à '
      'l\'ajout comme au rafraîchissement', () async {
    final report = await add(
      source: draft(epgUrl: localFileSourceUrl('guide-maison.xml')),
    );
    expect(report.guide, isNull);
    final refreshed = await importer().refreshSource(
      sourceId: report.sourceId,
      untitledName: 'Chaîne {n}',
    );
    expect(refreshed.guide, isNull);
    expect(server.calls, isNot(contains('xmltv.php')));
    expect(
      (await db.select(db.sources).getSingle()).epgUrl,
      'file:///guide-maison.xml',
    );
  });

  group('Films (US06)', () {
    test('catalogue des films importé, URL sans identifiants', () async {
      final report = await add();
      expect(report.movieCount, 2);
      final movies = await (db.select(
        db.vodItems,
      )..orderBy([(v) => OrderingTerm(expression: v.position)])).get();
      expect(movies.map((m) => m.streamUrl), [
        '/movie/501.mkv',
        '/movie/502.mp4',
      ]);
      expect(movies.map((m) => m.categorie), ['Drame', 'Comédie']);
      expect(movies.first.affiche, 'http://images.example.test/phare.jpg');
      expect(movies.first.annee, 2024);
      expect(movies.first.note, 7.4);
      expect(movies.first.ajouteLe?.toUtc(), DateTime.utc(2024, 12, 2));
      expect(movies.last.annee, 2022);
      expect(movies.last.qualite, 'uhd');
      for (final movie in movies) {
        expect(movie.streamUrl, isNot(contains(fakeUsername)));
        expect(movie.streamUrl, isNot(contains(fakePassword)));
      }
    });

    test(
      'détails get_vod_info : identifiants du coffre, rien en base',
      () async {
        final report = await add();
        final row = await (db.select(
          db.vodItems,
        )..where((v) => v.streamUrl.equals('/movie/501.mkv'))).getSingle();
        final source = await db.select(db.sources).getSingle();
        final movie = movieFromRows(row, source);
        expect(movie.fromXtream, isTrue);
        server.calls.clear();
        final details = await DriftVodDetailsRepository(
          db,
          fetchInfo: XtreamVodInfoFetcher(db, XtreamApi(client), vault).call,
          clock: () => importedAt,
        ).details(movie);
        expect(server.calls, ['player_api.php get_vod_info']);
        expect(details?.synopsis, startsWith('Sur une île'));
        expect(details?.director, 'Maëlle Kerjean');
        expect(details?.duration, const Duration(minutes: 104));
        expect(details?.quality, VideoQuality.uhd);
        expect(report.sourceId, source.id);
        final stored = await db.select(db.vodDetails).getSingle();
        expect(stored.streamUrl, '/movie/501.mkv');
      },
    );

    test('films illisibles : les chaînes sont importées, les films déjà en '
        'base restent', () async {
      final report = await add();
      expect(await db.select(db.vodItems).get(), hasLength(2));
      server.vodStatus = 500;
      final refreshed = await importer().refreshSource(
        sourceId: report.sourceId,
        untitledName: 'Chaîne {n}',
      );
      expect(refreshed.channelCount, 4);
      expect(await db.select(db.vodItems).get(), hasLength(2));
    });
  });

  group('Playlist M3U générée par un serveur Xtream (US06)', () {
    String movieUrl(int id) =>
        '${server.base}/movie/$fakeUsername/$fakePassword/$id.mkv';
    Uint8List playlist(List<int> ids) => Uint8List.fromList(
      [
        '#EXTM3U',
        '#EXTINF:-1 group-title="Infos",Canal Nord',
        'http://live.example.test/canal-nord.ts',
        for (final id in ids) ...[
          '#EXTINF:-1 group-title="Films",Film $id',
          movieUrl(id),
        ],
      ].join('\n').codeUnits,
    );

    test('date d\'ajout : aucune pour le catalogue du premier import, date '
        'du rafraîchissement pour un film apparu ensuite, gardée', () async {
      var now = DateTime.utc(2026, 11, 1);
      final playlists = DriftPlaylistImporter(db, clock: () => now);
      final report = await playlists.importNewSource(
        draft: const M3uSourceDraft(name: 'Maison', url: 'file:///maison.m3u'),
        bytes: playlist([501, 502]),
        untitledName: 'Chaîne {n}',
      );
      Future<Map<String, DateTime?>> added() async => {
        for (final row in await db.select(db.vodItems).get())
          row.titre: row.ajouteLe?.toUtc(),
      };
      expect(await added(), {'Film 501': null, 'Film 502': null});

      now = DateTime.utc(2026, 12, 1);
      await playlists.refreshSource(
        sourceId: report.sourceId,
        bytes: playlist([501, 502, 503, 504]),
        untitledName: 'Chaîne {n}',
      );
      now = DateTime.utc(2026, 12, 5);
      await playlists.refreshSource(
        sourceId: report.sourceId,
        bytes: playlist([501, 502, 503, 504]),
        untitledName: 'Chaîne {n}',
      );
      expect(await added(), {
        'Film 501': null,
        'Film 502': null,
        'Film 503': DateTime.utc(2026, 12, 1),
        'Film 504': DateTime.utc(2026, 12, 1),
      });
    });

    test('Ajoutés récemment : le dernier mois seulement, le plus grand numéro '
        'Xtream d\'abord ; Tous : même ordre, sans limite', () async {
      var now = DateTime.utc(2026, 10, 1);
      final playlists = DriftPlaylistImporter(db, clock: () => now);
      final report = await playlists.importNewSource(
        draft: const M3uSourceDraft(name: 'Maison', url: 'file:///maison.m3u'),
        bytes: playlist([501]),
        untitledName: 'Chaîne {n}',
      );
      now = DateTime.utc(2026, 10, 20);
      await playlists.refreshSource(
        sourceId: report.sourceId,
        bytes: playlist([501, 502]),
        untitledName: 'Chaîne {n}',
      );
      now = DateTime.utc(2026, 12, 1);
      await playlists.refreshSource(
        sourceId: report.sourceId,
        bytes: playlist([501, 502, 503, 610]),
        untitledName: 'Chaîne {n}',
      );
      // 08/12 : Film 502 (20/10) est sorti de la fenêtre d'un mois.
      final repository = DriftVodRepository(
        db,
        clock: () => DateTime.utc(2026, 12, 8),
      );
      final catalog = await repository.watchCatalog().first;
      expect(catalog.count, 4);
      expect(catalog.recentCount, 2);
      const recent = MovieQuery(section: MovieSection.recent);
      final movies = await repository.moviesPage(recent, offset: 0, limit: 10);
      expect(movies.map((m) => m.title), ['Film 610', 'Film 503']);
      expect(await repository.watchCount(recent).first, 2);
      // « Tous » : même ordre, tout le catalogue, films sans date à la fin.
      final all = await repository.moviesPage(
        const MovieQuery(),
        offset: 0,
        limit: 10,
      );
      expect(all.map((m) => m.title), [
        'Film 610',
        'Film 503',
        'Film 502',
        'Film 501',
      ]);
    });

    test('catalogue get_vod_streams du même serveur : date d\'ajout, note, '
        'année, genres, affiche manquante', () async {
      final playlists = DriftPlaylistImporter(
        db,
        clock: () => importedAt,
        enrichMovies: XtreamM3uMovieEnricher(db, XtreamApi(client)).call,
      );
      await playlists.importNewSource(
        draft: const M3uSourceDraft(name: 'Maison', url: 'file:///maison.m3u'),
        bytes: playlist([501, 502, 777]),
        untitledName: 'Chaîne {n}',
      );
      expect(server.calls, ['player_api.php get_vod_streams']);
      final rows = {
        for (final row in await db.select(db.vodItems).get()) row.titre: row,
      };
      final phare = rows['Film 501']!;
      expect(phare.ajouteLe?.toUtc(), DateTime.utc(2024, 12, 2));
      expect(phare.note, 7.4);
      expect(phare.annee, 2024);
      expect(MovieGenre.decode(phare.genres), {MovieGenre.drama});
      expect(phare.affiche, 'http://images.example.test/phare.jpg');
      expect(rows['Film 502']!.annee, 2022);
      // Absent du catalogue : ce que la playlist donne.
      expect(rows['Film 777']!.ajouteLe, isNull);
      expect(rows['Film 777']!.note, isNull);
    });

    test('catalogue get_vod_streams en échec : import réussi, films de la '
        'playlist', () async {
      server.vodStatus = 500;
      final report =
          await DriftPlaylistImporter(
            db,
            enrichMovies: XtreamM3uMovieEnricher(db, XtreamApi(client)).call,
          ).importNewSource(
            draft: const M3uSourceDraft(
              name: 'Maison',
              url: 'file:///maison.m3u',
            ),
            bytes: playlist([501]),
            untitledName: 'Chaîne {n}',
          );
      expect(report.movieCount, 1);
      expect((await db.select(db.vodItems).getSingle()).note, isNull);
    });

    test('détails get_vod_info : serveur et identifiants lus dans l\'URL du '
        'film, coffre ignoré', () async {
      final report = await DriftPlaylistImporter(db).importNewSource(
        draft: const M3uSourceDraft(name: 'Maison', url: 'file:///maison.m3u'),
        bytes: playlist([501]),
        untitledName: 'Chaîne {n}',
      );
      final row = await db.select(db.vodItems).getSingle();
      final source = await db.select(db.sources).getSingle();
      final movie = movieFromRows(row, source);
      expect(movie.fromXtream, isTrue);
      expect(await vault.read(report.sourceId), isNull);
      final details = await DriftVodDetailsRepository(
        db,
        fetchInfo: XtreamVodInfoFetcher(db, XtreamApi(client), vault).call,
        clock: () => importedAt,
      ).details(movie);
      expect(server.calls, ['player_api.php get_vod_info']);
      expect(details?.synopsis, startsWith('Sur une île'));
      expect(details?.duration, const Duration(minutes: 104));
      final updated = await db.select(db.vodItems).getSingle();
      expect(updated.dureeS, 104 * 60);
    });
  });

  group('Rafraîchissement', () {
    test(
      'compte relu, chaînes remplacées, favoris gardés, guide réimporté',
      () async {
        final report = await add();
        await db
            .into(db.favorites)
            .insert(
              FavoritesCompanion.insert(
                sourceId: report.sourceId,
                streamUrl: '/live/1002.ts',
                ajouteLe: importedAt,
              ),
            );
        server.account = server.account
            .replaceFirst('"max_connections":"2"', '"max_connections":"4"')
            .replaceFirst('"status":"Active"', '"status":"Expired"');
        server.calls.clear();

        final refreshed = await importer().refreshSource(
          sourceId: report.sourceId,
          untitledName: 'Chaîne {n}',
        );
        expect(refreshed.channelCount, 4);
        expect(refreshed.guide?.programmeCount, 6);
        final source = await db.select(db.sources).getSingle();
        expect(source.connexionsMax, 4);
        expect(source.statutCompte, 'expired');
        expect(await db.select(db.favorites).get(), hasLength(1));
        expect(await db.select(db.channels).get(), hasLength(4));
        expect(server.calls.first, 'player_api.php');
      },
    );

    test('identifiants absents du coffre : credentialsMissing', () async {
      final report = await add();
      await vault.delete(report.sourceId);
      await expectLater(
        importer().refreshSource(
          sourceId: report.sourceId,
          untitledName: 'Chaîne {n}',
        ),
        throwsA(failure(PlaylistImportFailure.credentialsMissing)),
      );
      // Les chaînes restent.
      expect(await db.select(db.channels).get(), hasLength(4));
    });

    test('source supprimée entre temps : sourceMissing', () async {
      await expectLater(
        importer().refreshSource(sourceId: 42, untitledName: 'Chaîne {n}'),
        throwsA(failure(PlaylistImportFailure.sourceMissing)),
      );
    });
  });

  test('annulation : l\'import s\'arrête, aucune source', () async {
    final cancellation = ImportCancellation()..cancel();
    await expectLater(
      importer().importNewSource(
        draft: draft(),
        untitledName: 'Chaîne {n}',
        cancellation: cancellation,
      ),
      throwsA(failure(PlaylistImportFailure.cancelled)),
    );
    expect(await db.select(db.sources).get(), isEmpty);
  });

  test('gros catalogue : lu et inséré hors de l\'isolate principal', () async {
    final entries = [
      for (var i = 0; i < 3000; i++)
        '{"name":"Canal Nord $i","stream_id":${10000 + i},"category_id":"1"}',
    ];
    server.streams = '[${entries.join(',')}]';
    final report = await add();
    expect(report.channelCount, 3000);
    expect(await db.select(db.channels).get(), hasLength(3000));
  });
}
