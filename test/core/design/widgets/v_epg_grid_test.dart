import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/v_epg_grid.dart';
import 'package:dastv/core/design/widgets/v_focusable.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

void main() {
  setUpAll(loadInter);

  final start = DateTime(2026, 12, 13);
  final end = start.add(const Duration(days: 1));

  Widget grid({bool selected = false, bool focused = false}) {
    Widget row = VEpgRow(
      emptyLabel: 'Aucune information',
      cells: [
        VEpgCell(
          start: start.add(const Duration(hours: 20)),
          end: start.add(const Duration(hours: 21)),
          title: 'Les Sommets',
          time: '20:00 – 21:00',
          selected: selected,
          onPressed: () {},
        ),
      ],
    );
    if (focused) row = VFocusPreview(child: row);
    return VEpgGrid(
      start: start,
      end: end,
      initialTime: start.add(const Duration(hours: 20)),
      rowCount: 1,
      timeLabel: (time) => '${time.hour}:${time.minute}',
      channelBuilder: (context, index) => const VEpgChannel(
        logo: SizedBox(width: 56, height: 56),
        name: 'Canal Nord',
      ),
      rowBuilder: (context, index) => row,
    );
  }

  Future<void> pump(WidgetTester tester, Widget child) async {
    setSurface(tester, const Size(1920, 1080));
    await tester.pumpWidget(
      verreHarness(child, formFactor: FormFactor.tv, center: false),
    );
    await tester.pumpAndSettle();
  }

  Finder cellOf(String title) =>
      find.ancestor(of: find.text(title), matching: find.byType(VFocusable));

  group('VEpgGrid sur TV (T09, `.v-tv .v-epg`)', () {
    testWidgets('colonne de 320 px, lignes de 104 px, textes agrandis', (
      tester,
    ) async {
      await pump(tester, grid());
      expect(tester.getSize(find.byType(VEpgChannel)).width, 320);
      expect(tester.getSize(find.byType(VEpgRow)).height, 104);
      expect(tester.widget<Text>(find.text('Canal Nord')).style?.fontSize, 24);
      expect(tester.widget<Text>(find.text('Les Sommets')).style?.fontSize, 24);
      expect(
        tester.widget<Text>(find.text('20:00 – 21:00')).style?.fontSize,
        20,
      );
    });

    testWidgets('cellule focalisée en blanc inversé, agrandie à 1.03', (
      tester,
    ) async {
      await pump(tester, grid(focused: true));
      final cell = cellOf('Les Sommets');
      expect(
        backgroundsOf(tester, cell),
        contains(VerreTheme.dark.colors.inverseBg),
      );
      expect(focusScaleOf(tester, cell), closeTo(1.03, 0.001));
    });

    testWidgets('cellule choisie non focalisée : voile blanc à 20 %', (
      tester,
    ) async {
      await pump(tester, grid(selected: true));
      final colors = VerreTheme.dark.colors;
      final backgrounds = backgroundsOf(tester, cellOf('Les Sommets'));
      expect(backgrounds, isNot(contains(colors.inverseBg)));
      expect(backgrounds, contains(colors.onMedia.withValues(alpha: 0.2)));
    });
  });
}
