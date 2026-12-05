import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/v_focusable.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

void main() {
  final focusable = find.byType(VFocusable);
  final states = <VFocusState>[];

  Widget box({VoidCallback? onPressed, FocusNode? node}) => VFocusable(
    onPressed: onPressed,
    focusNode: node,
    borderRadius: BorderRadius.circular(16),
    builder: (context, state) {
      states.add(state);
      return const SizedBox(width: 100, height: 50);
    },
  );

  setUp(states.clear);

  group('VFocusable (T02, socle de la fiche Focus TV)', () {
    testWidgets('TV : le focus est toujours visible, agrandi à 1.08', (
      tester,
    ) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        verreHarness(
          box(onPressed: () {}, node: node),
          formFactor: FormFactor.tv,
        ),
      );
      // Même en mode tactile (pas de clavier), le focus TV se voit.
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      node.requestFocus();
      await tester.pumpAndSettle();
      expect(focusScaleOf(tester, focusable), closeTo(1.08, 0.001));
      expect(focusShadowsOf(tester, focusable), VerreTheme.dark.shadows.focus);
      expect(states.last.tv, isTrue);
      expect(states.last.highlighted, isTrue);
    });

    testWidgets('PC : agrandi à focus-scale (1.05)', (tester) async {
      await tester.pumpWidget(
        verreHarness(box(onPressed: () {}), formFactor: FormFactor.desktop),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(focusScaleOf(tester, focusable), closeTo(1.05, 0.001));
      expect(states.last.tv, isFalse);
    });

    testWidgets('l\'animation dure duration-focus', (tester) async {
      await tester.pumpWidget(verreHarness(box(onPressed: () {})));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final halfway = focusScaleOf(tester, focusable);
      expect(halfway, greaterThan(1));
      expect(halfway, lessThan(1.05));
      await tester.pump(const Duration(milliseconds: 100));
      expect(focusScaleOf(tester, focusable), closeTo(1.05, 0.001));
    });

    testWidgets('OK de la télécommande (select) active l\'élément', (
      tester,
    ) async {
      var count = 0;
      await tester.pumpWidget(verreHarness(box(onPressed: () => count++)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(count, 2);
    });

    testWidgets('désactivé : ne prend pas le focus', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(verreHarness(box(node: node)));
      node.requestFocus();
      await tester.pump();
      expect(node.hasFocus, isFalse);
    });

    testWidgets('VFocusPreview force l\'état focalisé (galerie)', (
      tester,
    ) async {
      await tester.pumpWidget(
        verreHarness(VFocusPreview(child: box(onPressed: () {}))),
      );
      await tester.pumpAndSettle();
      expect(states.last.highlighted, isTrue);
      expect(focusScaleOf(tester, focusable), closeTo(1.05, 0.001));
    });
  });

  group('Entrée et double-clic distincts (US02)', () {
    testWidgets('onSubmitted prend Entrée, Espace reste à onPressed', (
      tester,
    ) async {
      final calls = <String>[];
      await tester.pumpWidget(
        verreHarness(
          VFocusable(
            onPressed: () => calls.add('clic'),
            onSubmitted: () => calls.add('entrée'),
            borderRadius: BorderRadius.zero,
            autofocus: true,
            builder: (context, state) => const SizedBox.square(dimension: 40),
          ),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(calls, ['entrée', 'clic']);
    });

    testWidgets('sans onSubmitted, Entrée active onPressed', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        verreHarness(
          VFocusable(
            onPressed: () => presses++,
            borderRadius: BorderRadius.zero,
            autofocus: true,
            builder: (context, state) => const SizedBox.square(dimension: 40),
          ),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(presses, 1);
    });

    testWidgets('double-clic', (tester) async {
      final calls = <String>[];
      await tester.pumpWidget(
        verreHarness(
          VFocusable(
            onPressed: () => calls.add('clic'),
            onDoublePressed: () => calls.add('double'),
            borderRadius: BorderRadius.zero,
            builder: (context, state) => const SizedBox.square(dimension: 40),
          ),
        ),
      );
      await tester.tap(find.byType(VFocusable));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.byType(VFocusable));
      await tester.pumpAndSettle();
      expect(calls, ['double']);
    });
  });
}
