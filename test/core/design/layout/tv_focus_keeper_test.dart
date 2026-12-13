import 'package:dastv/core/design/layout/v_tv_focus_keeper.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Case focalisable de 100 × 100 px.
class _Cell extends StatelessWidget {
  const _Cell(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Focus(
    debugLabel: label,
    child: Builder(
      builder: (context) => SizedBox.square(
        dimension: 100,
        child: Text(
          Focus.of(context).hasPrimaryFocus ? '[$label]' : label,
          textDirection: TextDirection.ltr,
        ),
      ),
    ),
  );
}

String? _focusedLabel() => FocusManager.instance.primaryFocus?.debugLabel;

void main() {
  Future<void> pump(WidgetTester tester, List<String> cells) =>
      tester.pumpWidget(
        MaterialApp(
          home: VTvFocusKeeper(
            child: Scaffold(
              body: Row(children: [for (final cell in cells) _Cell(cell)]),
            ),
          ),
        ),
      );

  group('Toujours un élément focalisé sur TV (T09)', () {
    testWidgets('à l\'ouverture, le premier élément prend le focus', (
      tester,
    ) async {
      await pump(tester, ['A', 'B', 'C']);
      await tester.pump();
      expect(_focusedLabel(), 'A');
    });

    testWidgets('la croix déplace le focus vers le voisin', (tester) async {
      await pump(tester, ['A', 'B', 'C']);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(_focusedLabel(), 'B');
    });

    testWidgets('l\'élément focalisé disparaît : le focus va au plus proche', (
      tester,
    ) async {
      await pump(tester, ['A', 'B', 'C', 'D']);
      await tester.pump();
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();
      }
      expect(_focusedLabel(), 'D');
      await pump(tester, ['A', 'B', 'C']);
      await tester.pump();
      await tester.pump();
      expect(_focusedLabel(), 'C');
    });

    testWidgets('au retour sur un écran, le focus revient au dernier élément', (
      tester,
    ) async {
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigator,
          builder: (context, child) => VTvFocusKeeper(child: child!),
          home: const Scaffold(
            body: Row(children: [_Cell('A'), _Cell('B'), _Cell('C')]),
          ),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(_focusedLabel(), 'B');

      navigator.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Row(children: [_Cell('X')])),
        ),
      );
      await tester.pumpAndSettle();
      expect(_focusedLabel(), 'X');

      navigator.currentState!.pop();
      await tester.pumpAndSettle();
      expect(_focusedLabel(), 'B');
    });
  });
}
