import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_up_next.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

void main() {
  setUpAll(loadInter);

  group('VUpNext (US07, fiche UpNext)', () {
    Widget card({
      VoidCallback? onPlay,
      VoidCallback? onCancel,
      bool autofocus = false,
    }) => VUpNext(
      countdownLabel: 'Épisode suivant dans 8 s',
      title: 'S1 · É5 — Le col',
      playLabel: 'Lire maintenant',
      cancelLabel: 'Annuler',
      autofocus: autofocus,
      onPlay: onPlay ?? () {},
      onCancel: onCancel ?? () {},
    );

    testWidgets('compte à rebours, titre, Lire et Annuler', (tester) async {
      var plays = 0;
      var cancels = 0;
      await tester.pumpWidget(
        verreHarness(card(onPlay: () => plays++, onCancel: () => cancels++)),
      );
      expect(find.text('Épisode suivant dans 8 s'), findsOneWidget);
      expect(find.text('S1 · É5 — Le col'), findsOneWidget);
      await tester.tap(find.text('Lire maintenant'));
      await tester.tap(find.text('Annuler'));
      await tester.pump();
      expect((plays, cancels), (1, 1));
    });

    testWidgets('autofocus sur Lire, pour la télécommande', (tester) async {
      await tester.pumpWidget(verreHarness(card(autofocus: true)));
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus?.context;
      expect(focused, isNotNull);
      expect(
        find.descendant(
          of: find.byElementPredicate((e) => e == focused),
          matching: find.text('Lire maintenant'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('texte à 200 % : pas de débordement', (tester) async {
      await tester.pumpWidget(verreHarness(card(), textScale: 2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('TV : vignette de 240 px (T09)', (tester) async {
      await tester.pumpWidget(
        verreHarness(
          SizedBox(width: 900, child: card()),
          formFactor: FormFactor.tv,
        ),
      );
      final thumb = find.descendant(
        of: find.byType(VUpNext),
        matching: find.byType(AspectRatio),
      );
      expect(tester.getSize(thumb).width, 240);
    });
  });
}
