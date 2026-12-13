import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/v_chips.dart';
import 'package:dastv/core/design/widgets/v_focusable.dart';
import 'package:dastv/core/design/widgets/v_icon.dart';
import 'package:dastv/core/design/widgets/v_settings_group.dart';
import 'package:dastv/core/design/widgets/v_toggle.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

void main() {
  setUpAll(loadInter);

  Widget sample({
    VoidCallback? onLink,
    ValueChanged<bool>? onToggle,
    bool toggled = false,
    VoidCallback? onClear,
    int segment = 0,
  }) => SizedBox(
    width: 460,
    child: VSettingsGroup(
      title: 'Lecture',
      footer: 'dastv ne fournit aucun contenu.',
      children: [
        VSettingsRow.link(
          label: 'Mémoire tampon',
          icon: VIcons.storage,
          value: '3 s',
          onPressed: onLink ?? () {},
        ),
        VSettingsRow.toggle(
          label: 'Rapports de plantage',
          subtitle: 'Désactivés par défaut.',
          toggled: toggled,
          onChanged: onToggle,
        ),
        VSettingsRow.custom(
          label: 'Thème',
          trailing: VSegmented(
            labels: const ['Sombre', 'Clair', 'Système'],
            selectedIndex: segment,
            onSelected: (_) {},
            expand: false,
            inGroup: true,
          ),
        ),
        VSettingsRow.action(
          label: 'Vider le cache',
          value: '312 Mo',
          danger: true,
          onPressed: onClear,
        ),
        const VSettingsRow.value(label: 'Version', value: '1.0.0'),
      ],
    ),
  );

  group('VSettingsGroup (US15, fiche Groupe de réglages)', () {
    testWidgets('titre en capitales, carte surface-1, lignes de 54 px', (
      tester,
    ) async {
      await tester.pumpWidget(verreHarness(sample()));
      expect(find.text('LECTURE'), findsOneWidget);
      expect(find.text('dastv ne fournit aucun contenu.'), findsOneWidget);
      final card = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(VSettingsGroup),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(
        (card.decoration as BoxDecoration).color,
        VerreTheme.dark.colors.surface1,
      );
      expect(
        tester.getSize(find.byType(VSettingsRow).last).height,
        greaterThanOrEqualTo(54),
      );
      // Un filet entre chaque ligne.
      expect(find.byType(Divider), findsNWidgets(4));
    });

    testWidgets('lien : valeur, chevron, toute la ligne cliquable', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(verreHarness(sample(onLink: () => taps++)));
      expect(find.text('3 s'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(VSettingsRow).first,
          matching: find.byWidgetPredicate(
            (w) => w is VIcon && w.icon == VIcons.right,
          ),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Mémoire tampon'));
      expect(taps, 1);
    });

    testWidgets('interrupteur : un toucher sur la ligne bascule', (
      tester,
    ) async {
      final changes = <bool>[];
      await tester.pumpWidget(verreHarness(sample(onToggle: changes.add)));
      await tester.tap(find.text('Rapports de plantage'));
      await tester.tap(find.byType(VToggle));
      expect(changes, [true, true]);
      expect(
        tester.widget<VToggle>(find.byType(VToggle)).semanticLabel,
        'Rapports de plantage',
      );
    });

    testWidgets('action destructrice en danger', (tester) async {
      var clears = 0;
      await tester.pumpWidget(verreHarness(sample(onClear: () => clears++)));
      final label = tester.widget<Text>(find.text('Vider le cache'));
      expect(label.style?.color, VerreTheme.dark.colors.danger);
      await tester.tap(find.text('Vider le cache'));
      expect(clears, 1);
    });

    testWidgets('valeur seule : ni bouton ni focus', (tester) async {
      await tester.pumpWidget(verreHarness(sample()));
      expect(
        find.ancestor(
          of: find.text('Version'),
          matching: find.byType(VFocusable),
        ),
        findsNothing,
      );
    });

    testWidgets('valeur calée à droite, libellé sur le reste de la ligne', (
      tester,
    ) async {
      await tester.pumpWidget(verreHarness(sample()));
      final group = tester.getRect(find.byType(VSettingsGroup));
      // Ligne sans chevron : la valeur touche le bord droit (padding 16).
      final version = tester.getRect(find.text('1.0.0'));
      expect(version.right, closeTo(group.right - 16, 1));
      expect(version.left, greaterThan(group.center.dx));
      // Ligne avec chevron : la valeur le précède, près du bord.
      final buffer = tester.getRect(find.text('3 s'));
      final chevron = tester.getRect(find.byType(VIcon).at(1));
      expect(buffer.right, closeTo(chevron.left - 14, 1));
      expect(chevron.right, closeTo(group.right - 16, 1));
      // Valeur trop longue : réduite à la moitié de la ligne, avec « … ».
      await tester.pumpWidget(
        verreHarness(
          const SizedBox(
            width: 460,
            child: VSettingsGroup(
              children: [
                VSettingsRow.value(
                  label: 'User-Agent',
                  value:
                      'Mozilla/5.0 (X11; Linux x86_64) Lecteur/2.0 '
                      'AppleWebKit/537.36 (KHTML, like Gecko)',
                ),
              ],
            ),
          ),
        ),
      );
      final row = tester.getRect(find.byType(VSettingsGroup));
      final long = tester.getRect(find.textContaining('Mozilla'));
      expect(long.width, lessThanOrEqualTo((row.width - 32) / 2 + 1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('segmenté dans un groupe : piste surface-2, choix inversé', (
      tester,
    ) async {
      await tester.pumpWidget(verreHarness(sample()));
      final colors = VerreTheme.dark.colors;
      final backgrounds = backgroundsOf(tester, find.byType(VSegmented));
      expect(backgrounds.first, colors.surface2);
      expect(backgrounds, contains(colors.inverseBg));
      final selected = tester.widget<Text>(find.text('Sombre'));
      expect(selected.style?.color, colors.inverseText);
    });

    testWidgets('choix : coche accent et état sélectionné', (tester) async {
      var picked = 0;
      await tester.pumpWidget(
        verreHarness(
          SizedBox(
            width: 390,
            child: VSettingsGroup(
              children: [
                VSettingsRow.choice(
                  label: '1 s',
                  selected: false,
                  onPressed: () => picked = 1,
                ),
                VSettingsRow.choice(
                  label: '3 s',
                  selected: true,
                  onPressed: () => picked = 3,
                ),
              ],
            ),
          ),
        ),
      );
      final check = tester.widget<VIcon>(
        find.byWidgetPredicate((w) => w is VIcon && w.icon == VIcons.check),
      );
      expect(check.color, VerreTheme.dark.colors.accent);
      expect(
        tester.getSemantics(find.byType(VSettingsRow).last),
        isSemantics(isSelected: true, isButton: true, label: '3 s'),
      );
      await tester.tap(find.text('1 s'));
      expect(picked, 1);
    });

    testWidgets('clavier : Tab puis Entrée active une ligne', (tester) async {
      var taps = 0;
      await tester.pumpWidget(verreHarness(sample(onLink: () => taps++)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(taps, 1);
    });

    testWidgets('TV : ligne focalisée en blanc inversé, agrandie', (
      tester,
    ) async {
      await tester.pumpWidget(
        verreHarness(VFocusPreview(child: sample()), formFactor: FormFactor.tv),
      );
      await tester.pumpAndSettle();
      final row = find.byType(VSettingsRow).first;
      expect(
        backgroundsOf(tester, row),
        contains(VerreTheme.dark.colors.inverseBg),
      );
      expect(focusScaleOf(tester, row), closeTo(1.03, 0.001));
    });

    testWidgets('TV : titre de 20 px, lignes de 84 px, texte de 26 px (T09)', (
      tester,
    ) async {
      await tester.pumpWidget(
        verreHarness(sample(), formFactor: FormFactor.tv),
      );
      expect(tester.widget<Text>(find.text('LECTURE')).style?.fontSize, 20);
      expect(
        tester.getSize(find.byType(VSettingsRow).first).height,
        greaterThanOrEqualTo(84),
      );
      expect(
        tester.widget<Text>(find.text('Mémoire tampon')).style?.fontSize,
        26,
      );
    });

    for (final formFactor in [FormFactor.desktop, FormFactor.mobile]) {
      testWidgets('texte à 200 % sans débordement (${formFactor.name})', (
        tester,
      ) async {
        setSurface(tester, const Size(390, 1600));
        await tester.pumpWidget(
          verreHarness(
            SingleChildScrollView(child: sample()),
            formFactor: formFactor,
            textScale: 2,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        // La valeur passe sous le libellé.
        expect(
          tester.getTopLeft(find.text('3 s')).dy,
          greaterThan(tester.getTopLeft(find.text('Mémoire tampon')).dy),
        );
      });
    }
  });
}
