import 'package:dastv/core/network/secret_masker.dart';
import 'package:dastv/features/player/data/engine_player_service.dart';
import 'package:dastv/features/player/data/media_kit_engine.dart';
import 'package:dastv/features/player/domain/player_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'player_fakes.dart';

const _s1 = Duration(seconds: 1);
const _s2 = Duration(seconds: 2);
const _s4 = Duration(seconds: 4);
const _stall = EnginePlayerService.defaultStallTimeout;
const _grace = EnginePlayerService.defaultErrorGrace;

final _live = PlayableMedia(
  url: Uri.parse('http://user:secret@stream.example.test/live/1.ts'),
);
final _vod = PlayableMedia(
  url: Uri.parse('http://user:secret@stream.example.test/movie/1.mp4'),
  isLive: false,
);

void main() {
  late FakePlayerEngine engine;
  late FakeDelays delays;
  late EnginePlayerService service;
  late List<PlaybackState> states;
  late List<PlayerFailure> failures;

  setUp(() {
    engine = FakePlayerEngine();
    delays = FakeDelays();
    service = EnginePlayerService(
      engine: engine,
      wakelock: FakeWakelock(),
      delay: delays.call,
    );
    states = [];
    failures = [];
    service.states.listen(states.add);
    service.failures.listen(failures.add);
  });

  tearDown(() => service.dispose());

  List<Duration> retryWaits() => [
    for (final d in delays.requested)
      if (d != _stall && d != _grace) d,
  ];

  Future<void> openAndPlay(PlayableMedia media) async {
    await service.open(media);
    engine.startPlayback();
    await flush();
    expect(service.state.status, PlaybackStatus.playing);
  }

  group('Reconnexion (T03)', () {
    test('3 délais par défaut, croissants, un par tentative', () {
      const delays = EnginePlayerService.defaultRetryDelays;
      expect(delays, hasLength(maxReconnectAttempts));
      expect(delays, [_s1, _s2, _s4]);
      for (var i = 1; i < delays.length; i++) {
        expect(delays[i], greaterThan(delays[i - 1]));
      }
    });

    test('une coupure déclenche 3 tentatives à délai croissant, '
        'puis une erreur réseau', () async {
      await openAndPlay(_live);

      // Coupure : fin inattendue du direct.
      engine.emitCompleted();
      await flush();
      for (final (attempt, wait) in [(1, _s1), (2, _s2), (3, _s4)]) {
        expect(
          service.state,
          PlaybackState(
            status: PlaybackStatus.reconnecting,
            reconnectAttempt: attempt,
          ),
        );
        // Rien ne se rouvre avant la fin du délai.
        expect(engine.opens, hasLength(attempt));
        await delays.release(wait);
        expect(engine.opens, hasLength(attempt + 1));
        expect(engine.opens.last.media, same(_live));
        // La tentative échoue.
        await failAndConfirm(engine, delays);
        await flush();
      }

      expect(retryWaits(), [_s1, _s2, _s4]);
      expect(
        service.state,
        const PlaybackState(
          status: PlaybackStatus.failed,
          failure: PlayerFailure(PlayerFailureKind.network),
        ),
      );
      expect(failures, [const PlayerFailure(PlayerFailureKind.network)]);
      expect(engine.opens, hasLength(4));
      expect(engine.stops, 1);
    });

    test('une lecture qui repart remet le compteur à zéro', () async {
      await openAndPlay(_live);
      engine.emitCompleted();
      await flush();
      await delays.release(_s1);
      engine.startPlayback();
      await flush();
      expect(service.state.status, PlaybackStatus.playing);
      expect(service.state.reconnectAttempt, 0);

      engine.emitCompleted();
      await flush();
      expect(service.state.reconnectAttempt, 1);
      expect(retryWaits(), [_s1, _s1]);
    });

    test(
      'un flux qui ne démarre pas en 15 s compte comme une coupure',
      () async {
        await service.open(_live);
        await flush();
        expect(service.state.status, PlaybackStatus.opening);
        await delays.release(_stall);
        expect(service.state.status, PlaybackStatus.reconnecting);
        expect(service.state.reconnectAttempt, 1);
      },
    );

    test(
      'une image figée pendant la lecture compte comme une coupure',
      () async {
        await openAndPlay(_live);
        engine.emitBuffering(true);
        await flush();
        expect(service.state.status, PlaybackStatus.buffering);
        await delays.release(_stall);
        expect(service.state.status, PlaybackStatus.reconnecting);
      },
    );

    test('une erreur isolée pendant une lecture fluide est ignorée', () async {
      await openAndPlay(_live);
      engine.emitError();
      await flush();
      expect(service.state.status, PlaybackStatus.playing);
      expect(delays.pending, isNot(contains(_grace)));
      expect(retryWaits(), isEmpty);
    });

    test('une erreur à l\'ouverture suivie d\'une image dans les 5 s '
        'n\'est pas une coupure', () async {
      // Cas du simulateur iOS : libmpv signale une erreur sans gravité
      // pendant l'ouverture, puis lit normalement.
      await service.open(_live);
      engine.emitError();
      await flush();
      expect(delays.pending, contains(_grace));
      engine.startPlayback();
      await flush();
      await delays.release(_grace);
      expect(service.state.status, PlaybackStatus.playing);
      expect(engine.opens, hasLength(1));
      expect(retryWaits(), isEmpty);
    });

    test('une erreur à l\'ouverture sans image pendant 5 s '
        'est une coupure', () async {
      await service.open(_live);
      engine.emitError();
      await flush();
      expect(service.state.status, PlaybackStatus.opening);
      await delays.release(_grace);
      expect(service.state.status, PlaybackStatus.reconnecting);
    });

    test('une fin de flux avant la première image est une coupure', () async {
      await service.open(_vod);
      engine.emitCompleted();
      await flush();
      await delays.release(_grace);
      expect(service.state.status, PlaybackStatus.reconnecting);
    });

    test('un format non pris en charge échoue sans reconnexion', () async {
      await service.open(_live);
      await failAndConfirm(engine, delays, PlayerFailureKind.unsupported);
      expect(service.state.status, PlaybackStatus.failed);
      expect(failures, [const PlayerFailure(PlayerFailureKind.unsupported)]);
      expect(retryWaits(), isEmpty);
    });

    test('un contenu à la demande reprend à la dernière position', () async {
      await openAndPlay(_vod);
      engine.emitPosition(const Duration(seconds: 42));
      engine.emitBuffering(true);
      await failAndConfirm(engine, delays);
      await flush();
      await delays.release(_s1);
      expect(engine.opens.last.start, const Duration(seconds: 42));
    });

    test('la fin d\'un contenu à la demande n\'est pas une coupure', () async {
      await openAndPlay(_vod);
      engine.emitCompleted();
      await flush();
      expect(service.state.status, PlaybackStatus.ended);
      expect(retryWaits(), isEmpty);
    });

    test('une pause annule la reconnexion en attente', () async {
      await openAndPlay(_live);
      engine.emitCompleted();
      await flush();
      await service.pause();
      await delays.release(_s1);
      expect(engine.opens, hasLength(1));
      expect(service.state.status, PlaybackStatus.paused);
    });

    test('lecture après un échec : on repart de zéro', () async {
      await service.open(_live);
      await failAndConfirm(engine, delays);
      for (final wait in [_s1, _s2, _s4]) {
        await flush();
        await delays.release(wait);
        await failAndConfirm(engine, delays);
      }
      await flush();
      expect(service.state.status, PlaybackStatus.failed);

      await service.play();
      expect(engine.opens, hasLength(5));
      expect(service.state.status, PlaybackStatus.opening);
    });
  });

  group('Aucune URL dans les erreurs (ADR 0002)', () {
    test(
      'l\'erreur remontée ne contient ni l\'URL ni les identifiants',
      () async {
        await service.open(_live);
        await failAndConfirm(engine, delays);
        for (final wait in [_s1, _s2, _s4]) {
          await flush();
          await delays.release(wait);
          await failAndConfirm(engine, delays);
        }
        await flush();
        for (final text in [
          service.state.toString(),
          failures.single.toString(),
          _live.toString(),
        ]) {
          expect(text, isNot(contains('secret')));
          expect(text, isNot(contains('stream.example.test')));
        }
      },
    );

    test('le journal mpv de diagnostic est masqué', () {
      final masked = maskSecrets(
        'tcp: Failed to open http://user:secret@stream.example.test:8080/'
        'live/user/secret/1.ts?token=abc',
      );
      expect(masked, 'tcp: Failed to open http://stream.example.test:8080/…');
      expect(masked, isNot(contains('secret')));
      expect(masked, isNot(contains('abc')));
    });

    test('seules les erreurs d\'accès au flux comptent', () {
      expect(isStreamError('stream', 'Failed to open the file.'), isTrue);
      expect(isStreamError('ffmpeg', 'tcp: Connection refused'), isTrue);
      expect(
        isStreamError('cplayer', 'Failed to recognize file format.'),
        isTrue,
      );
      expect(
        isStreamError(
          'cplayer',
          'Could not open/initialize audio device -> no sound.',
        ),
        isFalse,
      );
      expect(isStreamError('vd', 'Could not create device.'), isFalse);
      expect(isStreamError('ao/audiounit', 'init failed'), isFalse);
      expect(isStreamError('ffmpeg/video', 'h264: error'), isFalse);
    });

    test('le message mpv est classé puis oublié', () {
      expect(
        classifyMpvError(
          'tcp: Failed to open http://user:secret@stream.example.test/1.ts',
        ),
        PlayerFailureKind.network,
      );
      expect(
        classifyMpvError('Failed to recognize file format.'),
        PlayerFailureKind.unsupported,
      );
    });
  });
}
