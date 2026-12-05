import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/v_search_field.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

BoxDecoration _box(WidgetTester tester) =>
    tester.widget<AnimatedContainer>(find.byType(AnimatedContainer)).decoration!
        as BoxDecoration;

void main() {
  const colors = VerreTheme.dark;

  Widget field({
    List<String>? changes,
    VSearchFieldSize size = VSearchFieldSize.compact,
    String? placeholder = 'Chaînes',
  }) => SizedBox(
    width: 360,
    child: VSearchField(
      label: 'Rechercher une chaîne',
      placeholder: placeholder,
      clearLabel: 'Effacer la recherche',
      onChanged: changes?.add,
      size: size,
    ),
  );

  group('VSearchField (US03, fiche Recherche)', () {
    testWidgets('compact : 40 px, coins de 12 ; grand : pilule de 52 px', (
      tester,
    ) async {
      await tester.pumpWidget(verreHarness(field()));
      expect(tester.getSize(find.byType(AnimatedContainer)).height, 40);
      expect(_box(tester).borderRadius, BorderRadius.circular(12));
      expect(_box(tester).color, colors.colors.surface1);

      await tester.pumpWidget(
        verreHarness(field(size: VSearchFieldSize.large)),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(AnimatedContainer)).height, 52);
      expect(
        _box(tester).borderRadius,
        BorderRadius.circular(colors.radius.full),
      );
    });

    testWidgets('libellé lu, texte indicatif affiché', (tester) async {
      await tester.pumpWidget(verreHarness(field()));
      expect(find.text('Chaînes'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('^Rechercher une chaîne')),
        findsOneWidget,
      );
    });

    testWidgets('libellé identique au texte indicatif : lu une seule fois', (
      tester,
    ) async {
      await tester.pumpWidget(
        verreHarness(field(placeholder: 'Rechercher une chaîne')),
      );
      expect(find.bySemanticsLabel('Rechercher une chaîne'), findsOneWidget);
    });

    testWidgets('focus visible : liseré et halo accent', (tester) async {
      await tester.pumpWidget(verreHarness(field()));
      expect(
        (_box(tester).border! as Border).top.color,
        colors.colors.surface1,
      );
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      expect((_box(tester).border! as Border).top.color, colors.colors.accent);
      expect(_box(tester).boxShadow, isNotEmpty);
    });

    testWidgets('effacer : bouton avec libellé et infobulle, puis Échap', (
      tester,
    ) async {
      final changes = <String>[];
      await tester.pumpWidget(verreHarness(field(changes: changes)));
      expect(find.bySemanticsLabel('Effacer la recherche'), findsNothing);

      await tester.enterText(find.byType(TextField), 'atlas');
      await tester.pump();
      expect(find.bySemanticsLabel('Effacer la recherche'), findsOneWidget);
      expect(
        tester.widget<Tooltip>(find.byType(Tooltip)).message,
        'Effacer la recherche',
      );
      await tester.tap(find.bySemanticsLabel('Effacer la recherche'));
      await tester.pump();
      expect(changes, ['atlas', '']);
      expect(find.text('atlas'), findsNothing);

      await tester.enterText(find.byType(TextField), 'nord');
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(changes.last, '');
      expect(find.text('nord'), findsNothing);
    });

    testWidgets('Échap sur un champ vide n\'est pas consommé', (tester) async {
      var escapes = 0;
      await tester.pumpWidget(
        verreHarness(
          CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape): () => escapes++,
            },
            child: field(),
          ),
        ),
      );
      await tester.tap(find.byType(TextField));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      expect(escapes, 1);
    });

    testWidgets('texte à 200 % sans débordement', (tester) async {
      await tester.pumpWidget(
        verreHarness(field(placeholder: 'Rechercher une chaîne'), textScale: 2),
      );
      await tester.enterText(find.byType(TextField), 'Découverte HD');
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });
}
