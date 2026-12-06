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
