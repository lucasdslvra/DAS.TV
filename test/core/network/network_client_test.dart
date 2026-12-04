import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dastv/core/network/network_client.dart';
import 'package:flutter_test/flutter_test.dart';

import 'local_server.dart';

const _fast = NetworkTimeouts(
  connect: Duration(seconds: 2),
  send: Duration(seconds: 2),
  receive: Duration(milliseconds: 300),
);

/// Échec sans identifiant, chemin ni paramètre de l'URL.
Matcher _failure(NetworkErrorKind kind, {int? statusCode, String? origin}) =>
    isA<NetworkException>()
        .having((e) => e.kind, 'kind', kind)
        .having((e) => e.statusCode, 'statusCode', statusCode)
        .having((e) => e.origin, 'origin', origin ?? isNotNull)
        .having(
          (e) => e.toString(),
          'toString',
          allOf(
            isNot(contains('lecteur42')),
            isNot(contains('Mdp-Secret_9')),
            isNot(contains('/live/')),
          ),
        );

void main() {
  NetworkClient client({NetworkTimeouts timeouts = _fast}) {
    final client = NetworkClient(
      defaultHeaders: () => const SourceHeaders(userAgent: 'dastv/test'),
      timeouts: timeouts,
    );
    addTearDown(client.close);
    return client;
  }

  test('délais par défaut : 15 s connexion et envoi, 30 s réception', () {
    const timeouts = NetworkTimeouts();
    expect(timeouts.connect, const Duration(seconds: 15));
    expect(timeouts.send, const Duration(seconds: 15));
    expect(timeouts.receive, const Duration(seconds: 30));
  });

  group('lecture', () {
    late LocalServer server;

    setUp(() async {
      server = await LocalServer.start((request) async {
        request.response
          ..headers.contentType = ContentType(
            'audio',
            'x-mpegurl',
            charset: 'utf-8',
          )
          ..write('#EXTM3U\n#EXTINF:-1,Télé Nord\nhttp://s.test/1.ts\n');
        await request.response.close();
      });
    });
    tearDown(() => server.close());

    test(
      'texte en UTF-8 même si le serveur annonce un autre charset',
      () async {
        final latin1Server = await LocalServer.start((request) async {
          request.response
            ..headers.contentType = ContentType(
              'text',
              'plain',
              charset: 'latin1',
            )
            ..add(utf8.encode('Télé Nord'))
            ..add([0xE9, 0x0A])
            ..write('Atlas Info');
          await request.response.close();
        });
        addTearDown(latin1Server.close);
        expect(
          await client().getText(latin1Server.url()),
          'Télé Nord\uFFFD\nAtlas Info',
        );
      },
    );

    test('texte UTF-8, octets et flux', () async {
      final http = client();
      expect(await http.getText(server.url()), contains('Télé Nord'));
      expect(await http.getBytes(server.url()), isNotEmpty);
      final stream = await http.getStream(server.url());
      final bytes = await stream.expand((chunk) => chunk).toList();
      expect(bytes, isNotEmpty);
    });
  });

  group('échecs, sans URL complète', () {
    test('délai de réception dépassé', () async {
      final server = await LocalServer.start((request) async {
        await Future<void>.delayed(const Duration(seconds: 2));
        await request.response.close();
      });
      addTearDown(server.close);

      await expectLater(
        client().getText(server.url()),
        throwsA(_failure(NetworkErrorKind.timeout, origin: server.origin)),
      );
    });

    test('délai dépassé au milieu d\'un flux', () async {
      final server = await LocalServer.start((request) async {
        request.response.write('#EXTM3U\n');
        await request.response.flush();
        await Future<void>.delayed(const Duration(seconds: 2));
        await request.response.close();
      });
      addTearDown(server.close);

      final stream = await client().getStream(server.url());
      await expectLater(
        stream.drain<void>(),
        throwsA(_failure(NetworkErrorKind.timeout)),
      );
    });

    test('annulation', () async {
      final server = await LocalServer.start((request) async {
        await Future<void>.delayed(const Duration(seconds: 2));
        await request.response.close();
      });
      addTearDown(server.close);

      final token = CancelToken();
      final request = client(timeouts: const NetworkTimeouts())
          .getText(server.url(), cancelToken: token);
      Timer(const Duration(milliseconds: 100), token.cancel);

      await expectLater(
        request,
        throwsA(_failure(NetworkErrorKind.cancelled, origin: server.origin)),
      );
    });

    test('statut HTTP hors 2xx, corps de réponse ignoré', () async {
      final server = await LocalServer.start((request) async {
        request.response
          ..statusCode = HttpStatus.forbidden
          ..write(
            '{"user_info":{"username":"lecteur42",'
            '"password":"Mdp-Secret_9","auth":0}}',
          );
        await request.response.close();
      });
      addTearDown(server.close);

      await expectLater(
        client().getText(server.url()),
        throwsA(
          _failure(
            NetworkErrorKind.badStatus,
            statusCode: 403,
            origin: server.origin,
          ),
        ),
      );
    });

    test('connexion refusée', () async {
      final server = await LocalServer.start((request) async {});
      final url = server.url();
      final origin = server.origin;
      await server.close();

      await expectLater(
        client().getText(url),
        throwsA(_failure(NetworkErrorKind.connection, origin: origin)),
      );
    });

    test('aucune DioException ne sort du client', () async {
      final server = await LocalServer.start((request) async {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
      });
      addTearDown(server.close);

      Object? caught;
      try {
        await client().getBytes(server.url());
      } on Object catch (error) {
        caught = error;
      }
      expect(caught, isA<NetworkException>());
      expect(
        caught.toString(),
        '${NetworkException(NetworkErrorKind.badStatus, statusCode: 404, origin: server.origin)}',
      );
    });
  });
}
