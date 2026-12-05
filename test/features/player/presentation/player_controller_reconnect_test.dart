import 'package:dastv/core/design/widgets/v_toast.dart';
import 'package:dastv/features/player/data/engine_player_service.dart';
import 'package:dastv/features/player/domain/player_service.dart';
import 'package:dastv/features/player/presentation/live_player_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import '../data/player_fakes.dart';
import 'live_player_fakes.dart';
import 'live_player_harness.dart';

const _s1 = Duration(seconds: 1);
const _s2 = Duration(seconds: 2);
const _s4 = Duration(seconds: 4);

void main() {
  group('Reconnexion vue du contrôleur (US02, horloge simulée)', () {
    test('coupure : 3 essais à 1 s, 2 s, 4 s, puis échec réseau ; '
        '« Réessayer » relance la chaîne', () async {
      final bed = PlayerTestBed();
      final container = bed.container();
      final controller = container.read(livePlayerProvider.notifier);
      final seen = <PlaybackState>[];
      container.listen(
        livePlayerProvider.select((s) => s.playback),
        (_, next) => seen.add(next),
      );

      await controller.start(testGroup, 1, appLanguage: 'fr');
      bed.engine.startPlayback();
      await flush();
      expect(
        container.read(livePlayerProvider).playback.status,
        PlaybackStatus.playing,
      );

      // Coupure réseau : fin inattendue du direct.
      bed.engine.emitCompleted();
      await flush();
      for (final (attempt, wait) in [(1, _s1), (2, _s2), (3, _s4)]) {
        expect(
          container.read(livePlayerProvider).playback,
          PlaybackState(
            status: PlaybackStatus.reconnecting,
            reconnectAttempt: attempt,
          ),
        );
        await bed.delays.release(wait);
        expect(bed.lastOpenedUrl, testGroup[1].streamUrl);
        await failAndConfirm(bed.engine, bed.delays);
        await flush();
      }

      expect(
        [
          for (final d in bed.delays.requested)
            if (d != EnginePlayerService.defaultStallTimeout &&
                d != EnginePlayerService.defaultErrorGrace)
              d,
        ],
        [_s1, _s2, _s4],
      );
      expect(
        container.read(livePlayerProvider).playback,
        const PlaybackState(
          status: PlaybackStatus.failed,
          failure: PlayerFailure(PlayerFailureKind.network),
        ),
      );
      expect(seen.map((s) => s.reconnectAttempt).where((a) => a > 0).toSet(), {
        1,
        2,
        3,
      });
      // Un essai initial et trois reconnexions.
      expect(bed.engine.opens, hasLength(4));

      await controller.retry();
      await flush();
      expect(bed.engine.opens, hasLength(5));
      expect(bed.lastOpenedUrl, testGroup[1].streamUrl);
      expect(
        container.read(livePlayerProvider).playback.status,
        PlaybackStatus.opening,
      );
    });

    test('Lecture après un échec relance aussi la chaîne', () async {
      final bed = PlayerTestBed();
      final container = bed.container();
      final controller = container.read(livePlayerProvider.notifier);
      await controller.start(testGroup, 0, appLanguage: 'fr');
      await flush();
      await failAndConfirm(
        bed.engine,
        bed.delays,
        PlayerFailureKind.unsupported,
      );
      expect(
        container.read(livePlayerProvider).playback.failure,
        const PlayerFailure(PlayerFailureKind.unsupported),
      );
      await controller.togglePause();
      expect(bed.engine.opens, hasLength(2));
    });
  });

  group('Reconnexion à l\'écran (US02)', () {
    setUpAll(loadInter);

    testWidgets('toast pendant les essais, puis message et « Réessayer »', (
      tester,
    ) async {
      final bed = ScreenTestBed();
      await pumpLivePlayer(tester, bed, index: 2);
      bed.service.emitStatus(PlaybackStatus.playing);
      await tester.pump();
      expect(find.byType(VToast), findsNothing);

      for (final attempt in [1, 2, 3]) {
        bed.service.emit(
          PlaybackState(
            status: PlaybackStatus.reconnecting,
            reconnectAttempt: attempt,
          ),
        );
        await tester.pump();
        expect(
          find.text('Flux interrompu · reconnexion ($attempt/3)'),
          findsOneWidget,
        );
      }

      bed.service.emit(
        const PlaybackState(
          status: PlaybackStatus.failed,
          failure: PlayerFailure(PlayerFailureKind.network),
        ),
      );
      await tester.pump();
      expect(find.byType(VToast), findsNothing);
      expect(
        find.text('Connexion perdue. Vérifiez votre réseau ou réessayez.'),
        findsOneWidget,
      );

      final opens = bed.service.opens.length;
      await tester.tap(find.text('Réessayer'));
      await tester.pump();
      expect(bed.service.opens, hasLength(opens + 1));
      expect(bed.service.opens.last.url.toString(), testGroup[2].streamUrl);
      expect(
        find.text('Connexion perdue. Vérifiez votre réseau ou réessayez.'),
        findsNothing,
      );
    });

    testWidgets('en anglais', (tester) async {
      final bed = ScreenTestBed();
      await pumpLivePlayer(tester, bed, locale: const Locale('en'));
      bed.service.emit(
        const PlaybackState(
          status: PlaybackStatus.reconnecting,
          reconnectAttempt: 2,
        ),
      );
      await tester.pump();
      expect(
        find.text('Stream interrupted · reconnecting (2/3)'),
        findsOneWidget,
      );
      bed.service.emit(
        const PlaybackState(
          status: PlaybackStatus.failed,
          failure: PlayerFailure(PlayerFailureKind.network),
        ),
      );
      await tester.pump();
      expect(
        find.text('Connection lost. Check your network or try again.'),
        findsOneWidget,
      );
      expect(find.text('Try again'), findsOneWidget);
    });
  });
}
