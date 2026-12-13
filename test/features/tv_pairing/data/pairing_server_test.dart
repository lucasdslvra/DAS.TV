import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dastv/core/l10n/generated/app_localizations.dart';
import 'package:dastv/features/tv_pairing/data/pairing_handler.dart';
import 'package:dastv/features/tv_pairing/data/shelf_pairing_server.dart';
import 'package:dastv/features/tv_pairing/domain/pairing_server.dart';
import 'package:dastv/features/tv_pairing/domain/pairing_session.dart';
import 'package:dastv/features/tv_pairing/domain/pairing_submission.dart';
import 'package:dastv/features/tv_pairing/presentation/pairing_controller.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:shelf/shelf.dart';

final _l10n = lookupAppLocalizations(const Locale('fr'));
final _texts = pairingPageTexts(_l10n);
final _base = Uri.parse('http://192.168.1.42:8080/');

Request _get(String path) => Request('GET', _base.resolve(path));

Request _post(
  String path,
  Map<String, String> fields, {
  String type = 'application/x-www-form-urlencoded',
}) => Request(
  'POST',
  _base.resolve(path),
  body: Uri(queryParameters: fields).query,
  headers: {'content-type': type},
);

void main() {
  late PairingSession session;
  late List<PairingSubmission> submissions;
  late List<PairingEvent> events;
  late FutureOr<PairingOutcome> Function(PairingSubmission) answer;
  late PairingHandler handler;

  setUp(() {
    session = PairingSession();
    submissions = [];
    events = [];
    answer = (_) => const PairingAdded(summary: 'Canal Nord : 12 chaînes');
    handler = PairingHandler(
      session: session,
      texts: _texts,
      onSubmit: (submission) async {
        submissions.add(submission);
        return answer(submission);
      },
      onEvent: events.add,
    );
  });

  Future<(int, String)> send(Request request) async {
    final response = await handler(request);
    return (response.statusCode, await response.readAsString());
  }

  Map<String, String> m3u(String token, {String url = _playlist}) => {
    't': token,
    'type': 'm3u',
    'url': url,
    'name': '',
  };

  group('Formulaire servi au navigateur du téléphone', () {
    test('le QR code ouvre le formulaire M3U, sans app à installer', () async {
      final (status, page) = await send(_get('/pair?t=${session.token}'));
      expect(status, 200);
      expect(page, startsWith('<!doctype html>'));
      expect(page, contains('<html lang="fr">'));
      expect(page, contains('name="url"'));
      expect(page, contains('value="${session.token}"'));
      expect(page, contains('action="/pair"'));
      // Identifiants en clair sur le réseau local : la page le signale.
      expect(page, contains(const HtmlEscape().convert(_texts.warning)));
      // Aucune ressource externe.
      expect(page, isNot(contains('https://')));
    });

    test(
      'l\'onglet Xtream montre serveur, identifiant et mot de passe',
      () async {
        final (status, page) = await send(
          _get('/pair?t=${session.token}&type=xtream'),
        );
        expect(status, 200);
        expect(page, contains('name="server"'));
        expect(page, contains('name="username"'));
        expect(page, contains('name="password"'));
        expect(page, contains('type="password"'));
      },
    );

    test('en-têtes : pas de cache, pas de référent, CSP stricte', () async {
      final response = await handler(_get('/pair?t=${session.token}'));
      expect(response.headers['cache-control'], 'no-store');
      expect(response.headers['referrer-policy'], 'no-referrer');
      expect(
        response.headers['content-security-policy'],
        contains("default-src 'none'"),
      );
      expect(response.headers['content-type'], contains('text/html'));
    });

    test('sans jeton valide : refusé et compté (RG13)', () async {
      final (status, page) = await send(_get('/pair?t=faux'));
      expect(status, 403);
      expect(page, contains(_texts.refusedHeading));
      expect(session.invalidRequests, 1);
      final (missing, _) = await send(_get('/pair'));
      expect(missing, 403);
      expect(session.invalidRequests, 2);
    });

    test('une autre adresse (favicon) : 404, non comptée', () async {
      final (status, _) = await send(_get('/favicon.ico'));
      expect(status, 404);
      expect(session.invalidRequests, 0);
      expect(events, [PairingEvent.request]);
    });
  });

  group('Envoi : source ajoutée, confirmation au téléphone', () {
    test(
      'un envoi M3U valide arrive à la TV et le téléphone le confirme',
      () async {
        final (status, page) = await send(_post('/pair', m3u(session.token)));
        expect(status, 200);
        expect(submissions.single, isA<M3uPairingSubmission>());
        expect((submissions.single as M3uPairingSubmission).url, _playlist);
        expect(page, contains(_texts.doneHeading));
        expect(page, contains('Canal Nord : 12 chaînes'));
      },
    );

    test(
      'un envoi Xtream transmet serveur, identifiant et mot de passe',
      () async {
        await send(
          _post('/pair', {
            't': session.token,
            'type': 'xtream',
            'server': 'http://fournisseur.exemple:8080',
            'username': 'utilisateur',
            'password': 'secret',
            'name': 'Salon',
          }),
        );
        final submission = submissions.single as XtreamPairingSubmission;
        expect(submission.server, 'http://fournisseur.exemple:8080');
        expect(submission.username, 'utilisateur');
        expect(submission.password, 'secret');
        expect(submission.name, 'Salon');
      },
    );

    test('un deuxième envoi avec le même jeton est refusé', () async {
      final token = session.token;
      final (first, _) = await send(_post('/pair', m3u(token)));
      expect(first, 200);
      final (second, page) = await send(_post('/pair', m3u(token)));
      expect(second, 403);
      expect(page, contains(_texts.refusedHeading));
      expect(submissions, hasLength(1));
    });

    test('saisie à corriger : le jeton reste valable, pas de mot de passe '
        'renvoyé', () async {
      answer = (_) =>
          const PairingInvalidFields({PairingField.server: 'Serveur faux.'});
      final token = session.token;
      final (status, page) = await send(
        _post('/pair', {
          't': token,
          'type': 'xtream',
          'server': 'pas une adresse',
          'username': 'utilisateur',
          'password': 'secret',
        }),
      );
      expect(status, 422);
      expect(page, contains('Serveur faux.'));
      expect(page, contains('value="pas une adresse"'));
      expect(page, isNot(contains('secret')));
      expect(session.checkToken(token), isTrue);
    });

    test(
      'ajout refusé par le fournisseur : nouveau jeton pour corriger',
      () async {
        answer = (_) => const PairingFailed(
          message: 'Identifiants refusés.',
          field: PairingField.password,
        );
        final token = session.token;
        final (status, page) = await send(
          _post('/pair', {
            't': token,
            'type': 'xtream',
            'server': 'http://fournisseur.exemple:8080',
            'username': 'utilisateur',
            'password': 'secret',
          }),
        );
        expect(status, 422);
        expect(page, contains('Identifiants refusés.'));
        expect(session.checkToken(token), isFalse);
        expect(page, contains('value="${session.token}"'));
        expect(events, contains(PairingEvent.secretsChanged));
        final (again, _) = await send(_post('/pair', m3u(token)));
        expect(again, 403);
      },
    );

    test('un ajout déjà en cours : le second envoi attend son tour', () async {
      final pending = Completer<PairingOutcome>();
      answer = (_) => pending.future;
      final first = send(_post('/pair', m3u(session.token)));
      await Future<void>.delayed(Duration.zero);
      final (status, page) = await send(_post('/pair', m3u(session.token)));
      expect(status, 409);
      expect(page, contains(_texts.busyHeading));
      pending.complete(const PairingAdded(summary: 'ok'));
      expect((await first).$1, 200);
    });

    test('les valeurs sont échappées dans la page', () async {
      answer = (_) => const PairingInvalidFields({PairingField.url: 'URL ?'});
      final (_, page) = await send(
        _post('/pair', m3u(session.token, url: '"><script>x</script>')),
      );
      expect(page, isNot(contains('<script>x')));
      expect(page, contains('&lt;script&gt;'));
    });

    test('corps trop gros, mauvais type ou type de source inconnu : '
        'requête invalide', () async {
      final big = _post('/pair', {
        ...m3u(session.token),
        'name': 'x' * (PairingHandler.maxBodyBytes + 1),
      });
      expect((await send(big)).$1, 400);
      final json = _post('/pair', m3u(session.token), type: 'application/json');
      expect((await send(json)).$1, 400);
      final unknown = _post('/pair', {'t': session.token, 'type': 'ftp'});
      expect((await send(unknown)).$1, 400);
      expect(session.invalidRequests, 3);
      expect(submissions, isEmpty);
    });
  });

  group('Saisie de secours avec le code à 6 chiffres', () {
    test('l\'adresse en clair ouvre la page du code', () async {
      final (status, page) = await send(_get('/'));
      expect(status, 200);
      expect(page, contains(_texts.codeHeading));
      expect(page, contains('name="code"'));
      expect(session.invalidRequests, 0);
    });

    test('un bon code mène au formulaire, puis est remplacé', () async {
      final code = session.code;
      final response = await handler(
        _post('/code', {'code': formatPairingCode(code)}),
      );
      expect(response.statusCode, 303);
      expect(
        response.headers['location'],
        '/pair?t=${Uri.encodeQueryComponent(session.token)}',
      );
      expect(events, contains(PairingEvent.secretsChanged));
      final (status, _) = await send(_get(response.headers['location']!));
      expect(status, 200);
      if (session.code != code) {
        final (reused, _) = await send(_post('/code', {'code': code}));
        expect(reused, 403);
      }
    });

    test('un code faux compte comme requête invalide', () async {
      final wrong = session.code == '000000' ? '111111' : '000000';
      final (status, page) = await send(_post('/code', {'code': wrong}));
      expect(status, 403);
      expect(page, contains(_texts.codeWrong));
      expect(session.invalidRequests, 1);
    });

    test(
      'au 5e échec, le serveur se ferme et refuse même un bon jeton',
      () async {
        final wrong = session.code == '000000' ? '111111' : '000000';
        for (var i = 0; i < 4; i++) {
          expect((await send(_post('/code', {'code': wrong}))).$1, 403);
        }
        final (last, page) = await send(_post('/code', {'code': wrong}));
        expect(last, 403);
        expect(page, contains(_texts.closedHeading));
        expect(events, contains(PairingEvent.closed));
        final (after, _) = await send(_get('/pair?t=${session.token}'));
        expect(after, 410);
        expect(submissions, isEmpty);
      },
    );
  });

  group('Serveur réel sur la boucle locale', () {
    test(
      'sert le formulaire et prend un port libre si 8080 est pris',
      () async {
        final busy = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(busy.close);
        final server = await ShelfPairingServerHost(preferredPort: busy.port)
            .start(
              address: '127.0.0.1',
              session: session,
              texts: _texts,
              onSubmit: (_) async => const PairingAdded(summary: 'ok'),
              onEvent: events.add,
            );
        addTearDown(server.close);
        expect(server.port, isNot(busy.port));

        final client = HttpClient();
        addTearDown(client.close);
        final request = await client.getUrl(
          Uri.parse('http://127.0.0.1:${server.port}/pair?t=${session.token}'),
        );
        final response = await request.close();
        final page = await response.transform(utf8.decoder).join();
        expect(response.statusCode, 200);
        expect(page, contains('name="url"'));
        expect(response.headers.value('x-powered-by'), isNull);
      },
    );
  });
}

const _playlist = 'http://fournisseur.exemple/liste.m3u';
