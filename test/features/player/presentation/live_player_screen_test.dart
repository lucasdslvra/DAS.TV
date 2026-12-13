import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/widgets/v_badge.dart';
import 'package:dastv/core/design/widgets/v_player_controls.dart';
import 'package:dastv/features/player/domain/player_service.dart';
import 'package:dastv/features/player/presentation/live_player_controller.dart';
import 'package:dastv/features/player/presentation/live_player_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import 'live_player_fakes.dart';
import 'live_player_harness.dart';

void main() {
  setUpAll(loadInter);

  String current(ProviderContainer container) =>
      container.read(livePlayerProvider).channel!.name;

  bool controlsVisible(WidgetTester tester) =>
      tester.widget<VPlayerControls>(find.byType(VPlayerControls)).visible;

  group('Lecteur direct (maquettes MO-11 et PC-11)', () {
    testWidgets('chaîne, groupe, badge DIRECT et chaînes voisines', (
      tester,
    ) async {
      await pumpLivePlayer(tester, ScreenTestBed(), index: 1);
      expect(find.text('Atlas Info'), findsOneWidget);
      expect(find.text('Info'), findsOneWidget);
      expect(find.text('DIRECT'), findsOneWidget);
      expect(tester.widget<VBadge>(find.byType(VBadge)).tone, VBadgeTone.live);
      expect(find.text('Chaîne précédente'), findsOneWidget);
      expect(find.text('Canal Nord'), findsOneWidget);
      expect(find.text('Chaîne suivante'), findsOneWidget);
      expect(find.text('Horizon Sport'), findsOneWidget);
    });

    testWidgets('une seule chaîne : pas de boutons de zapping', (tester) async {
      await pumpLivePlayer(
        tester,
        ScreenTestBed(),
        channels: [testGroup.first],
      );
      expect(find.text('Chaîne suivante'), findsNothing);
    });

    testWidgets('mobile : paysage forcé à l\'ouverture, rendu à la sortie', (
      tester,
    ) async {
      final bed = ScreenTestBed();
      await pumpLivePlayer(tester, bed);
      expect(bed.screenMode.calls, [true]);
      await tester.pumpWidget(const SizedBox());
      expect(bed.screenMode.calls, [true, false]);
    });

    testWidgets('fermer le lecteur', (tester) async {
      var closes = 0;
      await pumpLivePlayer(tester, ScreenTestBed(), onClose: () => closes++);
      await tester.tap(find.bySemanticsLabel('Fermer le lecteur'));
      expect(closes, 1);
    });

    testWidgets('pause et reprise', (tester) async {
      final bed = ScreenTestBed();
      await pumpLivePlayer(tester, bed);
      bed.service.emitStatus(PlaybackStatus.playing);
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Pause'));
      await tester.pump();
      expect(bed.service.pauses, 1);
      await tester.tap(find.bySemanticsLabel('Lecture'));
      await tester.pump();
      expect(bed.service.plays, 1);
    });

    testWidgets('format non pris en charge : message clair, sans '
        '« Réessayer »', (tester) async {
      final bed = ScreenTestBed();
      await pumpLivePlayer(tester, bed);
      bed.service.emit(
        const PlaybackState(
          status: PlaybackStatus.failed,
          failure: PlayerFailure(PlayerFailureKind.unsupported),
        ),
      );
      await tester.pump();
      expect(
        find.text('Ce format de flux n\'est pas pris en charge.'),
        findsOneWidget,
      );
      expect(find.text('Réessayer'), findsNothing);
      // Le zapping reste possible.
      expect(find.text('Chaîne suivante'), findsOneWidget);
    });
  });

  group('Zapping à l\'écran (US02)', () {
    testWidgets('mobile : glisser ne zappe pas (décision du 06/12/2026)', (
      tester,
    ) async {
      final bed = ScreenTestBed();
      final container = await pumpLivePlayer(tester, bed, index: 1);
      await tester.drag(find.byType(VPlayerControls), const Offset(0, -120));
      await tester.pump();
      await tester.fling(
        find.byType(VPlayerControls),
        const Offset(0, 200),
        1500,
      );
      await tester.pump();
      expect(current(container), 'Atlas Info');
      expect(bed.service.opens, hasLength(1));
    });

    testWidgets('boutons de zapping', (tester) async {
      final container = await pumpLivePlayer(tester, ScreenTestBed());
      await tester.tap(find.text('Chaîne précédente'));
      await tester.pump();
      expect(current(container), 'Méridien');
      await tester.tap(find.text('Chaîne suivante'));
      await tester.pump();
      expect(current(container), 'Canal Nord');
    });

    testWidgets('PC : ↑ précédente, ↓ suivante, Espace pause, Échap ferme', (
      tester,
    ) async {
      var closes = 0;
      final bed = ScreenTestBed();
      final container = await pumpLivePlayer(
        tester,
        bed,
        formFactor: FormFactor.desktop,
        onClose: () => closes++,
      );
      expect(find.text('Chaîne précédente · ↑'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(current(container), 'Atlas Info');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(current(container), 'Méridien');

      bed.service.emitStatus(PlaybackStatus.playing);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(bed.service.pauses, 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      expect(closes, 1);
    });

    testWidgets('télécommande : chaîne +/−, lecture/pause (T09)', (
      tester,
    ) async {
      final bed = ScreenTestBed();
      final container = await pumpLivePlayer(
        tester,
        bed,
        formFactor: FormFactor.tv,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.channelDown);
      await tester.pump();
      expect(current(container), 'Atlas Info');
      await tester.sendKeyEvent(LogicalKeyboardKey.channelUp);
      await tester.pump();
      expect(current(container), 'Canal Nord');

      bed.service.emitStatus(PlaybackStatus.playing);
      await tester.sendKeyEvent(LogicalKeyboardKey.mediaPlayPause);
      await tester.pump();
      expect(bed.service.pauses, 1);
    });

    testWidgets('Retour ferme le panneau d\'options, puis le lecteur (T09)', (
      tester,
    ) async {
      final bed = ScreenTestBed();
      await pumpLivePlayer(tester, bed, formFactor: FormFactor.desktop);
      await tester.tap(find.bySemanticsLabel('Audio et sous-titres'));
      await tester.pump();
      expect(find.text('Audio'), findsOneWidget);
      PopScope<Object?> popScope() => tester.widget<PopScope<Object?>>(
        find
            .descendant(
              of: find.byType(LivePlayerScreen),
              matching: find.byWidgetPredicate((w) => w is PopScope),
            )
            .first,
      );
      expect(popScope().canPop, isFalse);
      popScope().onPopInvokedWithResult?.call(false, null);
      await tester.pump();
      expect(find.text('Audio'), findsNothing);
      expect(popScope().canPop, isTrue);
    });
  });

  group('Commandes (fiche Commandes du lecteur)', () {
    testWidgets('masquées après 4 s de lecture sans interaction, '
        'rendues au tap', (tester) async {
      final bed = ScreenTestBed();
      await pumpLivePlayer(tester, bed);
      bed.service.emitStatus(PlaybackStatus.playing);
      await tester.pump();
      expect(controlsVisible(tester), isTrue);
      await tester.pump(VerreMetrics.playerControlsTimeout);
      expect(controlsVisible(tester), isFalse);
      await tester.tapAt(const Offset(422, 195));
      await tester.pump();
      expect(controlsVisible(tester), isTrue);
    });

    testWidgets('restent affichées en pause ou après un échec', (tester) async {
      final bed = ScreenTestBed();
      await pumpLivePlayer(tester, bed);
      bed.service.emitStatus(PlaybackStatus.paused);
      await tester.pump(const Duration(seconds: 10));
      expect(controlsVisible(tester), isTrue);
    });

    testWidgets('PC : le zapping au clavier reste possible commandes '
        'masquées', (tester) async {
      final bed = ScreenTestBed();
      final container = await pumpLivePlayer(
        tester,
        bed,
        formFactor: FormFactor.desktop,
      );
      bed.service.emitStatus(PlaybackStatus.playing);
      await tester.pump(VerreMetrics.playerControlsTimeout);
      expect(controlsVisible(tester), isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(current(container), 'Atlas Info');
    });

    testWidgets('mobile : commandes masquées, un tap les rend pour zapper', (
      tester,
    ) async {
      final bed = ScreenTestBed();
      final container = await pumpLivePlayer(tester, bed);
      bed.service.emitStatus(PlaybackStatus.playing);
      await tester.pump(VerreMetrics.playerControlsTimeout);
      expect(controlsVisible(tester), isFalse);
      await tester.tap(find.byType(VPlayerControls));
      await tester.pump();
      expect(controlsVisible(tester), isTrue);
      await tester.tap(find.text('Chaîne suivante'));
      await tester.pump();
      expect(current(container), 'Atlas Info');
    });

    testWidgets('PC : couper le son, plein écran de la fenêtre', (
      tester,
    ) async {
      final bed = ScreenTestBed();
      await pumpLivePlayer(tester, bed, formFactor: FormFactor.desktop);
      await tester.tap(find.bySemanticsLabel('Couper le son'));
      await tester.pump();
      expect(bed.service.muted, isTrue);
      expect(find.bySemanticsLabel('Rétablir le son'), findsOneWidget);

      expect(bed.screenMode.calls, [true]);
      await tester.tap(find.bySemanticsLabel('Quitter le plein écran'));
      await tester.pump();
      expect(bed.screenMode.calls, [true, false]);
      await tester.tap(find.bySemanticsLabel('Plein écran'));
      await tester.pump();
      expect(bed.screenMode.calls, [true, false, true]);
    });

    testWidgets('boutons icône avec libellé (accessibilité)', (tester) async {
      await pumpLivePlayer(tester, ScreenTestBed());
      for (final label in [
        'Fermer le lecteur',
        'Audio et sous-titres',
        // Ouverture en cours : le bouton principal met en pause.
        'Pause',
      ]) {
        expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
      }
    });

    for (final formFactor in [FormFactor.mobile, FormFactor.desktop]) {
      testWidgets('cœur dans le transport : ajouter puis retirer des favoris '
          '(US03, ${formFactor.name})', (tester) async {
        final bed = ScreenTestBed();
        await pumpLivePlayer(tester, bed, formFactor: formFactor, index: 1);
        await tester.tap(find.bySemanticsLabel('Ajouter aux favoris'));
        await tester.pump();
        await tester.pump();
        expect(bed.favorites.keys, [testGroup[1].key]);
        await tester.tap(find.bySemanticsLabel('Retirer des favoris'));
        await tester.pump();
        await tester.pump();
        expect(bed.favorites.keys, isEmpty);
        expect(find.bySemanticsLabel('Ajouter aux favoris'), findsOneWidget);
      });
    }

    for (final formFactor in [FormFactor.mobile, FormFactor.desktop]) {
      testWidgets('texte à 200 % sans débordement (${formFactor.name})', (
        tester,
      ) async {
        final bed = ScreenTestBed();
        await pumpLivePlayer(tester, bed, formFactor: formFactor, textScale: 2);
        bed.service.emit(
          const PlaybackState(
            status: PlaybackStatus.reconnecting,
            reconnectAttempt: 2,
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
      });
    }
  });
}
