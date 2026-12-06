import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/v_focusable.dart';
import 'package:dastv/core/design/widgets/v_icon.dart';
import 'package:dastv/core/design/widgets/v_source_card.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

void main() {
  setUpAll(loadInter);

  Widget card({VoidCallback? onPressed}) => SizedBox(
    width: 300,
    child: VSourceCard.choice(
      icon: VIcons.link,
      title: 'Playlist M3U',
      description: 'Collez l\'URL de votre playlist .m3u ou .m3u8.',
      onPressed: onPressed ?? () {},
    ),
  );

  group('VSourceCard.choice (US13, fiche Carte source)', () {
    testWidgets('surface-1, rayon lg, icône 48 px sur surface-2', (
      tester,
    ) async {
      await tester.pumpWidget(verreHarness(card()));
      final theme = VerreTheme.dark;
      final boxes = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(VSourceCard),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => box.decoration as BoxDecoration);
      expect(
        boxes.any(
          (d) =>
              d.color == theme.colors.surface1 &&
              d.borderRadius == BorderRadius.circular(theme.radius.lg),
        ),
        isTrue,
      );
      final iconBox = tester.getSize(
        find.ancestor(of: find.byType(VIcon), matching: find.byType(Container)),
      );
      expect(iconBox, const Size(48, 48));

      // 24 px de marge intérieure, 14 px entre icône, titre et texte.
      final rect = tester.getRect(find.byType(VSourceCard));
      final icon = tester.getRect(
        find.ancestor(of: find.byType(VIcon), matching: find.byType(Container)),
      );
      final title = tester.getRect(find.text('Playlist M3U'));
      expect(icon.topLeft - rect.topLeft, const Offset(24, 24));
      expect(title.top - icon.bottom, 14);
    });

    testWidgets('toute la carte est un bouton, au clavier aussi', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var pressed = 0;
      await tester.pumpWidget(verreHarness(card(onPressed: () => pressed++)));
      expect(
        semanticsOf(tester, find.byType(VSourceCard)).label,
        startsWith('Playlist M3U'),
      );
      await tester.tap(find.byType(VSourceCard));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(pressed, 2);
      handle.dispose();
    });

    testWidgets('focus Verre visible (PC)', (tester) async {
      await tester.pumpWidget(
        verreHarness(card(), formFactor: FormFactor.desktop),
      );
      expect(find.byType(VFocusable), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final focusable = find.byType(VFocusable);
      expect(focusScaleOf(tester, focusable), closeTo(1.05, 0.001));
      expect(focusShadowsOf(tester, focusable), isNotEmpty);
    });

    testWidgets('texte agrandi à 200 % : la carte s\'allonge sans déborder', (
      tester,
    ) async {
      await tester.pumpWidget(verreHarness(card(), textScale: 2));
      expect(tester.takeException(), isNull);
    });
  });
}
