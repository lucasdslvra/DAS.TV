import 'package:dastv/features/player/data/engine_player_service.dart';
import 'package:dastv/features/player/domain/player_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'player_fakes.dart';

final _live = PlayableMedia(url: Uri.parse('https://stream.example.test/1'));
final _vod = PlayableMedia(
  url: Uri.parse('https://stream.example.test/2'),
  isLive: false,
);

void main() {
  late FakePlayerEngine engine;
  late FakeWakelock wakelock;
  late FakeDelays delays;
  late EnginePlayerService service;

  setUp(() {
    engine = FakePlayerEngine();
    wakelock = FakeWakelock();
    delays = FakeDelays();
    service = EnginePlayerService(
      engine: engine,
      wakelock: wakelock,
      delay: delays.call,
    );
  });

  Future<void> openAndPlay(PlayableMedia media) async {
    await service.open(media);
    engine.startPlayback();
    await flush();
  }

  group('Écran allumé pendant la lecture seulement (T03)', () {
    test('éteint tant que rien n\'est lu', () {
      expect(wakelock.calls, isEmpty);
      expect(wakelock.enabled, isFalse);
    });

    test('allumé dès l\'ouverture et pendant la lecture', () async {
      await openAndPlay(_live);
      expect(service.state.status, PlaybackStatus.playing);
      expect(wakelock.calls, [true]);
    });

    test('coupé à la pause, rallumé à la reprise', () async {
      await openAndPlay(_live);
      await service.pause();
      await flush();
      expect(wakelock.enabled, isFalse);
      await service.play();
      await flush();
      expect(wakelock.enabled, isTrue);
    });

    test('coupé à l\'arrêt', () async {
      await openAndPlay(_live);
      await service.stop();
      expect(wakelock.calls, [true, false]);
    });

    test('coupé à la fin d\'un contenu à la demande', () async {
      await openAndPlay(_vod);
      engine.emitCompleted();
      await flush();
      expect(wakelock.calls, [true, false]);
    });

    test('maintenu pendant la reconnexion, coupé à l\'échec', () async {
      await openAndPlay(_live);
      engine.emitCompleted();
      await flush();
      expect(service.state.status, PlaybackStatus.reconnecting);
      expect(wakelock.calls, [true]);
      for (final wait in EnginePlayerService.defaultRetryDelays) {
        await delays.release(wait);
        await failAndConfirm(engine, delays);
        await flush();
      }
      expect(service.state.status, PlaybackStatus.failed);
      expect(wakelock.calls, [true, false]);
    });

    test('coupé à la libération du lecteur', () async {
      await openAndPlay(_live);
      await service.dispose();
      expect(wakelock.calls, [true, false]);
      expect(engine.disposes, 1);
    });
  });
}
