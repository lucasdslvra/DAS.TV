import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/src/v_glass.dart';
import 'package:dastv/core/design/widgets/v_icon.dart';
import 'package:dastv/core/design/widgets/v_icon_button.dart';
import 'package:dastv/core/design/widgets/v_nav_pill.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

const _items = ['Accueil', 'Direct', 'Guide', 'Films', 'Séries'];

void main() {
  group('VNavPill TV (T09, .v-tv .v-nav)', () {
    testWidgets('entrée courante voilée à 20 %, entrée focalisée en blanc '
        'inversé', (tester) async {
      final pill = find.byType(VNavPill);
      await tester.pumpWidget(
        verreHarness(
          formFactor: FormFactor.tv,
          VNavPill(
            items: const ['Accueil', 'Direct', 'Guide'],
            selectedIndex: 0,
            onSelected: (_) {},
          ),
        ),
      );
      final veil = VerreTheme.dark.colors.onMedia.withValues(
        alpha: VerreMetrics.tvSelectedVeilOpacity,
      );
      expect(backgroundsOf(tester, pill), contains(veil));
      expect(
        backgroundsOf(tester, pill),
        isNot(contains(VerreTheme.dark.colors.inverseBg)),
      );
      final current = tester.widget<Text>(find.text('Accueil'));
      expect(current.style!.color, VerreTheme.dark.colors.textPrimary);
      expect(current.style!.fontSize, VerreMetrics.navItemFontSizeTv);

      Focus.of(tester.element(find.text('Direct'))).requestFocus();
      await tester.pumpAndSettle();
      expect(
        backgroundsOf(tester, pill),
        containsAll([veil, VerreTheme.dark.colors.inverseBg]),
      );
      expect(
        tester.widget<Text>(find.text('Direct')).style!.color,
        VerreTheme.dark.colors.inverseText,
      );
    });

    testWidgets('logo de 40 px et marge haute de 48 px', (tester) async {
      await tester.pumpWidget(
        verreHarness(
          formFactor: FormFactor.tv,
          center: false,
          const Align(
            alignment: Alignment.topLeft,
            child: VTopBar(brand: VBrand(name: 'DAStv')),
          ),
        ),
      );
      expect(
        tester.getTopLeft(find.byType(VBrand)).dy,
        VerreMetrics.topBarPaddingTopTv,
      );
      expect(
        tester.widget<Text>(find.text('DAStv')).style!.fontSize,
        VerreMetrics.brandFontSizeTv,
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is SizedBox &&
              widget.width == VerreMetrics.brandMarkSizeTv &&
              widget.height == VerreMetrics.brandMarkSizeTv,
        ),
        findsOneWidget,
      );
    });
  });

  const verre = VerreTheme.dark;

  Widget pill({int? selected = 0, ValueChanged<int>? onSelected}) => VNavPill(
    semanticLabel: 'Navigation principale',
    items: _items,
    selectedIndex: selected,
    onSelected: onSelected ?? (_) {},
  );

  group('VNavPill (T02, fiche Navigation PC)', () {
    testWidgets('pilule en verre avec toutes les entrées', (tester) async {
      await tester.pumpWidget(verreHarness(pill()));
      expect(find.byType(VGlass), findsOneWidget);
      for (final item in _items) {
        expect(find.text(item), findsOneWidget);
      }
      expect(
        find.descendant(
          of: find.byType(VNavPill),
          matching: find.byType(FocusTraversalGroup),
        ),
        findsOneWidget,
      );
    });

    testWidgets('aucune entrée courante (écran Recherche, US16)', (
      tester,
    ) async {
      await tester.pumpWidget(verreHarness(pill(selected: null)));
      expect(
        backgroundsOf(
          tester,
          find.byType(VNavPill),
        ).where((c) => c == verre.colors.inverseBg),
        isEmpty,
      );
    });

    testWidgets('l\'entrée courante passe en blanc inversé', (tester) async {
      await tester.pumpWidget(verreHarness(pill(selected: 1)));
      final current = find.ancestor(
        of: find.text('Direct'),
        matching: find.byType(DecoratedBox),
      );
      expect(
        backgroundsOf(
          tester,
          find.byType(VNavPill),
        ).where((c) => c == verre.colors.inverseBg),
        hasLength(1),
      );
      expect(
        tester.widget<DecoratedBox>(current.first).decoration,
        isA<BoxDecoration>().having(
          (d) => d.color,
          'color',
          verre.colors.inverseBg,
        ),
      );
      final style = tester.widget<Text>(find.text('Direct')).style!;
      expect(style.color, verre.colors.inverseText);
      expect(style.fontWeight, FontWeight.w600);
      expect(
        tester.widget<Text>(find.text('Guide')).style!.color,
        verre.colors.textPrimary,
      );
    });

    testWidgets('sémantique : entrée courante sélectionnée', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(verreHarness(pill(selected: 2)));
      expect(
        tester.getSemantics(find.text('Guide')),
        matchesSemantics(
          label: 'Guide',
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
      expect(find.bySemanticsLabel('Navigation principale'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('tap et clavier sélectionnent une entrée', (tester) async {
      final selected = <int>[];
      await tester.pumpWidget(verreHarness(pill(onSelected: selected.add)));
      await tester.tap(find.text('Films'));
      expect(selected, [3]);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(selected, [3, 1]);
    });

    testWidgets('défile au lieu de déborder dans une fenêtre étroite', (
      tester,
    ) async {
      await tester.pumpWidget(
        verreHarness(SizedBox(width: 200, child: pill()), textScale: 2),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(VNavPill)).width, 200);
    });
  });

  group('VTopBar et VBrand (T02, fiche Navigation PC)', () {
    Widget topBar() => VTopBar(
      brand: const VBrand(name: 'dastv'),
      navigation: pill(),
      actions: [
        VIconButton(
          icon: VIcons.search,
          semanticLabel: 'Rechercher',
          onPressed: () {},
        ),
        VIconButton(
          icon: VIcons.settings,
          semanticLabel: 'Réglages',
          onPressed: () {},
        ),
      ],
    );

    testWidgets('logo à gauche, pilule, actions à droite', (tester) async {
      setSurface(tester, const Size(1280, 800));
      await tester.pumpWidget(verreHarness(topBar(), center: false));
      final brand = tester.getCenter(find.text('dastv')).dx;
      final nav = tester.getCenter(find.byType(VNavPill)).dx;
      final search = tester.getCenter(find.byType(VIconButton).first).dx;
      expect(brand, lessThan(nav));
      expect(nav, lessThan(search));
      expect(find.byType(VIcon), findsNWidgets(3)); // marque + 2 actions
    });

    testWidgets('marge latérale selon le format (space-12, space-tv)', (
      tester,
    ) async {
      setSurface(tester, const Size(1280, 800));
      for (final (formFactor, margin) in [
        (FormFactor.desktop, 48.0),
        (FormFactor.tv, 96.0),
      ]) {
        await tester.pumpWidget(
          verreHarness(topBar(), center: false, formFactor: formFactor),
        );
        expect(
          tester.getTopLeft(find.byType(VBrand)).dx,
          margin,
          reason: '$formFactor',
        );
      }
    });
  });
}
