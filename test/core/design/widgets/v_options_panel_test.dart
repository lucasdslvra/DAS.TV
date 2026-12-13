import 'dart:ui' show CheckedState;

import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/v_focusable.dart';
import 'package:dastv/core/design/widgets/v_icon.dart';
import 'package:dastv/core/design/widgets/v_options_panel.dart';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

void main() {
  setUpAll(loadInter);

  Widget panel({int? selected = 1, ValueChanged<int>? onSelected}) =>
      VOptionsPanel(
        title: 'Audio',
        options: const ['Français', 'Anglais (VO)', 'Audiodescription'],
        selectedIndex: selected,
        onSelected: onSelected ?? (_) {},
      );

  group('VOptionsPanel (US02, fiche Panneau d\'options)', () {
    testWidgets('titre, options, coche accent sur l\'option choisie', (
      tester,
    ) async {
      await tester.pumpWidget(verreHarness(panel()));
      expect(find.text('Audio'), findsOneWidget);
      final check = tester.widget<VIcon>(find.byType(VIcon));
      expect(check.icon, VIcons.check);
      expect(check.color, VerreTheme.dark.colors.accent);
      expect(
        find.ancestor(of: find.byType(VIcon), matching: find.byType(Row)),
        findsOneWidget,
      );
      expect(
        tester.widget<Text>(find.text('Anglais (VO)')).style?.fontWeight,
        FontWeight.w600,
      );
    });

    testWidgets('boutons radio pour les lecteurs d\'écran', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(verreHarness(panel()));
      final chosen = tester.getSemantics(find.text('Anglais (VO)'));
      expect(chosen.flagsCollection.isChecked, CheckedState.isTrue);
      expect(chosen.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
      final other = tester.getSemantics(find.text('Français'));
      expect(other.flagsCollection.isChecked, CheckedState.isFalse);
      handle.dispose();
    });

    testWidgets('choix au tap et au clavier', (tester) async {
      final chosen = <int>[];
      await tester.pumpWidget(verreHarness(panel(onSelected: chosen.add)));
      await tester.tap(find.text('Audiodescription'));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(chosen, [2, 0]);
    });

    testWidgets('liste vide : texte de remplacement', (tester) async {
      await tester.pumpWidget(
        verreHarness(
          VOptionsPanel(
            title: 'Audio',
            options: const [],
            selectedIndex: null,
            onSelected: (_) {},
            emptyLabel: 'Piste unique',
          ),
        ),
      );
      expect(find.text('Piste unique'), findsOneWidget);
    });

    testWidgets('texte à 200 % sans débordement', (tester) async {
      await tester.pumpWidget(verreHarness(panel(), textScale: 2));
      expect(tester.takeException(), isNull);
    });
  });

  group('VOptionsPanel.menu (US11, bouton « Plus » d\'une source)', () {
    Widget menu({ValueChanged<int>? onSelected}) => VOptionsPanel.menu(
      title: 'Maison',
      options: const ['Modifier', 'Supprimer'],
      destructive: const {1},
      onSelected: onSelected ?? (_) {},
    );

    testWidgets('couleurs du thème, action destructrice en danger, sans '
        'coche', (tester) async {
      await tester.pumpWidget(
        verreHarness(menu(), brightness: Brightness.light),
      );
      final theme = VerreTheme.light;
      Color? colorOf(String text) =>
          tester.widget<Text>(find.text(text)).style?.color;
      expect(colorOf('Maison'), theme.colors.textPrimary);
      expect(colorOf('Modifier'), theme.colors.textPrimary);
      expect(colorOf('Supprimer'), theme.colors.danger);
      expect(find.byType(VIcon), findsNothing);
    });

    testWidgets('boutons simples pour les lecteurs d\'écran, tap et '
        'clavier', (tester) async {
      final handle = tester.ensureSemantics();
      final chosen = <int>[];
      await tester.pumpWidget(verreHarness(menu(onSelected: chosen.add)));
      final item = tester.getSemantics(find.text('Modifier'));
      expect(item.flagsCollection.isChecked, CheckedState.none);
      expect(item.flagsCollection.isInMutuallyExclusiveGroup, isFalse);
      await tester.tap(find.text('Supprimer'));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(chosen, [1, 0]);
      handle.dispose();
    });

    testWidgets(
      'TV : options de 24 px, option focalisée en blanc inversé (T09)',
      (tester) async {
        await tester.pumpWidget(
          verreHarness(
            VFocusPreview(child: panel(selected: null)),
            formFactor: FormFactor.tv,
          ),
        );
        await tester.pumpAndSettle();
        final colors = VerreTheme.dark.colors;
        final option = tester.widget<Text>(find.text('Français'));
        expect(option.style?.fontSize, 24);
        expect(option.style?.color, colors.inverseText);
        expect(tester.widget<Text>(find.text('Audio')).style?.fontSize, 24);
        expect(
          backgroundsOf(
            tester,
            find.ancestor(
              of: find.text('Français'),
              matching: find.byType(VFocusable),
            ),
          ),
          contains(colors.inverseBg),
        );
      },
    );
  });
}
