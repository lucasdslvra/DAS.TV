import 'dart:async';
import 'dart:io';

import 'package:dastv/core/network/image_disk_cache.dart';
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

  /// Laisse une demande atteindre la file d'attente : elle lit d'abord le
  /// disque, sans quoi l'ordre d'arrivée n'est pas garanti.
  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 15));

  /// Lance les demandes l'une après l'autre, dans la file dans cet ordre.
  Future<List<Future<T>>> inTurn<T>(
    Iterable<Future<T> Function()> loads,
  ) async {
    final started = <Future<T>>[];
    for (final load in loads) {
      started.add(load());
      await settle();
    }
    return started;
  }

  ImageDiskCache cache() =>
      ImageDiskCache(client: client, directory: () async => folder);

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

      await expectLater(logos.load(url), throwsA(isA<ImageUnavailable>()));
      await expectLater(logos.load(url), throwsA(isA<ImageUnavailable>()));
      expect(server.requests, hasLength(1));
      expect(folder.listSync(), isEmpty);
    });

    test('URL invalide ou hors http(s) : indisponible sans appel', () async {
      for (final url in ['', 'logo.png', 'file:///etc/passwd', 'data:x']) {
        await expectLater(cache().load(url), throwsA(isA<ImageUnavailable>()));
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
      final logos = ImageDiskCache(
        client: client,
        directory: () async => folder,
        maxConcurrent: 2,
      );
      await Future.wait([
        for (var i = 0; i < 6; i++) logos.load('${server.url('/l/$i.png')}'),
      ]);
      expect(peak, lessThanOrEqualTo(2));
    });

    test(
      'file d\'attente : la demande la plus récente d\'abord (US06)',
      () async {
        final order = <String>[];
        final server = await LocalServer.start((request) async {
          order.add(request.uri.pathSegments.last);
          // Plus long que l'arrivée échelonnée des trois autres demandes.
          await Future<void>.delayed(const Duration(milliseconds: 150));
          request.response.add([1]);
          await request.response.close();
        });
        addTearDown(server.close);
        final posters = ImageDiskCache(
          client: client,
          directory: () async => folder,
          maxConcurrent: 1,
        );
        await Future.wait(
          await inTurn([
            for (var i = 0; i < 4; i++)
              () => posters.load('${server.url('/p/$i.jpg')}'),
          ]),
        );
        // La 0 part aussitôt ; ensuite, la dernière demandée (à l'écran
        // après un défilement) passe devant.
        expect(order, ['0.jpg', '3.jpg', '2.jpg', '1.jpg']);
      },
    );

    test('image prioritaire (fiche) : passe la limite du serveur, puis '
        'devant la file (T10)', () async {
      final release = Completer<void>();
      final started = <String>[];
      final server = await LocalServer.start((request) async {
        final name = request.uri.pathSegments.last;
        started.add(name);
        if (name.startsWith('grille')) await release.future;
        request.response.add([1]);
        await request.response.close();
      });
      addTearDown(server.close);
      final posters = ImageDiskCache(
        client: client,
        directory: () async => folder,
        maxConcurrent: 1,
      );
      // Une affiche de la grille occupe la seule place, une autre attend.
      final grid = await inTurn([
        for (var i = 0; i < 2; i++)
          () => posters.load('${server.url('/p/grille$i.jpg')}'),
      ]);
      // Les images de la fiche passent sans attendre la grille.
      final detail = await inTurn([
        for (var i = 0; i < ImageDiskCache.priorityExtra; i++)
          () => posters.load('${server.url('/p/fiche$i.jpg')}', priority: true),
      ]);
      expect(await Future.wait(detail), [
        for (var i = 0; i < ImageDiskCache.priorityExtra; i++) [1],
      ]);
      expect(started, ['grille0.jpg', 'fiche0.jpg', 'fiche1.jpg']);
      release.complete();
      await Future.wait(grid);
      expect(started.last, 'grille1.jpg');
    });

    test(
      'un serveur lent ne retient pas les images des autres (US06)',
      () async {
        final slowStarted = <String>[];
        final release = Completer<void>();
        final slow = await LocalServer.start((request) async {
          slowStarted.add(request.uri.path);
          await release.future;
          request.response.add([1]);
          await request.response.close();
        });
        addTearDown(slow.close);
        final fast = await LocalServer.start((request) async {
          request.response.add([2]);
          await request.response.close();
        });
        addTearDown(fast.close);
        final posters = ImageDiskCache(
          client: client,
          directory: () async => folder,
          maxConcurrent: 1,
        );
        final blocked = await inTurn([
          () => posters.load('${slow.url('/a.jpg')}'),
          () => posters.load('${slow.url('/b.jpg')}'),
        ]);
        expect(await posters.load('${fast.url('/c.jpg')}'), [2]);
        expect(slowStarted, ['/a.jpg']);
        release.complete();
        await Future.wait(blocked);
      },
    );

    test('serveur muet 3 fois de suite : mis de côté 10 minutes, ses images '
        'échouent aussitôt (US06)', () async {
      var answers = true;
      final server = await LocalServer.start((request) async {
        if (!answers) {
          // Plus long que le délai de réception du client.
          await Future<void>.delayed(const Duration(milliseconds: 300));
        }
        request.response.add([1]);
        await request.response.close();
      });
      addTearDown(server.close);
      final slowClient = NetworkClient(
        defaultHeaders: () => const SourceHeaders(),
        timeouts: const NetworkTimeouts(receive: Duration(milliseconds: 50)),
      );
      addTearDown(slowClient.close);
      var now = DateTime.utc(2026, 12, 8, 20);
      final posters = ImageDiskCache(
        client: slowClient,
        directory: () async => folder,
        clock: () => now,
      );
      String url(int i) => '${server.url('/p/$i.jpg')}';

      answers = false;
      for (var i = 0; i < ImageDiskCache.hostDownAfter; i++) {
        await expectLater(
          posters.load(url(i)),
          throwsA(isA<ImageUnavailable>()),
        );
      }
      expect(server.requests, hasLength(3));
      // Mis de côté : aucun appel, échec immédiat.
      await expectLater(posters.load(url(9)), throwsA(isA<ImageUnavailable>()));
      expect(server.requests, hasLength(3));

      // 10 minutes plus tard, le serveur est réinterrogé ; l'image muette
      // n'était pas marquée en échec, elle revient.
      answers = true;
      now = now.add(ImageDiskCache.hostDownFor);
      expect(await posters.load(url(0)), [1]);
      expect(server.requests, hasLength(4));
    });

    test('limite propre à un hôte (CDN), sinon la limite par défaut', () async {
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
      Future<int> peakWith(Map<String, int> limits, String folderName) async {
        peak = 0;
        final dir = Directory('${folder.path}/$folderName');
        final images = ImageDiskCache(
          client: client,
          directory: () async => dir,
          maxConcurrent: 2,
          hostLimits: limits,
        );
        await Future.wait([
          for (var i = 0; i < 8; i++)
            images.load('${server.url('/$folderName/$i.jpg')}'),
        ]);
        return peak;
      }

      final host = server.url('/').host;
      expect(await peakWith(const {}, 'a'), 2);
      expect(await peakWith({host: 4}, 'b'), 4);
    });

    test('hachage FNV-1a 64 bits', () {
      expect(fnv1a64(''), 'cbf29ce484222325');
      expect(fnv1a64('a'), 'af63dc4c8601ec8c');
      expect(fnv1a64('a'), isNot(fnv1a64('b')));
    });
  });
}
