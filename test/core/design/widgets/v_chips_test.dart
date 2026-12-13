import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/v_chips.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

void main() {
  group('VChips TV (T09, .v-tv .v-chip)', () {
    testWidgets('54 px ; chip actif voilé à 20 %, chip focalisé en blanc '
        'inversé et agrandi', (tester) async {
      await tester.pumpWidget(
        verreHarness(
          formFactor: FormFactor.tv,
          VChips(
            labels: const ['Toutes', 'Sport'],
            selectedIndex: 0,
            onSelected: (_) {},
          ),
        ),
      );
      final sport = find.widgetWithText(VChip, 'Sport');
      final all = find.widgetWithText(VChip, 'Toutes');
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is ConstrainedBox &&
              widget.constraints.minHeight == VerreMetrics.chipHeightTv,
        ),
        findsNWidgets(2),
      );
      expect(backgroundsOf(tester, all), [
        VerreTheme.dark.colors.onMedia.withValues(
          alpha: VerreMetrics.tvSelectedVeilOpacity,
        ),
      ]);

      Focus.of(tester.element(find.text('Sport'))).requestFocus();
      await tester.pumpAndSettle();
      expect(backgroundsOf(tester, sport), [VerreTheme.dark.colors.inverseBg]);
      expect(
        tester.widget<Text>(find.text('Sport')).style!.color,
        VerreTheme.dark.colors.inverseText,
      );
      expect(
        focusScaleOf(tester, sport),
        closeTo(VerreMetrics.tvFocusScale, 0.001),
      );
    });
  });

  const colors = VerreTheme.dark;

  group('VChips (US01, fiche Chips)', () {
    testWidgets('chip choisi en blanc inversé, les autres sur surface-1', (
      tester,
    ) async {
      await tester.pumpWidget(
        verreHarness(
          VChips(
            labels: const ['Toutes', 'Info', 'Sport'],
            selectedIndex: 1,
            onSelected: (_) {},
          ),
        ),
      );
      final chips = find.byType(VChip);
      expect(chips, findsNWidgets(3));
      expect(
        backgroundsOf(tester, chips.at(1)),
        contains(colors.colors.inverseBg),
      );
      expect(
        backgroundsOf(tester, chips.at(0)),
        contains(colors.colors.surface1),
      );
      expect(
        tester.getSemantics(find.text('Info')),
        isSemantics(isSelected: true, isButton: true),
      );
    });

    testWidgets('toucher un chip le sélectionne', (tester) async {
      int? selected;
      await tester.pumpWidget(
        verreHarness(
          VChips(
            labels: const ['Toutes', 'Info', 'Sport'],
            selectedIndex: 0,
            onSelected: (index) => selected = index,
          ),
        ),
      );
      await tester.tap(find.text('Sport'));
      expect(selected, 2);
    });

    testWidgets('défile horizontalement quand les groupes débordent', (
      tester,
    ) async {
      setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(
        verreHarness(
          VChips(
            labels: [for (var i = 0; i < 30; i++) 'Groupe $i'],
            selectedIndex: 0,
            onSelected: (_) {},
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });
  });

  group('VSegmented (US01, fiche Chips)', () {
    testWidgets('segment choisi sur surface-2, texte principal', (
      tester,
    ) async {
      int? selected;
      await tester.pumpWidget(
        verreHarness(
          SizedBox(
            width: 400,
            child: VSegmented(
              labels: const ['Playlist M3U', 'Fichier local'],
              selectedIndex: 0,
              onSelected: (index) => selected = index,
            ),
          ),
        ),
      );
      final first = find.ancestor(
        of: find.text('Playlist M3U'),
        matching: find.byType(DecoratedBox),
      );
      expect(
        tester
            .widgetList<DecoratedBox>(first)
            .map((b) => (b.decoration as BoxDecoration).color),
        contains(colors.colors.surface2),
      );
      final text = tester.widget<Text>(find.text('Fichier local'));
      expect(text.style!.color, colors.colors.textSecondary);

      await tester.tap(find.text('Fichier local'));
      expect(selected, 1);
    });
  });

  group('Focus en place : rien ne déborde du conteneur (US01)', () {
    BoxDecoration decorationOf(WidgetTester tester, String label) =>
        tester
                .widget<DecoratedBox>(
                  find
                      .ancestor(
                        of: find.text(label),
                        matching: find.byType(DecoratedBox),
                      )
                      .first,
                )
                .decoration
            as BoxDecoration;

    Widget controls() => Column(
      children: [
        SizedBox(
          width: 400,
          child: VSegmented(
            labels: const ['Playlist M3U', 'Fichier local'],
            selectedIndex: 0,
            onSelected: (_) {},
          ),
        ),
        VChips(
          labels: const ['Toutes', 'Info'],
          selectedIndex: 0,
          onSelected: (_) {},
        ),
      ],
    );

    testWidgets('survol : fond surface-2, sans agrandissement', (tester) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await tester.pumpWidget(verreHarness(controls()));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      await mouse.moveTo(tester.getCenter(find.text('Fichier local')));
      await tester.pumpAndSettle();
      expect(focusScaleOf(tester, find.byType(VSegmented)), 1);
      expect(
        decorationOf(tester, 'Fichier local').color,
        colors.colors.surface2.withValues(alpha: 0.5),
      );

      await mouse.moveTo(tester.getCenter(find.text('Info')));
      await tester.pumpAndSettle();
      expect(
        focusScaleOf(
          tester,
          find.ancestor(of: find.text('Info'), matching: find.byType(VChip)),
        ),
        1,
      );
      expect(decorationOf(tester, 'Info').color, colors.colors.surface2);
    });

    testWidgets('focus clavier : liseré accent', (tester) async {
      await tester.pumpWidget(verreHarness(controls()));
      // Segments, puis chips.
      for (final label in ['Playlist M3U', 'Fichier local', 'Toutes']) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final border = decorationOf(tester, label).border! as Border;
        expect(border.top.color, colors.colors.accent, reason: label);
      }
      expect(decorationOf(tester, 'Playlist M3U').border, isNull);
    });
  });
}
