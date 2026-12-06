import 'dart:async';
import 'dart:io';

import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/core/network/network_client.dart';
import 'package:dastv/core/security/secure_vault.dart';
import 'package:dastv/core/utils/app_log.dart';
import 'package:dastv/features/sources/data/drift_playlist_importer.dart';
import 'package:dastv/features/sources/data/drift_source_repository.dart';
import 'package:dastv/features/sources/data/file_playlist_picker.dart';
import 'package:dastv/features/sources/data/network_playlist_loader.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:dastv/features/sources/domain/source_naming.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../core/network/local_server.dart';
import 'm3u_fixtures.dart';

const _fast = NetworkTimeouts(
  connect: Duration(seconds: 2),
  send: Duration(seconds: 2),
  receive: Duration(milliseconds: 300),
);

/// Échec attendu, sans identifiant ni chemin de l'URL du serveur local.
Matcher _fails(PlaylistImportFailure failure, {int? statusCode}) => throwsA(
  isA<PlaylistImportException>()
      .having((e) => e.failure, 'failure', failure)
      .having((e) => e.statusCode, 'statusCode', statusCode)
      .having(
        (e) => e.toString(),
        'toString',
        allOf(isNot(contains('lecteur42')), isNot(contains('Mdp-Secret_9'))),
      ),
);

void main() {
  late List<String> logs;

  setUp(() {
    logs = [];
    AppLog.debugSink = (level, line) => logs.add(line);
  });
  tearDown(() {
    AppLog.debugSink = null;
    // Aucun identifiant de l'URL du serveur local dans le journal.
    expect(logs.join('\n'), isNot(contains('Mdp-Secret_9')));
  });

  NetworkPlaylistLoader loader() {
    final client = NetworkClient(
      defaultHeaders: () => const SourceHeaders(userAgent: 'dastv/test'),
      timeouts: _fast,
    );
    addTearDown(client.close);
    return NetworkPlaylistLoader(client);
  }

  Future<LocalServer> serve(Future<void> Function(HttpRequest) handler) async {
    final server = await LocalServer.start(handler);
    addTearDown(server.close);
    return server;
  }

  group('Téléchargement d\'une playlist (US01)', () {
    test('octets, avancement et en-têtes de la source', () async {
      final playlist = fixtureBytes('valide.m3u');
      final server = await serve((request) async {
        request.response
          ..contentLength = playlist.length
          ..add(playlist);
        await request.response.close();
      });
      final progress = <(int, int?)>[];

      final bytes = await loader()
          .download(
            server.url(),
            userAgent: 'Lecteur-Test/2.0',
            referer: 'http://portail.example.test/',
            onProgress: (received, total) => progress.add((received, total)),
          )
          .bytes;

      expect(bytes, playlist);
      expect(progress.last, (playlist.length, playlist.length));
      final headers = server.requests.single;
      expect(headers.value('user-agent'), 'Lecteur-Test/2.0');
      expect(headers.value('referer'), 'http://portail.example.test/');
    });

    test('taille inconnue : total null', () async {
      final server = await serve((request) async {
        request.response.headers.chunkedTransferEncoding = true;
        request.response.write(fixture('valide.m3u'));
        await request.response.close();
      });
      final totals = <int?>[];
      await loader()
          .download(server.url(), onProgress: (_, total) => totals.add(total))
          .bytes;
      expect(totals, everyElement(isNull));
    });

    test('URL injoignable : délai dépassé', () async {
      final server = await serve((request) async {
        await Future<void>.delayed(const Duration(seconds: 2));
        await request.response.close();
      });
      await expectLater(
        loader().download(server.url()).bytes,
        _fails(PlaylistImportFailure.unreachable),
      );
    });

    test('URL injoignable : connexion refusée', () async {
      final server = await LocalServer.start((request) async {});
      final url = server.url();
      await server.close();
      await expectLater(
        loader().download(url).bytes,
        _fails(PlaylistImportFailure.unreachable),
      );
    });

    for (final (status, failure) in [
      (401, PlaylistImportFailure.accessDenied),
      (403, PlaylistImportFailure.accessDenied),
      (404, PlaylistImportFailure.notFound),
      (500, PlaylistImportFailure.serverError),
    ]) {
      test('réponse HTTP $status', () async {
        final server = await serve((request) async {
          request.response.statusCode = status;
          await request.response.close();
        });
        await expectLater(
          loader().download(server.url()).bytes,
          _fails(failure, statusCode: status),
        );
      });
    }

    test('annulation', () async {
      final server = await serve((request) async {
        await Future<void>.delayed(const Duration(seconds: 2));
        await request.response.close();
      });
      final client = NetworkClient(defaultHeaders: () => const SourceHeaders());
      addTearDown(client.close);
      final download = NetworkPlaylistLoader(client).download(server.url());
      Timer(const Duration(milliseconds: 100), download.cancel);
      await expectLater(
        download.bytes,
        _fails(PlaylistImportFailure.cancelled),
      );
    });

    test('page HTML téléchargée : refusée comme contenu non M3U', () async {
      final server = await serve((request) async {
        request.response
          ..headers.contentType = ContentType.html
          ..write(fixture('page.html'));
        await request.response.close();
      });
      final bytes = await loader().download(server.url()).bytes;
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await expectLater(
        DriftPlaylistImporter(db).importNewSource(
          draft: M3uSourceDraft(name: 'Maison', url: '${server.url()}'),
          bytes: bytes,
          untitledName: 'Chaîne {n}',
        ),
        _fails(PlaylistImportFailure.notM3u),
      );
    });
  });

  group('Fichier local (US01)', () {
    late AppDatabase db;
    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    for (final name in ['valide.m3u', 'bom_crlf.m3u']) {
      test('fichier $name lu puis importé', () async {
        final file = File('test/fixtures/m3u/$name');
        final bytes = await readPlaylistFile(file.readAsBytes);
        final report = await DriftPlaylistImporter(db).importNewSource(
          draft: M3uSourceDraft(
            name: proposedNameForFile(name),
            url: localFileSourceUrl(name),
          ),
          bytes: bytes,
          untitledName: 'Chaîne {n}',
        );
        expect(report.channelCount, greaterThan(0));
        final source = await db.select(db.sources).getSingle();
        expect(source.url, 'file:///$name');
        expect(isLocalFileSourceUrl(source.url), isTrue);
      });
    }

    test('extension .m3u8 acceptée, nom proposé sans extension', () {
      expect(playlistFileExtensions, containsAll(['m3u', 'm3u8']));
      expect(proposedNameForFile('maison.m3u8'), 'maison');
      expect(proposedNameForFile('Bureau.M3U'), 'Bureau');
      expect(proposedNameForFile('.m3u'), '.m3u');
    });

    test('fichier illisible : erreur claire', () async {
      await expectLater(
        readPlaylistFile(() => File('/nexiste/pas.m3u').readAsBytes()),
        _fails(PlaylistImportFailure.unreadableFile),
      );
    });
  });

  group('Nom de la source (RG1)', () {
    test('nom proposé : l\'hôte, sans identifiants ni port', () {
      expect(
        proposedNameForUrl(
          'http://lecteur42:Mdp-Secret_9@playlist.example.test:8080/get.php',
        ),
        'playlist.example.test',
      );
      expect(proposedNameForUrl('pas une url'), isNull);
    });

    test('URL de playlist valide : http ou https avec un hôte', () {
      expect(isValidPlaylistUrl('http://playlist.example.test/a.m3u'), isTrue);
      expect(isValidPlaylistUrl(' https://playlist.example.test '), isTrue);
      expect(isValidPlaylistUrl('ftp://playlist.example.test/a.m3u'), isFalse);
      expect(isValidPlaylistUrl('playlist.example.test'), isFalse);
      expect(isValidPlaylistUrl(''), isFalse);
    });

    test('nom du fichier local, accents et espaces compris (guide local, '
        'US04)', () {
      expect(
        localFileName(localFileSourceUrl('Guide télé été.xml.gz')),
        'Guide télé été.xml.gz',
      );
      expect(localFileName('http://guide.example.test/a.xml'), isNull);
      expect(localFileName(null), isNull);
    });

    test('suffixe « (2) », « (3) » si le nom est pris, sans casse', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = DriftSourceRepository(db, SecureVault());
      expect(await repository.availableName('Maison'), 'Maison');

      for (final name in ['maison', 'Maison (2)']) {
        await db
            .into(db.sources)
            .insert(
              SourcesCompanion.insert(
                nom: name,
                type: SourceKind.m3u,
                url: 'http://playlist.example.test/$name.m3u',
              ),
            );
      }
      expect(await repository.isNameTaken('MAISON'), isTrue);
      expect(await repository.availableName('Maison'), 'Maison (3)');
      expect(await repository.watchHasSources().first, isTrue);
    });
  });
}
