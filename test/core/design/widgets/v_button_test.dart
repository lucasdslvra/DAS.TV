import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/src/v_glass.dart';
import 'package:dastv/core/design/widgets/v_button.dart';
import 'package:dastv/core/design/widgets/v_icon.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

void main() {
  group('VButton TV (T09, .v-tv .v-btn)', () {
    testWidgets('68 px (56 en petit), texte de 26 px ; verre inversé au '
        'focus', (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      const regular = Key('regular');
      const small = Key('small');
      await tester.pumpWidget(
        verreHarness(
          formFactor: FormFactor.tv,
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              VButton(
                key: regular,
                label: 'Regarder',
                variant: VButtonVariant.glass,
                focusNode: focus,
                onPressed: () {},
              ),
              VButton(
                key: small,
                label: 'Infos',
                size: VButtonSize.small,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );
      expect(
        tester.getSize(find.byKey(regular)).height,
        VerreMetrics.buttonHeightTv,
      );
      expect(
        tester.getSize(find.byKey(small)).height,
        VerreMetrics.buttonHeightSmTv,
      );
      final label = tester.widget<RichText>(
        find.descendant(
          of: find.byKey(regular),
          matching: find.byType(RichText),
        ),
      );
      expect(label.text.style!.fontSize, VerreMetrics.buttonFontSizeTv);
      expect(
        backgroundsOf(tester, find.byKey(regular)),
        isNot(contains(VerreTheme.dark.colors.inverseBg)),
      );

      focus.requestFocus();
      await tester.pumpAndSettle();
      expect(
        backgroundsOf(tester, find.byKey(regular)),
        contains(VerreTheme.dark.colors.inverseBg),
      );
      final focused = tester.widget<RichText>(
        find.descendant(
          of: find.byKey(regular),
          matching: find.byType(RichText),
        ),
      );
      expect(focused.text.style!.color, VerreTheme.dark.colors.inverseText);
      expect(
        focusScaleOf(tester, find.byKey(regular)),
        closeTo(VerreMetrics.tvFocusScale, 0.001),
      );
    });
  });

  const colors = VerreTheme.dark;
  final button = find.byType(VButton);

  group('VButton (T02, fiche Bouton)', () {
    testWidgets('variantes : couleurs de fond et de texte', (tester) async {
      final expected = {
        VButtonVariant.primary: (
          colors.colors.inverseBg,
          colors.colors.inverseText,
        ),
        VButtonVariant.plain: (
          colors.colors.surface1,
          colors.colors.textPrimary,
        ),
        VButtonVariant.danger: (colors.colors.surface1, colors.colors.danger),
      };
      for (final MapEntry(key: variant, value: (bg, fg)) in expected.entries) {
        await tester.pumpWidget(
          verreHarness(
            VButton(label: 'Regarder', variant: variant, onPressed: () {}),
          ),
        );
        expect(backgroundsOf(tester, button), contains(bg), reason: '$variant');
        final text = tester.widget<RichText>(
          find.descendant(of: button, matching: find.byType(RichText)),
        );
        expect(text.text.style!.color, fg, reason: '$variant');
      }
    });

    testWidgets('verre : panneau VGlass flouté', (tester) async {
      await tester.pumpWidget(
        verreHarness(
          VButton(
            label: 'Depuis le début',
            variant: VButtonVariant.glass,
            onPressed: () {},
          ),
        ),
      );
      expect(
        find.descendant(of: button, matching: find.byType(VGlass)),
        findsOneWidget,
      );
      expect(find.byType(BackdropFilter), findsOneWidget);
    });

    testWidgets('lien : sans fond, texte accent, hauteur libre', (
      tester,
    ) async {
      await tester.pumpWidget(
        verreHarness(
          VButton(
            label: 'Utiliser un compte Xtream',
            variant: VButtonVariant.link,
            onPressed: () {},
          ),
        ),
      );
      expect(backgroundsOf(tester, button), isEmpty);
      final text = tester.widget<RichText>(
        find.descendant(of: button, matching: find.byType(RichText)),
      );
      expect(text.text.style!.color, colors.colors.accent);
      expect(tester.getSize(button).height, lessThan(52));
    });

    testWidgets('tailles : 52 px, 40 px et pleine largeur', (tester) async {
      await tester.pumpWidget(
        verreHarness(VButton(label: 'Regarder', onPressed: () {})),
      );
      expect(tester.getSize(button).height, 52);

      await tester.pumpWidget(
        verreHarness(
          VButton(label: 'Annuler', size: VButtonSize.small, onPressed: () {}),
        ),
      );
      expect(tester.getSize(button).height, 40);

      await tester.pumpWidget(
        verreHarness(
          SizedBox(
            width: 300,
            child: VButton(label: 'Ajouter', block: true, onPressed: () {}),
          ),
        ),
      );
      expect(tester.getSize(button).width, 300);
    });

    testWidgets('icône optionnelle avant le libellé', (tester) async {
      await tester.pumpWidget(
        verreHarness(
          VButton(label: 'Regarder', icon: VIcons.play, onPressed: () {}),
        ),
      );
      final icon = find.byType(VIcon);
      expect(icon, findsOneWidget);
      expect(
        tester.getCenter(icon).dx,
        lessThan(tester.getCenter(find.text('Regarder')).dx),
      );
    });

    testWidgets('désactivé : opacité 40 %, ni tap ni focus', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        verreHarness(const VButton(label: 'Désactivé', onPressed: null)),
      );
      final opacity = tester.widget<Opacity>(
        find.descendant(of: button, matching: find.byType(Opacity)).first,
      );
      expect(opacity.opacity, 0.4);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusScaleOf(tester, button), 1);
      expect(
        semanticsOf(tester, button),
        matchesSemantics(
          isButton: true,
          hasEnabledState: true,
          label: 'Désactivé',
        ),
      );
      semantics.dispose();
    });

    testWidgets('tap, Entrée et Espace déclenchent l\'action', (tester) async {
      var count = 0;
      await tester.pumpWidget(
        verreHarness(VButton(label: 'Regarder', onPressed: () => count++)),
      );
      await tester.tap(button);
      expect(count, 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(count, 3);
    });

    testWidgets('focus clavier : focus-scale et shadow-focus', (tester) async {
      await tester.pumpWidget(
        verreHarness(VButton(label: 'Regarder', onPressed: () {})),
      );
      expect(focusScaleOf(tester, button), 1);
      expect(focusShadowsOf(tester, button), isEmpty);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(focusScaleOf(tester, button), closeTo(1.05, 0.001));
      expect(focusShadowsOf(tester, button), colors.shadows.focus);
    });

    testWidgets('survol à la souris (PC) : même effet', (tester) async {
      // Sur PC, Flutter est en mode de surbrillance « traditionnel ».
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await tester.pumpWidget(
        verreHarness(VButton(label: 'Regarder', onPressed: () {})),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(button));
      await tester.pumpAndSettle();
      expect(focusScaleOf(tester, button), closeTo(1.05, 0.001));
    });

    testWidgets('tactile : aucun effet de focus', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        verreHarness(
          VButton(label: 'Regarder', focusNode: node, onPressed: () {}),
        ),
      );
      await tester.tap(button);
      node.requestFocus();
      await tester.pumpAndSettle();
      expect(node.hasFocus, isTrue);
      expect(focusScaleOf(tester, button), 1);
    });
  });
}
