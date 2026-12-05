import 'dart:io';

import 'package:dastv/core/network/logo_cache.dart';
import 'package:dastv/core/network/network_client.dart';
import 'package:flutter_test/flutter_test.dart';

import 'local_server.dart';

void main() {
  late Directory folder;
  late NetworkClient client;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('dastv_logos_');
    client = NetworkClient(defaultHeaders: () => const SourceHeaders());
  });
  tearDown(() async {
    client.close();
    await folder.delete(recursive: true);
  });

  LogoCache cache() => LogoCache(client: client, directory: () async => folder);

  group('Cache disque des logos (US01)', () {
    test('téléchargé une fois, puis lu sur le disque', () async {
      final server = await LocalServer.start((request) async {
        request.response.add([1, 2, 3, 4]);
        await request.response.close();
      });
      addTearDown(server.close);
      final url = '${server.url('/logos/cn.png')}';

      expect(await cache().load(url), [1, 2, 3, 4]);
      // Nouvelle instance (nouveau lancement) : aucun appel réseau.
      expect(await cache().load(url), [1, 2, 3, 4]);
      expect(server.requests, hasLength(1));

      final files = folder.listSync().map((f) => f.uri.pathSegments.last);
      expect(files, [fnv1a64(url)], reason: 'aucune URL sur le disque');
    });

    test('échec : logo indisponible, pas redemandé', () async {
      final server = await LocalServer.start((request) async {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
      });
      addTearDown(server.close);
      final url = '${server.url('/logos/absent.png')}';
      final logos = cache();

      await expectLater(logos.load(url), throwsA(isA<LogoUnavailable>()));
      await expectLater(logos.load(url), throwsA(isA<LogoUnavailable>()));
      expect(server.requests, hasLength(1));
      expect(folder.listSync(), isEmpty);
    });

    test('URL invalide ou hors http(s) : indisponible sans appel', () async {
      for (final url in ['', 'logo.png', 'file:///etc/passwd', 'data:x']) {
        await expectLater(cache().load(url), throwsA(isA<LogoUnavailable>()));
      }
    });

    test('au plus N téléchargements simultanés', () async {
      var running = 0;
      var peak = 0;
      final server = await LocalServer.start((request) async {
        running++;
        if (running > peak) peak = running;
        await Future<void>.delayed(const Duration(milliseconds: 30));
        running--;
        request.response.add([1]);
        await request.response.close();
      });
      addTearDown(server.close);
      final logos = LogoCache(
        client: client,
        directory: () async => folder,
        maxConcurrent: 2,
      );
      await Future.wait([
        for (var i = 0; i < 6; i++) logos.load('${server.url('/l/$i.png')}'),
      ]);
      expect(peak, lessThanOrEqualTo(2));
    });

    test('hachage FNV-1a 64 bits', () {
      expect(fnv1a64(''), 'cbf29ce484222325');
      expect(fnv1a64('a'), 'af63dc4c8601ec8c');
      expect(fnv1a64('a'), isNot(fnv1a64('b')));
    });
  });
}
