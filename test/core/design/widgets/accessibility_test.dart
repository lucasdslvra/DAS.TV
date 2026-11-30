import 'package:dastv/core/design/gallery/gallery_screen.dart';
import 'package:dastv/core/design/widgets/v_button.dart';
import 'package:dastv/core/design/widgets/v_icon.dart';
import 'package:dastv/core/design/widgets/v_icon_button.dart';
import 'package:dastv/core/design/widgets/v_nav_pill.dart';
import 'package:dastv/core/design/widgets/v_tab_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

/// Widgets Verre sur `bg`, sans fond « image », pour mesurer le contraste.
Widget _samples() => Padding(
  padding: const EdgeInsets.all(20),
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          VButton(label: 'Regarder', icon: VIcons.play, onPressed: () {}),
          VButton(
            label: 'Depuis le début',
            variant: VButtonVariant.plain,
            onPressed: () {},
          ),
          VButton(
            label: 'Supprimer la source',
            variant: VButtonVariant.danger,
            onPressed: () {},
          ),
          VIconButton(
            icon: VIcons.search,
            semanticLabel: 'Rechercher',
            variant: VIconButtonVariant.solid,
            onPressed: () {},
          ),
        ],
      ),
      const SizedBox(height: 24),
      VNavPill(
        items: const ['Accueil', 'Direct', 'Guide'],
        selectedIndex: 0,
        onSelected: (_) {},
      ),
      const SizedBox(height: 24),
      VTabBar(
        items: const [
          VTabItem(icon: VIcons.home, label: 'Accueil'),
          VTabItem(icon: VIcons.live, label: 'Direct'),
          VTabItem(icon: VIcons.guide, label: 'Guide'),
        ],
        selectedIndex: 0,
        onSelected: (_) {},
      ),
    ],
  ),
);

void main() {
  setUpAll(loadInter);

  group('Accessibilité des widgets Verre (T02)', () {
    for (final brightness in Brightness.values) {
      for (final (name, size) in [
        ('mobile', const Size(390, 844)),
        ('PC', const Size(1280, 800)),
      ]) {
        testWidgets('galerie à 200 % sans débordement ($name, '
            '${brightness.name})', (tester) async {
          setSurface(tester, size);
          await tester.pumpWidget(
            verreHarness(
              const GalleryScreen(),
              brightness: brightness,
              textScale: 2,
              center: false,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }

      testWidgets('contraste AA du texte (${brightness.name})', (tester) async {
        setSurface(tester, const Size(1280, 800));
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(
          verreHarness(_samples(), brightness: brightness),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantics.dispose();
      });
    }

    for (final brightness in Brightness.values) {
      testWidgets('contraste AA du bouton lien (${brightness.name})', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(
          verreHarness(
            VButton(
              label: 'Utiliser un compte Xtream',
              variant: VButtonVariant.link,
              onPressed: () {},
            ),
            brightness: brightness,
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantics.dispose();
      });
    }

    testWidgets('chaque zone tactile de la galerie a un libellé', (
      tester,
    ) async {
      setSurface(tester, const Size(1280, 800));
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        verreHarness(const GalleryScreen(), center: false),
      );
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    });

    testWidgets('chaque bouton icône a un libellé et une infobulle', (
      tester,
    ) async {
      setSurface(tester, const Size(1280, 800));
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        verreHarness(const GalleryScreen(), center: false),
      );
      final buttons = find.byType(VIconButton);
      expect(buttons, findsWidgets);
      for (final element in buttons.evaluate()) {
        final button = element.widget as VIconButton;
        expect(button.semanticLabel, isNotEmpty);
        final finder = find.byWidget(button);
        expect(semanticsOf(tester, finder).label, button.semanticLabel);
        expect(
          find.descendant(of: finder, matching: find.byType(Tooltip)),
          findsOneWidget,
        );
      }
      semantics.dispose();
    });
  });
}
