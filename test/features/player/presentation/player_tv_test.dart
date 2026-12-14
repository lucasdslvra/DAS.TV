import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/widgets/v_channel_row.dart';
import 'package:dastv/core/design/widgets/v_icon_button.dart';
import 'package:dastv/core/design/widgets/v_player_controls.dart';
import 'package:dastv/core/design/widgets/v_tv_channel_panel.dart';
import 'package:dastv/features/player/domain/player_service.dart';
import 'package:dastv/features/player/presentation/live_player_controller.dart';
import 'package:dastv/features/player/presentation/live_player_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/tv_app_harness.dart' show focusedLeaf;
import '../../../core/design/verre_harness.dart';
import 'live_player_fakes.dart';
import 'live_player_harness.dart';

String _current(ProviderContainer container) =>
    container.read(livePlayerProvider).channel!.name;

VPlayerControls _controls(WidgetTester tester) =>
    tester.widget<VPlayerControls>(find.byType(VPlayerControls));

/// Libellé du bouton icône focalisé.
String? _focusedButton() => focusedLeaf()?.context
    ?.findAncestorWidgetOfExactType<VIconButton>()
    ?.semanticLabel;

PopScope<Object?> _popScope(WidgetTester tester) =>
    tester.widget<PopScope<Object?>>(
      find
          .descendant(
            of: find.byType(LivePlayerScreen),
            matching: find.byWidgetPredicate((w) => w is PopScope),
          )
          .first,
    );

void main() {
  setUpAll(loadInter);

  group('Lecteur direct TV (TV-11)', () {
    testWidgets('OK montre le bandeau ; ←/→ parcourent ses boutons ; '
        '↑/↓ zappent toujours', (tester) async {
      final bed = ScreenTestBed();
      final container = await pumpLivePlayer(
        tester,
        bed,
        formFactor: FormFactor.tv,
      );
      bed.service.emitStatus(PlaybackStatus.playing);
      // Le bandeau s'efface après 4 s.
      await tester.pump(const Duration(seconds: 5));
      expect(_controls(tester).visible, isFalse);
      // Ni fermeture ni zapping à l'écran : Retour et ↑/↓ s'en chargent.
      expect(find.bySemanticsLabel('Fermer le lecteur'), findsNothing);
      expect(find.text('Chaîne suivante · ↓'), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pump();
      await tester.pump();
      expect(_controls(tester).visible, isTrue);
      expect(_controls(tester).minimal, isFalse);
      expect(_focusedButton(), 'Audio et sous-titres');

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(_focusedButton(), 'Guide');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(_focusedButton(), contains('favoris'));

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_current(container), 'Atlas Info');
      // Bandeau ouvert : il reste complet, le focus ne bouge pas.
      expect(_controls(tester).minimal, isFalse);
      expect(_focusedButton(), contains('favoris'));
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('→ ouvre aussi le bandeau ; pas de bouton Pause sur TV', (
      tester,
    ) async {
      final bed = ScreenTestBed();
      await pumpLivePlayer(tester, bed, formFactor: FormFactor.tv);
      bed.service.emitStatus(PlaybackStatus.playing);
      await tester.pump(const Duration(seconds: 5));
      expect(_controls(tester).visible, isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      await tester.pump();
      expect(_controls(tester).visible, isTrue);
      expect(_focusedButton(), 'Audio et sous-titres');
      expect(_controls(tester).primaryAction, isNull);
      expect(find.bySemanticsLabel('Pause'), findsNothing);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('↑/↓ zappent avec un bandeau minimal de 3 s', (tester) async {
      final bed = ScreenTestBed();
      final container = await pumpLivePlayer(
        tester,
        bed,
        formFactor: FormFactor.tv,
      );
      bed.service.emitStatus(PlaybackStatus.playing);
      await tester.pump(const Duration(seconds: 5));

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_current(container), 'Atlas Info');
      expect(_controls(tester).visible, isTrue);
      expect(_controls(tester).minimal, isTrue);
      expect(find.text('Atlas Info'), findsWidgets);

      bed.service.emitStatus(PlaybackStatus.playing);
      await tester.pump(VerreMetrics.tvZapBannerDuration);
      expect(_controls(tester).visible, isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(_current(container), 'Canal Nord');
      await tester.pump(VerreMetrics.tvZapBannerDuration);
    });

    testWidgets('← ouvre la liste des chaînes ; OK lance la chaîne ; '
        'Retour ferme la liste, puis le lecteur', (tester) async {
      final bed = ScreenTestBed();
      final container = await pumpLivePlayer(
        tester,
        bed,
        formFactor: FormFactor.tv,
        index: 1,
      );
      bed.service.emitStatus(PlaybackStatus.playing);
      await tester.pump(const Duration(seconds: 5));

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      await tester.pump();
      expect(find.byType(VTvChannelPanel), findsOneWidget);
      expect(find.text('OK : regarder · → : fermer la liste'), findsOneWidget);
      // La chaîne lancée a le focus ; le transport passe à droite.
      VChannelRow focusedRow() =>
          focusedLeaf()!.context!.findAncestorWidgetOfExactType<VChannelRow>()!;
      expect(focusedRow().name, 'Atlas Info');
      expect(focusedRow().playing, isTrue);
      expect(
        _controls(tester).transportStart,
        VerreMetrics.tvChannelListTransportStart,
      );

      // Retour ferme la liste, pas le lecteur.
      expect(_popScope(tester).canPop, isFalse);
      _popScope(tester).onPopInvokedWithResult?.call(false, null);
      await tester.pump();
      expect(find.byType(VTvChannelPanel), findsNothing);
      expect(_popScope(tester).canPop, isTrue);

      // ↓ dans la liste descend d'une chaîne sans zapper ; OK la lance.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_current(container), 'Atlas Info');
      expect(focusedRow().name, 'Horizon Sport');
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pump();
      expect(_current(container), 'Horizon Sport');
      expect(find.byType(VTvChannelPanel), findsNothing);
      expect(_controls(tester).minimal, isTrue);

      // → ferme aussi la liste.
      await tester.pump(VerreMetrics.tvZapBannerDuration);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(find.byType(VTvChannelPanel), findsNothing);
      await tester.pump(const Duration(seconds: 5));
    });
  });
}
