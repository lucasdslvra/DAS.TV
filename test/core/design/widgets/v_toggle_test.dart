import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/v_toggle.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

/// Interrupteur avec son état, pour les tests.
class _Toggle extends StatefulWidget {
  const _Toggle({this.enabled = true});

  final bool enabled;

  @override
  State<_Toggle> createState() => _ToggleState();
}

class _ToggleState extends State<_Toggle> {
  bool value = false;

  @override
  Widget build(BuildContext context) => VToggle(
    value: value,
    onChanged: widget.enabled ? (v) => setState(() => value = v) : null,
    semanticLabel: 'Source Maison active',
  );
}

void main() {
  group('VToggle TV (T09, .v-tv .v-toggle)', () {
    testWidgets('68 × 40 px, curseur de 36 px', (tester) async {
      await tester.pumpWidget(
        verreHarness(
          formFactor: FormFactor.tv,
          VToggle(value: true, onChanged: (_) {}, semanticLabel: 'Active'),
        ),
      );
      expect(
        tester.getSize(find.byType(VToggle)),
        const Size(VerreMetrics.toggleWidthTv, VerreMetrics.toggleHeightTv),
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Container &&
              widget.constraints ==
                  BoxConstraints.tight(
                    const Size.square(VerreMetrics.toggleThumbSizeTv),
                  ),
        ),
        findsOneWidget,
      );
    });
  });

  setUpAll(loadInter);

  bool valueOf(WidgetTester tester) =>
      tester.widget<VToggle>(find.byType(VToggle)).value;

  group('VToggle (US11, fiche Interrupteur)', () {
    testWidgets('51 × 31 px, piste surface-2 puis accent', (tester) async {
      await tester.pumpWidget(verreHarness(const _Toggle()));
      final theme = VerreTheme.dark;
      expect(tester.getSize(find.byType(VToggle)), const Size(51, 31));
      expect(backgroundsOf(tester, find.byType(VToggle)), [
        theme.colors.surface2,
        theme.colors.onMedia,
      ]);
      await tester.tap(find.byType(VToggle));
      await tester.pumpAndSettle();
      expect(valueOf(tester), isTrue);
      expect(
        backgroundsOf(tester, find.byType(VToggle)).first,
        theme.colors.accent,
      );
      // Le curseur de 27 px a glissé de 20 px.
      final track = tester.getRect(find.byType(VToggle));
      final thumb = tester.getRect(
        find.descendant(
          of: find.byType(VToggle),
          matching: find.byWidgetPredicate(
            (w) =>
                w is Container &&
                w.decoration is BoxDecoration &&
                (w.decoration! as BoxDecoration).shape == BoxShape.circle,
          ),
        ),
      );
      expect(thumb.size, const Size(27, 27));
      expect(thumb.left - track.left, 22);
    });

    testWidgets('libellé et état pour les lecteurs d\'écran', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(verreHarness(const _Toggle()));
      final node = semanticsOf(tester, find.byType(VToggle));
      expect(
        node,
        matchesSemantics(
          label: 'Source Maison active',
          hasToggledState: true,
          isToggled: false,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('au clavier : Tab puis Espace ou Entrée', (tester) async {
      await tester.pumpWidget(
        verreHarness(const _Toggle(), formFactor: FormFactor.desktop),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(focusScaleOf(tester, find.byType(VToggle)), closeTo(1.05, 0.001));
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(valueOf(tester), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(valueOf(tester), isFalse);
    });

    testWidgets('désactivé : ne bascule pas', (tester) async {
      await tester.pumpWidget(verreHarness(const _Toggle(enabled: false)));
      await tester.tap(find.byType(VToggle));
      await tester.pump();
      expect(valueOf(tester), isFalse);
    });
  });
}
