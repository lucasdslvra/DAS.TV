import 'package:dastv/core/utils/app_version.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/player/domain/live_queue.dart';
import 'package:dastv/features/player/domain/player_service.dart';
import 'package:dastv/features/player/presentation/live_player_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../data/player_fakes.dart';
import 'live_player_fakes.dart';

void main() {
  group('File de zapping (US02)', () {
    test('suivante et précédente dans l\'ordre affiché', () {
      final queue = LiveQueue(testGroup, index: 1);
      expect(queue.current.name, 'Atlas Info');
      expect(queue.next().current.name, 'Horizon Sport');
      expect(queue.previous().current.name, 'Canal Nord');
      expect(queue.nextChannel.name, 'Horizon Sport');
      expect(queue.previousChannel.name, 'Canal Nord');
    });

    test('le zapping boucle d\'une extrémité à l\'autre', () {
      final last = LiveQueue(testGroup, index: 3);
      expect(last.next().current.name, 'Canal Nord');
      final first = LiveQueue(testGroup);
      expect(first.previous().current.name, 'Méridien');
    });

    test('une seule chaîne : pas de zapping', () {
      final queue = LiveQueue([testGroup.first]);
      expect(queue.canZap, isFalse);
      expect(queue.next().current, same(testGroup.first));
    });

    test('liste figée au lancement', () {
      final source = [...testGroup];
      final queue = LiveQueue(source);
      source.removeLast();
      expect(queue.channels, hasLength(4));
      expect(() => queue.channels.add(testGroup.first), throwsUnsupportedError);
    });

    test('liste vide ou index hors limites refusés', () {
      expect(() => LiveQueue(const []), throwsArgumentError);
      expect(() => LiveQueue(testGroup, index: 4), throwsRangeError);
    });
  });

  group('Contrôleur : zapping dans le groupe courant (US02)', () {
    late PlayerTestBed bed;
    late ProviderContainer container;
    late LivePlayerController controller;

    setUp(() {
      bed = PlayerTestBed();
      container = bed.container();
      controller = container.read(livePlayerProvider.notifier);
    });

    Future<void> start(int index) async {
      await controller.start(testGroup, index, appLanguage: 'fr');
      await flush();
    }

    String current() => container.read(livePlayerProvider).channel!.name;

    test('lance la chaîne touchée, en direct', () async {
      await start(1);
      expect(current(), 'Atlas Info');
      expect(bed.lastOpenedUrl, testGroup[1].streamUrl);
      expect(bed.engine.opens.last.media.isLive, isTrue);
      expect(
        container.read(livePlayerProvider).playback.status,
        PlaybackStatus.opening,
      );
    });

    test('suivante, précédente, avec bouclage', () async {
      await start(3);
      await controller.next();
      expect(current(), 'Canal Nord');
      expect(bed.lastOpenedUrl, testGroup[0].streamUrl);
      await controller.previous();
      expect(current(), 'Méridien');
      await controller.previous();
      expect(current(), 'Horizon Sport');
      expect(bed.engine.opens, hasLength(4));
    });

    test('une seule chaîne : le zapping ne rouvre rien', () async {
      await controller.start([testGroup.first], 0, appLanguage: 'fr');
      await controller.next();
      await controller.previous();
      expect(bed.engine.opens, hasLength(1));
    });

    test('fermer arrête la lecture et oublie la file', () async {
      await start(0);
      await controller.close();
      await flush();
      expect(container.read(livePlayerProvider).queue, isNull);
      expect(bed.service.state, PlaybackState.idle);
      await controller.next();
      expect(bed.engine.opens, hasLength(1));
    });

    test('pause puis reprise', () async {
      await start(0);
      bed.engine.startPlayback();
      await flush();
      await controller.togglePause();
      await flush();
      expect(
        container.read(livePlayerProvider).playback.status,
        PlaybackStatus.paused,
      );
      await controller.togglePause();
      await flush();
      expect(container.read(livePlayerProvider).playback.isActive, isTrue);
    });

    test('couper le son passe le volume à 0, le rétablir à 1', () async {
      await start(0);
      await controller.toggleMute();
      expect(container.read(livePlayerProvider).muted, isTrue);
      await controller.toggleMute();
      expect(container.read(livePlayerProvider).muted, isFalse);
      expect(bed.engine.volumes, [0, 1]);
    });
  });

  group('En-têtes HTTP du flux : chaîne, puis source, puis défaut', () {
    late PlayerTestBed bed;
    late LivePlayerController controller;

    setUp(() {
      bed = PlayerTestBed();
      controller = bed.container().read(livePlayerProvider.notifier);
    });

    test('ceux de la chaîne (déjà fusionnés avec la source)', () async {
      await controller.start(
        [
          testChannel(
            0,
            'Canal Nord',
            userAgent: 'Lecteur-Test/1.0',
            referer: 'http://portail.example.test/',
          ),
        ],
        0,
        appLanguage: 'fr',
      );
      final media = bed.engine.opens.last.media;
      expect(media.userAgent, 'Lecteur-Test/1.0');
      expect(media.referer, 'http://portail.example.test/');
    });

    test('sans en-tête : User-Agent par défaut de l\'app', () async {
      await controller.start(
        [testChannel(0, 'Canal Nord')],
        0,
        appLanguage: 'fr',
      );
      final media = bed.engine.opens.last.media;
      expect(media.userAgent, defaultUserAgent);
      expect(media.referer, isNull);
    });
  });

  group('Historique (décision US02)', () {
    late PlayerTestBed bed;
    late LivePlayerController controller;

    setUp(() {
      bed = PlayerTestBed();
      controller = bed.container().read(livePlayerProvider.notifier);
    });

    test('écrit à la première image, une fois par lancement', () async {
      await controller.start(testGroup, 0, appLanguage: 'fr');
      await flush();
      expect(bed.history.views, isEmpty);

      bed.engine.startPlayback();
      await flush();
      expect(bed.history.views, [testGroup[0].key]);

      // Pause puis reprise : même lancement, pas de nouvelle entrée.
      await controller.togglePause();
      await flush();
      await controller.togglePause();
      bed.engine.emitPosition(const Duration(seconds: 5));
      await flush();
      expect(bed.history.views, hasLength(1));
    });

    test('un zapping rapide sans image n\'écrit rien', () async {
      await controller.start(testGroup, 0, appLanguage: 'fr');
      await controller.next();
      await controller.next();
      await flush();
      expect(bed.history.views, isEmpty);
      bed.engine.startPlayback();
      await flush();
      expect(bed.history.views, [testGroup[2].key]);
    });
  });

  group('URL illisible', () {
    test('format non pris en charge, sans plantage', () async {
      final bed = PlayerTestBed();
      final container = bed.container();
      const broken = Channel(
        sourceId: 1,
        streamUrl: '://',
        name: 'Canal Nord',
        position: 0,
      );
      await container
          .read(livePlayerProvider.notifier)
          .start(const [broken], 0, appLanguage: 'fr');
      await flush();
      expect(bed.engine.opens, isEmpty);
      expect(
        container.read(livePlayerProvider).playback,
        const PlaybackState(
          status: PlaybackStatus.failed,
          failure: PlayerFailure(PlayerFailureKind.unsupported),
        ),
      );
    });
  });
}
