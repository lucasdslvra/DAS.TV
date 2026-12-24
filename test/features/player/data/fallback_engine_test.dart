import 'package:dastv/features/player/data/engine_player_service.dart';
import 'package:dastv/features/player/data/fallback_engine.dart';
import 'package:dastv/features/player/domain/player_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'player_fakes.dart';

final _live = PlayableMedia(
  url: Uri.parse('http://stream.example.test/live/1.ts'),
);
final _movie = PlayableMedia(
  url: Uri.parse('http://stream.example.test/movie/2.mkv'),
  isLive: false,
);

/// Second moteur de l'essai TV (T12, ADR 0035).
void main() {
  late FakePlayerEngine primary;
  late FakePlayerEngine secondary;
  late int created;
  late FallbackEngine engine;
  late FakeDelays delays;
  late EnginePlayerService service;

  setUp(() {
    primary = FakePlayerEngine();
    secondary = FakePlayerEngine();
    created = 0;
    engine = FallbackEngine(
      primary: primary,
      createSecondary: () {
        created++;
        return secondary;
      },
    );
    delays = FakeDelays();
    service = EnginePlayerService(
      engine: engine,
      wakelock: FakeWakelock(),
      delay: delays.call,
    );
  });

  tearDown(() => service.dispose());

  test('le second moteur n\'est pas créé tant que le premier lit', () async {
    await service.open(_live);
    primary.startPlayback();
    await flush();
    expect(service.state.status, PlaybackStatus.playing);
    expect(created, 0);
    expect(engine.active.value, primary);
  });

  test('format refusé : le second moteur prend le relais sans échec', () async {
    await service.setMuted(true);
    await service.open(_live);
    primary.emitError(PlayerFailureKind.unsupported);
    await flush();
    expect(engine.active.value, secondary);
    expect(primary.stops, 1);
    expect(secondary.opens.single.media, _live);
    expect(secondary.volumes, [0]);

    secondary.startPlayback();
    await flush();
    expect(service.state.status, PlaybackStatus.playing);

    // Le premier moteur, arrêté, ne dit plus rien au lecteur.
    primary.emitCompleted();
    await flush();
    expect(service.state.status, PlaybackStatus.playing);
  });

  test('un film reprend là où il en était', () async {
    await service.open(_movie, start: const Duration(minutes: 5));
    primary.startPlayback(from: const Duration(minutes: 5));
    await flush();
    primary.emitError(PlayerFailureKind.unsupported);
    await flush();
    expect(
      secondary.opens.single.start,
      const Duration(minutes: 5, seconds: 1),
    );
  });

  test('un flux refusé s\'ouvre ensuite avec le second moteur, les autres '
      'avec le premier', () async {
    await service.open(_live);
    primary.emitError(PlayerFailureKind.unsupported);
    await flush();
    await service.open(_movie);
    expect(engine.active.value, primary);
    await service.open(_live);
    expect(engine.active.value, secondary);
    expect(primary.opens, hasLength(2));
    expect(created, 1);
  });

  test('coupure réseau : reconnexion avec le même moteur', () async {
    await service.open(_live);
    await failAndConfirm(primary, delays);
    await delays.release(EnginePlayerService.defaultRetryDelays.first);
    expect(primary.opens, hasLength(2));
    expect(created, 0);
  });

  test('un arrêt pendant le relais ne rouvre rien', () async {
    await service.open(_live);
    primary.emitError(PlayerFailureKind.unsupported);
    // L'erreur arrive, puis l'utilisateur quitte aussitôt.
    await Future<void>.delayed(Duration.zero);
    await service.stop();
    await flush();
    expect(service.state.status, PlaybackStatus.idle);
    expect(secondary.opens.length - secondary.stops, lessThanOrEqualTo(0));
  });

  test('comparaison : le même flux rouvert avec chaque moteur', () async {
    await service.open(_live);
    primary.startPlayback();
    await flush();
    await engine.setForceSecondary(true);
    expect(engine.active.value, secondary);
    expect(secondary.opens, hasLength(1));
    await engine.setForceSecondary(false);
    expect(engine.active.value, primary);
    expect(primary.opens, hasLength(2));
  });
}
