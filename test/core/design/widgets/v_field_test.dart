import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/v_field.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

BoxDecoration _inputBox(WidgetTester tester) =>
    tester.widget<AnimatedContainer>(find.byType(AnimatedContainer)).decoration!
        as BoxDecoration;

void main() {
  group('VField TV (T09, .v-tv .v-field)', () {
    testWidgets('saisie de 76 px ; au focus, liseré text-primary et halo '
        'blanc de 4 px', (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        verreHarness(
          formFactor: FormFactor.tv,
          SizedBox(
            width: 600,
            child: VField(label: 'Adresse', focusNode: focus),
          ),
        ),
      );
      final input = find.descendant(
        of: find.byType(VField),
        matching: find.byType(AnimatedContainer),
      );
      expect(tester.getSize(input).height, VerreMetrics.fieldInputHeightTv);

      focus.requestFocus();
      await tester.pumpAndSettle();
      final decoration =
          tester.widget<AnimatedContainer>(input).decoration! as BoxDecoration;
      expect(
        (decoration.border! as Border).top.color,
        VerreTheme.dark.colors.textPrimary,
      );
      expect(decoration.boxShadow, [
        const BoxShadow(
          color: VerreMetrics.fieldFocusRingColorTv,
          spreadRadius: VerreMetrics.fieldFocusRingWidthTv,
        ),
      ]);
    });
  });

  const colors = VerreTheme.dark;

  group('VField (US01, fiche Champ)', () {
    testWidgets('libellé, aide, saisie', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        verreHarness(
          SizedBox(
            width: 400,
            child: VField(
              label: 'URL de la playlist',
              hint: 'Aide',
              placeholder: 'https://',
              controller: controller,
            ),
          ),
        ),
      );
      expect(find.text('URL de la playlist'), findsOneWidget);
      expect(find.text('Aide'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'http://h.example.test');
      expect(controller.text, 'http://h.example.test');
    });

    testWidgets('focus : liseré et halo accent', (tester) async {
      await tester.pumpWidget(
        verreHarness(const SizedBox(width: 400, child: VField(label: 'Nom'))),
      );
      expect(
        (_inputBox(tester).border! as Border).top.color,
        colors.colors.surface1,
      );

      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      final box = _inputBox(tester);
      expect((box.border! as Border).top.color, colors.colors.accent);
      expect(box.boxShadow, isNotEmpty);
    });

    testWidgets('erreur : liseré et message danger à la place de l\'aide', (
      tester,
    ) async {
      await tester.pumpWidget(
        verreHarness(
          const SizedBox(
            width: 400,
            child: VField(label: 'URL', hint: 'Aide', error: 'Erreur claire.'),
          ),
        ),
      );
      expect(find.text('Aide'), findsNothing);
      final message = tester.widget<Text>(find.text('Erreur claire.'));
      expect(message.style!.color, colors.colors.danger);
      expect(
        (_inputBox(tester).border! as Border).top.color,
        colors.colors.danger,
      );
    });

    testWidgets('le libellé nomme le champ pour les lecteurs d\'écran', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        verreHarness(const SizedBox(width: 400, child: VField(label: 'Nom'))),
      );
      expect(
        tester.getSemantics(find.byType(TextField)),
        matchesSemantics(
          label: 'Nom',
          isTextField: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      semantics.dispose();
    });
  });
}
