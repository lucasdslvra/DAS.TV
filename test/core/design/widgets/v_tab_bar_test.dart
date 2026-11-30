import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/src/v_glass.dart';
import 'package:dastv/core/design/widgets/v_icon.dart';
import 'package:dastv/core/design/widgets/v_tab_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

const _items = [
  VTabItem(icon: VIcons.home, label: 'Accueil'),
  VTabItem(icon: VIcons.live, label: 'Direct'),
  VTabItem(icon: VIcons.guide, label: 'Guide'),
  VTabItem(icon: VIcons.film, label: 'Vidéothèque'),
];

void main() {
  const verre = VerreTheme.dark;
  final bar = find.byType(VTabBar);

  Widget tabBar({int selected = 1, ValueChanged<int>? onSelected}) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: VTabBar(
      semanticLabel: 'Navigation principale',
      items: _items,
      selectedIndex: selected,
      onSelected: onSelected ?? (_) {},
    ),
  );

  setUpAll(loadInter);

  group('VTabBar (T02, fiche Barre d\'onglets)', () {
    testWidgets('barre en verre flottante : blur-bar, shadow-float, 64 px', (
      tester,
    ) async {
      setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(verreHarness(tabBar()));
      final glass = tester.widget<VGlass>(find.byType(VGlass));
      expect(glass.blur, verre.effects.blurBar);
      expect(glass.saturation, 1.7);
      expect(glass.shadows, verre.shadows.float);
      expect(tester.getSize(bar).height, 64);
      expect(tester.getSize(bar).width, 350);
      expect(VTabBar.bottomInset, 26);
    });

    testWidgets('quatre onglets, icône au-dessus du libellé', (tester) async {
      setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(verreHarness(tabBar()));
      expect(find.byType(VIcon), findsNWidgets(4));
      for (final item in _items) {
        expect(find.text(item.label), findsOneWidget);
      }
      final icon = tester.getCenter(find.byType(VIcon).first);
      final label = tester.getCenter(find.text('Accueil'));
      expect(icon.dy, lessThan(label.dy));
      final iconSize = tester.getSize(find.byType(VIcon).first);
      expect(iconSize, const Size.square(22));
    });

    testWidgets('onglet courant en pilule inversée, autres en tertiaire', (
      tester,
    ) async {
      setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(verreHarness(tabBar(selected: 1)));
      expect(backgroundsOf(tester, bar), contains(verre.colors.inverseBg));
      final current = tester.widget<Text>(find.text('Direct')).style!;
      expect(current.color, verre.colors.inverseText);
      expect(current.fontWeight, FontWeight.w700);
      final other = tester.widget<Text>(find.text('Guide')).style!;
      expect(other.color, verre.colors.textTertiary);
      expect(other.fontSize, 10);
    });

    testWidgets('tap sélectionne, sémantique « sélectionné »', (tester) async {
      setSurface(tester, const Size(390, 844));
      final semantics = tester.ensureSemantics();
      final selected = <int>[];
      await tester.pumpWidget(verreHarness(tabBar(onSelected: selected.add)));
      await tester.tap(find.text('Guide'));
      expect(selected, [2]);
      expect(
        tester.getSemantics(find.text('Direct')),
        matchesSemantics(
          label: 'Direct',
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('texte à 200 % : libellés réduits, sans débordement', (
      tester,
    ) async {
      setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(verreHarness(tabBar(), textScale: 2));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(bar).height, greaterThanOrEqualTo(64));
      expect(
        find.ancestor(
          of: find.text('Vidéothèque'),
          matching: find.byType(FittedBox),
        ),
        findsOneWidget,
      );
    });
  });
}
