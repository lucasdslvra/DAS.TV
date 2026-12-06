import 'dart:convert';
import 'dart:io';

import 'package:dastv/core/network/network_client.dart';
import 'package:dastv/core/utils/app_version.dart';
import 'package:dastv/features/settings/data/github_release_source.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../core/network/local_server.dart';

void main() {
  group('Dernière release sur GitHub (US17)', () {
    late LocalServer server;
    late Object? body;
    late int status;
    final paths = <String>[];

    setUp(() async {
      body = {
        'tag_name': 'v1.1.0',
        'draft': false,
        'prerelease': false,
        'html_url': 'https://piege.example.test/release',
      };
      status = 200;
      paths.clear();
      server = await LocalServer.start((request) async {
        paths.add(request.uri.toString());
        request.response
          ..statusCode = status
          ..headers.contentType = ContentType.json
          ..write(jsonEncode(body));
        await request.response.close();
      });
    });
    tearDown(() => server.close());

    /// Client dont les en-têtes par défaut sont ceux d'un utilisateur qui a
    /// réglé un User-Agent et un Referer (US15).
    NetworkClient client() {
      final client = NetworkClient(
        defaultHeaders: () => const SourceHeaders(
          userAgent: 'Lecteur/2.0',
          referer: 'http://portail.example.test/',
        ),
      );
      addTearDown(client.close);
      return client;
    }

    GitHubReleaseSource source({bool includePrereleases = false}) =>
        GitHubReleaseSource(
          client(),
          includePrereleases: includePrereleases,
          apiBase: Uri.parse('http://127.0.0.1:${server.url().port}'),
        );

    test('interroge /releases/latest du dépôt de dastv', () {
      expect(
        GitHubReleaseSource(client()).url.toString(),
        'https://api.github.com/repos/lucasdslvra/DAS.TV/releases/latest',
      );
    });

    test(
      'dernière release : tag, version, page construite par l\'app',
      () async {
        final release = await source().latest();
        expect(paths.single, '/repos/lucasdslvra/DAS.TV/releases/latest');
        expect(release.tag, 'v1.1.0');
        expect(release.version.toString(), '1.1.0');
        // Jamais l'adresse de la réponse.
        expect(
          release.pageUrl.toString(),
          '$githubRepositoryUrl/releases/tag/v1.1.0',
        );
      },
    );

    test('requête anonyme : User-Agent de l\'app, rien d\'autre', () async {
      await source().latest();
      final headers = server.requests.single;
      expect(headers.value('user-agent'), 'dastv/$appVersion');
      for (final name in ['referer', 'authorization', 'cookie']) {
        expect(headers.value(name), isNull, reason: name);
      }
      final sent = <String>[];
      headers.forEach((name, _) => sent.add(name));
      expect(
        sent.toSet().difference({
          'user-agent',
          'host',
          'accept-encoding',
          'content-length',
        }),
        isEmpty,
      );
      expect(paths.single, isNot(contains('?')));
    });

    test('tag invalide ou absent : échec', () async {
      for (final invalid in [
        {'tag_name': 'nightly'},
        {'tag_name': 42},
        <String, Object>{},
        ['v1.1.0'],
      ]) {
        body = invalid;
        await expectLater(
          source().latest(),
          throwsFormatException,
          reason: '$invalid',
        );
      }
    });

    test('erreur du serveur (limite de requêtes) : échec réseau', () async {
      status = 403;
      body = {'message': 'API rate limit exceeded'};
      await expectLater(
        source().latest(),
        throwsA(
          isA<NetworkException>().having((e) => e.statusCode, 'code', 403),
        ),
      );
    });

    test('réponse qui n\'est pas du JSON : échec', () async {
      await server.close();
      server = await LocalServer.start((request) async {
        request.response.write('<html>');
        await request.response.close();
      });
      await expectLater(source().latest(), throwsFormatException);
    });

    test(
      'essai avec les prereleases : la plus haute, sans brouillon',
      () async {
        body = [
          {'tag_name': 'v1.0.0-rc2', 'draft': false, 'prerelease': true},
          {'tag_name': 'v1.0.0-rc4', 'draft': true, 'prerelease': true},
          {'tag_name': 'v1.0.0-rc3', 'draft': false, 'prerelease': true},
          {'tag_name': 'essai', 'draft': false},
        ];
        final release = await source(includePrereleases: true).latest();
        expect(paths.single, '/repos/lucasdslvra/DAS.TV/releases?per_page=20');
        expect(release.tag, 'v1.0.0-rc3');
        expect(
          release.pageUrl.toString(),
          '$githubRepositoryUrl/releases/tag/v1.0.0-rc3',
        );

        body = <Object>[];
        await expectLater(
          source(includePrereleases: true).latest(),
          throwsFormatException,
        );
      },
    );
  });
}
