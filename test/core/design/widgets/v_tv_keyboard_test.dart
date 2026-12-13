import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/v_tv_keyboard.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';
import 'tv_test_helpers.dart';

const _labels = VTvKeyboardLabels(
  keyboard: 'Clavier',
  backspace: 'Effacer',
  enter: 'Valider',
  shift: 'Majuscules',
  shiftKey: 'MAJ',
  symbols: 'Chiffres et symboles',
  letters: 'Lettres',
  space: 'espace',
);

void main() {
  setUpAll(loadInter);

  late TextEditingController text;
  late int enters;

  setUp(() {
    text = TextEditingController();
    enters = 0;
  });
  tearDown(() => text.dispose());

  Future<void> pump(
    WidgetTester tester, {
    VTvKeyboardSize size = VTvKeyboardSize.regular,
  }) => pumpTv(
    tester,
    VTvKeyboard(
      controller: text,
      labels: _labels,
      size: size,
      onEnter: () => enters++,
    ),
  );

  Future<void> press(WidgetTester tester, String key) async {
    await tester.tap(find.text(key));
    await tester.pump();
  }

  testWidgets('grille de 7 colonnes de 64 px, touches larges sur 2', (
    tester,
  ) async {
    await pump(tester);
    expect(tester.getSize(find.text('a').hitTestable()).height, lessThan(64));
    final a = tester.getRect(
      find.ancestor(of: find.text('a'), matching: find.byType(SizedBox)).first,
    );
    expect(a.size, const Size(64, 64));
    final g = tester.getRect(
      find.ancestor(of: find.text('g'), matching: find.byType(SizedBox)).first,
    );
    expect(g.left - a.left, 6 * (64 + VerreMetrics.keyboardGap));
    final com = tester.getRect(
      find
          .ancestor(of: find.text('.com'), matching: find.byType(SizedBox))
          .first,
    );
    expect(com.width, 2 * 64 + VerreMetrics.keyboardGap);
  });

  testWidgets('taille TV-02 : touches de 84 × 76 px', (tester) async {
    await pump(tester, size: VTvKeyboardSize.large);
    final a = tester.getRect(
      find.ancestor(of: find.text('a'), matching: find.byType(SizedBox)).first,
    );
    expect(a.size, const Size(84, 76));
  });

  testWidgets('écrit au curseur, efface, majuscules, page des symboles', (
    tester,
  ) async {
    await pump(tester);
    await press(tester, 'http://');
    await press(tester, 'a');
    await press(tester, '.com');
    expect(text.text, 'http://a.com');

    await press(tester, '⌫');
    expect(text.text, 'http://a.co');

    // Insertion à la place de la sélection.
    text.selection = const TextSelection(baseOffset: 7, extentOffset: 8);
    await press(tester, 'b');
    expect(text.text, 'http://b.co');
    expect(text.selection.baseOffset, 8);

    await press(tester, 'MAJ');
    expect(find.text('C'), findsOneWidget);
    await press(tester, 'C');
    expect(text.text, 'http://bC.co');

    await press(tester, '123');
    expect(find.text('ABC'), findsOneWidget);
    await press(tester, '8');
    await press(tester, 'espace');
    expect(text.text, 'http://bC8 .co');
    await press(tester, 'ABC');
    expect(find.text('a'), findsNothing); // toujours en majuscules
    expect(find.text('A'), findsOneWidget);

    await press(tester, '↵');
    expect(enters, 1);
  });

  testWidgets('se parcourt à la croix ; la touche focalisée passe en blanc '
      'inversé et grandit', (tester) async {
    await pump(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump();
    expect(text.text, isNotEmpty);

    final verre = VerreTheme.of(Brightness.dark);
    final inverse = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .where(
          (d) => switch (d.decoration) {
            BoxDecoration(:final color) => color == verre.colors.inverseBg,
            _ => false,
          },
        );
    // Une seule touche inversée : celle qui a le focus.
    expect(inverse, hasLength(1));
  });

  testWidgets('touches nommées pour les lecteurs d\'écran', (tester) async {
    await pump(tester);
    for (final label in [
      'Effacer',
      'Valider',
      'Majuscules',
      'Chiffres et symboles',
    ]) {
      expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
    }
  });
}
