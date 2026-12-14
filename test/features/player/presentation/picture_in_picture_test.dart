import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_player_controls.dart';
import 'package:dastv/features/player/domain/picture_in_picture.dart';
import 'package:dastv/features/player/domain/player_service.dart';
import 'package:dastv/features/player/presentation/vod_player_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import '../../vod/vod_fakes.dart';
import 'live_player_fakes.dart';
import 'live_player_harness.dart';

void main() {
  setUpAll(loadInter);

  group('Vignette du lecteur direct (T10)', () {
    testWidgets('armée pendant la lecture, désarmée à la fermeture', (
      tester,
    ) async {
      final bed = ScreenTestBed();
      await pumpLivePlayer(tester, bed);
      expect(bed.pip.armed, isFalse);
      bed.service.emitStatus(PlaybackStatus.playing);
      await tester.pump();
      expect(bed.pip.armed, isTrue);

      await tester.pumpWidget(const SizedBox());
      expect(bed.pip.armed, isFalse);
    });

    testWidgets('pas de vignette sur TV', (tester) async {
      final bed = ScreenTestBed();
      await pumpLivePlayer(tester, bed, formFactor: FormFactor.tv);
      bed.service.emitStatus(PlaybackStatus.playing);
      await tester.pump();
      expect(bed.pip.autoEnter, isEmpty);
    });

    testWidgets('dans la vignette, la vidéo seule ; les commandes '
        'reviennent à la sortie', (tester) async {
      final bed = ScreenTestBed();
      await pumpLivePlayer(tester, bed);
      bed.service.emitStatus(PlaybackStatus.playing);
      await tester.pump();
      expect(find.byType(VPlayerControls), findsOneWidget);

      bed.pip.emit(PictureInPictureEvent.entered);
      await tester.pump();
      expect(find.byType(VPlayerControls), findsNothing);
      expect(find.text('Canal Nord'), findsNothing);

      bed.pip.emit(PictureInPictureEvent.exited);
      await tester.pump();
      expect(find.byType(VPlayerControls), findsOneWidget);
      expect(bed.service.state.status, PlaybackStatus.playing);
    });

    testWidgets('vignette fermée : la lecture s\'arrête, le lecteur se '
        'ferme', (tester) async {
      final bed = ScreenTestBed();
      var closes = 0;
      await pumpLivePlayer(tester, bed, onClose: () => closes++);
      bed.pip.emit(PictureInPictureEvent.entered);
      await tester.pump();

      bed.pip.emit(PictureInPictureEvent.dismissed);
      await tester.pump();
      await tester.pump();
      expect(closes, 1);
      expect(bed.service.state.status, PlaybackStatus.idle);
    });
  });

  group('Vignette du lecteur des films (T10)', () {
    Future<ScreenTestBed> pumpVod(WidgetTester tester) async {
      final bed = ScreenTestBed();
      bed.vod.movies = [testMovie(1, 'Le Dernier Phare')];
      setSurface(tester, const Size(844, 390));
      await tester.pumpWidget(
        ProviderScope(
          overrides: bed.overrides,
          child: verreHarness(
            VodPlayerScreen(movieId: 1, onClose: () {}),
            formFactor: FormFactor.mobile,
            center: false,
          ),
        ),
      );
      for (var i = 0; i < 4; i++) {
        await tester.pump();
      }
      return bed;
    }

    testWidgets('armée pendant la lecture, désarmée en pause', (tester) async {
      final bed = await pumpVod(tester);
      bed.service.emitStatus(PlaybackStatus.playing);
      await tester.pump();
      expect(bed.pip.armed, isTrue);

      bed.service.emitStatus(PlaybackStatus.paused);
      await tester.pump();
      expect(bed.pip.armed, isFalse);
    });

    testWidgets('vignette fermée : pause, la position est gardée', (
      tester,
    ) async {
      final bed = await pumpVod(tester);
      bed.service.emitStatus(PlaybackStatus.playing);
      await tester.pump();
      bed.pip.emit(PictureInPictureEvent.entered);
      await tester.pump();
      expect(find.byType(VPlayerControls), findsNothing);

      bed.pip.emit(PictureInPictureEvent.dismissed);
      await tester.pump();
      await tester.pump();
      expect(bed.service.pauses, 1);
      expect(find.byType(VPlayerControls), findsOneWidget);
    });
  });
}
