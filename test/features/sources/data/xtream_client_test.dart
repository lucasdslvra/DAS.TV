import 'package:dastv/core/network/network_client.dart';
import 'package:dastv/core/security/source_credentials.dart';
import 'package:dastv/core/utils/app_log.dart';
import 'package:dastv/features/sources/data/xtream_api.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:dastv/features/sources/domain/xtream_account.dart';
import 'package:dastv/features/sources/domain/xtream_server.dart';
import 'package:flutter_test/flutter_test.dart';

import 'xtream_fake_server.dart';

const _credentials = SourceCredentials(
  username: fakeUsername,
  password: fakePassword,
);

Matcher _failure(PlaylistImportFailure failure, {Object? message = isNull}) =>
    isA<PlaylistImportException>()
        .having((e) => e.failure, 'failure', failure)
        .having((e) => e.serverMessage, 'serverMessage', message);

/// Client `player_api.php` (US05) : compte, erreurs du serveur, URL.
void main() {
  late FakeXtreamServer server;
  late NetworkClient client;
  late XtreamApi api;
  final logs = <String>[];

  setUp(() async {
    logs.clear();
    AppLog.debugSink = (level, line) => logs.add(line);
    server = await FakeXtreamServer.start();
    client = NetworkClient(defaultHeaders: () => const SourceHeaders());
    api = XtreamApi(client);
  });

  tearDown(() async {
    AppLog.debugSink = null;
    client.close();
    await server.close();
  });

  group(
    'Identifiants invalides : erreur renvoyée par le serveur (critère 1)',
    () {
      test('auth 0 avec un message : le message du serveur, masqué', () async {
        const wrong = SourceCredentials(
          username: 'inconnu7',
          password: 'Faux-Mdp_3',
        );
        server.rejected =
            '{"user_info":{"auth":0,"message":"Compte inconnu7 refusé '
            '(mot de passe Faux-Mdp_3) : voir http://fournisseur.example.test'
            '/aide?username=inconnu7"}}';
        await expectLater(
          api.account(server.base, wrong),
          throwsA(
            _failure(
              PlaylistImportFailure.rejected,
              message:
                  'Compte *** refusé (mot de passe ***) : voir '
                  'http://fournisseur.example.test/…',
            ),
          ),
        );
      });

      test('auth 0 sans message : refus sans message (texte par défaut à '
          'l\'écran)', () async {
        await expectLater(
          api.account(
            server.base,
            const SourceCredentials(username: 'autre', password: 'faux'),
          ),
          throwsA(_failure(PlaylistImportFailure.rejected)),
        );
      });

      test('liste vide : refus', () async {
        server.rejected = '[]';
        await expectLater(
          api.account(
            server.base,
            const SourceCredentials(username: 'autre', password: 'faux'),
          ),
          throwsA(_failure(PlaylistImportFailure.rejected)),
        );
      });

      test('HTTP 401 ou 403 : refus', () async {
        for (final status in [401, 403]) {
          server.accountStatus = status;
          await expectLater(
            api.account(server.base, _credentials),
            throwsA(_failure(PlaylistImportFailure.rejected)),
          );
        }
      });

      test('message très long : tronqué', () {
        final long = 'x' * 1000;
        expect(
          () => parseXtreamAccount(
            '{"user_info":{"auth":"0","message":"$long"}}',
            _credentials,
          ),
          throwsA(
            isA<PlaylistImportException>().having(
              (e) => e.serverMessage!.length,
              'longueur',
              301,
            ),
          ),
        );
      });
    },
  );

  group('Autres échecs', () {
    test('réponse qui n\'est pas du JSON : notXtream', () async {
      server.account = '<html><body>Bienvenue</body></html>';
      await expectLater(
        api.account(server.base, _credentials),
        throwsA(_failure(PlaylistImportFailure.notXtream)),
      );
    });

    test('serveur en erreur : code HTTP', () async {
      server.accountStatus = 500;
      await expectLater(
        api.account(server.base, _credentials),
        throwsA(
          isA<PlaylistImportException>()
              .having(
                (e) => e.failure,
                'failure',
                PlaylistImportFailure.serverError,
              )
              .having((e) => e.statusCode, 'statusCode', 500),
        ),
      );
    });

    test('serveur injoignable', () async {
      final base = server.base;
      await server.close();
      await expectLater(
        api.account(base, _credentials),
        throwsA(_failure(PlaylistImportFailure.unreachable)),
      );
    });

    test('aucun identifiant ni URL complète dans le journal', () async {
      server.accountStatus = 500;
      await expectLater(
        api.account(server.base, _credentials),
        throwsA(anything),
      );
      expect(logs, isNotEmpty);
      for (final line in logs) {
        expect(line, isNot(contains(fakePassword)));
        expect(line, isNot(contains(fakeUsername)));
        expect(line, isNot(contains('player_api')));
      }
    });
  });

  group('Compte valide', () {
    test('statut, expiration, connexions max, formats', () async {
      final account = await api.account(server.base, _credentials);
      expect(account.status, XtreamAccountStatus.active);
      expect(account.expiresAt, DateTime.utc(2026, 12, 1));
      expect(account.maxConnections, 2);
      expect(account.outputFormats, ['m3u8', 'ts', 'rtmp']);
      expect(account.liveExtension, 'ts');
      // toString ne montre rien du compte.
      expect('$account', 'XtreamAccount(active)');
    });

    test('sans expiration, nombres écrits en texte ou en nombre', () {
      final account = parseXtreamAccount(
        '{"user_info":{"auth":1,"status":"Expired","exp_date":null,'
        '"max_connections":3,"allowed_output_formats":["m3u8"]}}',
        _credentials,
      );
      expect(account.status, XtreamAccountStatus.expired);
      expect(account.expiresAt, isNull);
      expect(account.maxConnections, 3);
      // `ts` non autorisé : HLS.
      expect(account.liveExtension, 'm3u8');
    });

    test('catégories et chaînes : réponses brutes', () async {
      expect(await api.liveCategories(server.base, _credentials), isNotEmpty);
      expect(await api.liveStreams(server.base, _credentials), isNotEmpty);
      expect(server.calls, [
        'player_api.php get_live_categories',
        'player_api.php get_live_streams',
      ]);
    });
  });

  group('URL (ADR 0002)', () {
    final serverUri = Uri.parse('http://fournisseur.example.test:8080');

    test('lecture : identifiants insérés après /live/', () {
      expect(
        xtreamStreamUrl(serverUri, _credentials, '/live/1001.ts').toString(),
        'http://fournisseur.example.test:8080/live/$fakeUsername/'
        '$fakePassword/1001.ts',
      );
      expect(xtreamStreamUrl(serverUri, _credentials, '/1001.ts'), isNull);
    });

    test('identifiants encodés dans le chemin', () {
      final url = xtreamStreamUrl(
        serverUri,
        const SourceCredentials(username: 'a/b', password: 'p?#'),
        '/live/1.m3u8',
      )!;
      expect(url.pathSegments, ['live', 'a/b', 'p?#', '1.m3u8']);
    });

    test('xmltv.php et chemin de base du serveur gardé', () {
      final url = xtreamXmltvUrl(
        Uri.parse('http://fournisseur.example.test/iptv'),
        _credentials,
      );
      expect(url.path, '/iptv/xmltv.php');
      expect(url.queryParameters, {
        'username': fakeUsername,
        'password': fakePassword,
      });
    });

    test('normalizeXtreamServer : sans identifiants ni fichier PHP', () {
      String? n(String input) => switch (normalizeXtreamServer(input)) {
        final uri? => xtreamServerUrl(uri),
        null => null,
      };
      expect(
        n('fournisseur.example.test:8080'),
        'http://fournisseur.example.test:8080',
      );
      expect(
        n(' https://fournisseur.example.test/ '),
        'https://fournisseur.example.test',
      );
      expect(
        n(
          'http://u:p@fournisseur.example.test:8080/player_api.php'
          '?username=u&password=p',
        ),
        'http://fournisseur.example.test:8080',
      );
      expect(
        n('http://fournisseur.example.test/iptv/get.php?type=m3u'),
        'http://fournisseur.example.test/iptv',
      );
      expect(n(''), isNull);
      expect(n('ftp://fournisseur.example.test'), isNull);
      expect(n('http://'), isNull);
    });
  });
}
