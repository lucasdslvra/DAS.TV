import 'package:dastv/core/design/widgets/v_episode.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

void main() {
  setUpAll(loadInter);

  group('VEpisode (US07, fiche Episode)', () {
    Widget episode({
      VoidCallback? onPressed,
      String? seenLabel,
      double? progress,
      bool compact = false,
    }) => SizedBox(
      width: compact ? 360 : 900,
      child: VEpisode(
        title: '4. La frontière',
        meta: '45 min',
        description: 'Le convoi atteint la frontière au petit matin.',
        progress: progress,
        seenLabel: seenLabel,
        compact: compact,
        onPressed: onPressed ?? () {},
      ),
    );

    testWidgets('titre, durée, résumé ; « Vu » seulement si vu', (
      tester,
    ) async {
      await tester.pumpWidget(verreHarness(episode()));
      expect(find.text('4. La frontière'), findsOneWidget);
      expect(find.text('45 min'), findsOneWidget);
      expect(find.textContaining('Le convoi'), findsOneWidget);
      expect(find.text('Vu'), findsNothing);

      await tester.pumpWidget(
        verreHarness(episode(seenLabel: 'Vu', progress: 1)),
      );
      expect(find.text('Vu'), findsOneWidget);
    });

    testWidgets('tap, puis Entrée au clavier', (tester) async {
      var pressed = 0;
      await tester.pumpWidget(
        verreHarness(episode(onPressed: () => pressed++)),
      );
      await tester.tap(find.text('4. La frontière'));
      await tester.pump();
      expect(pressed, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(pressed, 2);
    });

    testWidgets('compact, texte à 200 % : pas de débordement', (tester) async {
      await tester.pumpWidget(
        verreHarness(episode(compact: true, seenLabel: 'Vu'), textScale: 2),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
