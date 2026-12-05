import 'package:dastv/features/player/data/engine_player_service.dart';
import 'package:dastv/features/player/data/media_kit_engine.dart';
import 'package:dastv/features/player/domain/player_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'player_fakes.dart';

final _live = PlayableMedia(
  url: Uri.parse('http://stream.example.test/live/1.ts'),
);

void main() {
  group('Vidéo sans décodeur (ADR 0014)', () {
    late FakePlayerEngine engine;
    late FakeDelays delays;
    late EnginePlayerService service;
    late List<PlayerFailure> failures;

    setUp(() {
      engine = FakePlayerEngine();
      delays = FakeDelays();
      service = EnginePlayerService(
        engine: engine,
        wakelock: FakeWakelock(),
        delay: delays.call,
      );
      failures = [];
      service.failures.listen(failures.add);
    });

    tearDown(() => service.dispose());

    test('le son joue déjà : échec immédiat, sans reconnexion', () async {
      await service.open(_live);
      engine.startPlayback();
      await flush();
      expect(service.state.status, PlaybackStatus.playing);

      engine.emitFatalError();
      await flush();
      expect(
        service.state,
        const PlaybackState(
          status: PlaybackStatus.failed,
          failure: PlayerFailure(PlayerFailureKind.unsupported),
        ),
      );
      expect(failures, [const PlayerFailure(PlayerFailureKind.unsupported)]);
      expect(engine.stops, 1);

      // Aucune attente de reconnexion : les délais restants (surveillance)
      // libérés n'en déclenchent pas.
      for (final wait in {...delays.pending}) {
        await delays.release(wait);
      }
      expect(engine.opens, hasLength(1));
      expect(service.state.status, PlaybackStatus.failed);
    });

    test(
      'pendant l\'ouverture : échec immédiat, sans délai de grâce',
      () async {
        await service.open(_live);
        engine.emitFatalError();
        await flush();
        expect(service.state.status, PlaybackStatus.failed);
        expect(failures, hasLength(1));
      },
    );

    test('lecteur arrêté : ignorée', () async {
      engine.emitFatalError();
      await service.open(_live);
      await service.stop();
      engine.emitFatalError();
      await flush();
      expect(failures, isEmpty);
      expect(service.state, PlaybackState.idle);
    });
  });

  group('Message mpv de vidéo sans décodeur', () {
    test('aucun décodeur pour la piste vidéo', () {
      expect(
        isVideoDecoderFailure(
          'vd',
          "Failed to initialize a decoder for codec 'hevc'.",
        ),
        isTrue,
      );
    });

    test('ni l\'audio ni le décodage matériel', () {
      expect(
        isVideoDecoderFailure(
          'ad',
          "Failed to initialize a decoder for codec 'eac3'.",
        ),
        isFalse,
      );
      expect(isVideoDecoderFailure('vd', 'Could not create device.'), isFalse);
    });
  });
}
