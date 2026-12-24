import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/widgets/v_button.dart';
import 'package:dastv/core/design/widgets/v_up_next.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

const _play = 'Lire maintenant';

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

    testWidgets('TV : boutons côte à côte sur une ligne, aucun texte de '
        'carte sous 24 px', (tester) async {
      setSurface(tester, const Size(1920, 1080));
      await tester.pumpWidget(
        verreHarness(
          Builder(
            builder: (context) => ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: VUpNext.maxWidthOf(context),
              ),
              child: card(),
            ),
          ),
          formFactor: FormFactor.tv,
        ),
      );
      final play = tester.getRect(find.widgetWithText(VButton, _play));
      final cancel = tester.getRect(find.widgetWithText(VButton, 'Annuler'));
      expect(play.height, VerreMetrics.buttonHeightSmTv);
      expect(cancel.height, VerreMetrics.buttonHeightSmTv);
      expect(cancel.top, play.top);
      expect(cancel.left, greaterThan(play.right));
      for (final text in ['Épisode suivant dans 8 s', 'S1 · É5 — Le col']) {
        final style = tester.widget<Text>(find.text(text)).style!;
        expect(style.fontSize, greaterThanOrEqualTo(24), reason: text);
        expect(
          tester.getSize(find.text(text)).height,
          lessThan(style.fontSize! * 2),
          reason: '$text sur une ligne',
        );
      }
    });
  });
}
