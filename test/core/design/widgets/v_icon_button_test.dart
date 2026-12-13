import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/src/v_glass.dart';
import 'package:dastv/core/design/widgets/v_icon.dart';
import 'package:dastv/core/design/widgets/v_icon_button.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

void main() {
  group('VIconButton TV (T09, .v-tv .v-icon-btn)', () {
    testWidgets('68 px quelle que soit la taille ; blanc inversé et 1.1 au '
        'focus', (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      final button = find.byType(VIconButton);
      await tester.pumpWidget(
        verreHarness(
          formFactor: FormFactor.tv,
          VIconButton(
            icon: VIcons.search,
            semanticLabel: 'Rechercher',
            size: VIconButtonSize.small,
            focusNode: focus,
            onPressed: () {},
          ),
        ),
      );
      expect(
        tester.getSize(button),
        const Size.square(VerreMetrics.iconButtonSizeTv),
      );
      expect(
        backgroundsOf(tester, button),
        isNot(contains(VerreTheme.dark.colors.inverseBg)),
      );

      focus.requestFocus();
      await tester.pumpAndSettle();
      expect(
        backgroundsOf(tester, button),
        contains(VerreTheme.dark.colors.inverseBg),
      );
      expect(
        focusScaleOf(tester, button),
        closeTo(VerreMetrics.iconButtonFocusScale, 0.001),
      );
    });
  });

  const verre = VerreTheme.dark;
  final button = find.byType(VIconButton);

  Widget iconButton({
    VIconButtonVariant variant = VIconButtonVariant.glass,
    VIconButtonSize size = VIconButtonSize.regular,
    VoidCallback? onPressed,
  }) => VIconButton(
    icon: VIcons.search,
    semanticLabel: 'Rechercher',
    variant: variant,
    size: size,
    onPressed: onPressed,
  );

  group('VIconButton (T02, fiche Bouton icône)', () {
    testWidgets('tailles : 40, 46 et 52 px, ronds', (tester) async {
      final expected = {
        VIconButtonSize.small: 40.0,
        VIconButtonSize.regular: 46.0,
        VIconButtonSize.large: 52.0,
      };
      for (final MapEntry(key: size, value: px) in expected.entries) {
        await tester.pumpWidget(
          verreHarness(iconButton(size: size, onPressed: () {})),
        );
        expect(tester.getSize(button), Size.square(px), reason: '$size');
      }
    });

    testWidgets('variantes : verre, plein, inversé', (tester) async {
      await tester.pumpWidget(verreHarness(iconButton(onPressed: () {})));
      expect(
        find.descendant(of: button, matching: find.byType(VGlass)),
        findsOneWidget,
      );

      await tester.pumpWidget(
        verreHarness(
          iconButton(variant: VIconButtonVariant.solid, onPressed: () {}),
        ),
      );
      expect(find.byType(VGlass), findsNothing);
      expect(backgroundsOf(tester, button), contains(verre.colors.surface1));

      await tester.pumpWidget(
        verreHarness(
          iconButton(variant: VIconButtonVariant.primary, onPressed: () {}),
        ),
      );
      expect(backgroundsOf(tester, button), contains(verre.colors.inverseBg));
      expect(
        tester.widget<VIcon>(find.byType(VIcon)).color,
        verre.colors.inverseText,
      );
    });

    testWidgets('libellé lu par les lecteurs d\'écran et en infobulle', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(verreHarness(iconButton(onPressed: () {})));
      expect(
        semanticsOf(tester, button),
        matchesSemantics(
          label: 'Rechercher',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      expect(
        tester.widget<Tooltip>(find.byType(Tooltip)).message,
        'Rechercher',
      );
      semantics.dispose();
    });

    testWidgets('focus clavier : agrandi à 1.1 avec shadow-focus', (
      tester,
    ) async {
      var pressed = false;
      await tester.pumpWidget(
        verreHarness(iconButton(onPressed: () => pressed = true)),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(focusScaleOf(tester, button), closeTo(1.1, 0.001));
      expect(focusShadowsOf(tester, button), verre.shadows.focus);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(pressed, isTrue);
    });

    testWidgets('désactivé : opacité 40 %, sans action', (tester) async {
      await tester.pumpWidget(verreHarness(iconButton()));
      final opacity = tester.widget<Opacity>(
        find.descendant(of: button, matching: find.byType(Opacity)).first,
      );
      expect(opacity.opacity, 0.4);
    });
  });
}
