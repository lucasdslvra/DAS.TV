import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/v_channel_tile.dart';
import 'package:dastv/core/design/widgets/v_rail.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';
import 'tv_test_helpers.dart';

void main() {
  setUpAll(loadInter);

  var built = <int>{};
  var mores = 0;

  setUp(() {
    built = {};
    mores = 0;
  });

  Widget rail({int count = 30, double? gap}) => VRail(
    title: 'Chaînes favorites',
    moreLabel: 'Tout voir',
    onMore: () => mores++,
    previousLabel: 'Voir les précédents',
    nextLabel: 'Voir les suivants',
    gap: gap,
    itemCount: count,
    prototypeItem: const VChannelTile(name: 'A', onPressed: null),
    itemBuilder: (context, index) {
      built.add(index);
      return VChannelTile(name: 'Canal $index', onPressed: () {});
    },
  );

  /// Tuile visible n° [index] (le prototype invisible est écarté).
  Finder tile(int index) => find.byWidgetPredicate(
    (widget) => widget is VChannelTile && widget.name == 'Canal $index',
  );

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    FormFactor formFactor = FormFactor.desktop,
    double textScale = 1,
  }) async {
    setSurface(
      tester,
      formFactor == FormFactor.mobile
          ? const Size(390, 844)
          : const Size(1280, 800),
    );
    await tester.pumpWidget(
      verreHarness(
        Align(alignment: Alignment.topCenter, child: child),
        formFactor: formFactor,
        textScale: textScale,
        center: false,
      ),
    );
  }

  group('VRail (US14, fiche Rangée)', () {
    testWidgets('PC : titre et cartes à 48 px du bord, écart réglable', (
      tester,
    ) async {
      await pump(tester, rail(gap: 18));
      expect(tester.getRect(find.text('Chaînes favorites')).left, 48);
      final first = tester.getRect(tile(0));
      final second = tester.getRect(tile(1));
      expect(first.left, 48);
      expect(second.left - first.right, 18);
    });

    testWidgets('mobile : marges de 20 px, écart de 12 px par défaut', (
      tester,
    ) async {
      await pump(tester, rail(), formFactor: FormFactor.mobile);
      expect(tester.getRect(find.text('Chaînes favorites')).left, 20);
      final first = tester.getRect(tile(0));
      final second = tester.getRect(tile(1));
      expect(first.left, 20);
      expect(second.left - first.right, 12);
    });

    testWidgets('cartes construites à la demande', (tester) async {
      await pump(tester, rail(count: 500));
      expect(built.length, lessThan(20));
    });

    testWidgets('titre en-tête ; « Tout voir » au clic', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester, rail());
      expect(
        tester.getSemantics(find.text('Chaînes favorites')),
        matchesSemantics(label: 'Chaînes favorites', isHeader: true),
      );
      await tester.tap(find.text('Tout voir'));
      expect(mores, 1);
      handle.dispose();
    });

    testWidgets('le clavier parcourt les cartes et fait défiler la rangée', (
      tester,
    ) async {
      await pump(tester, rail());
      // « Tout voir », puis les cartes.
      for (var i = 0; i < 12; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
      }
      final focused = FocusManager.instance.primaryFocus!.context!;
      final focusedTile = focused.findAncestorWidgetOfExactType<VChannelTile>();
      expect(focusedTile?.name, 'Canal 10');
      expect(tester.getRect(tile(10)).right, lessThanOrEqualTo(1280));
    });

    testWidgets('texte agrandi à 200 % : la rangée grandit sans déborder', (
      tester,
    ) async {
      await pump(tester, rail());
      final height = tester.getSize(find.byType(VRail)).height;
      await pump(tester, rail(), textScale: 2);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(VRail)).height, greaterThan(height));
      // Chaque tuile tient dans la rangée.
      final railBottom = tester.getRect(find.byType(VRail)).bottom;
      expect(tester.getRect(tile(0)).bottom, lessThanOrEqualTo(railBottom));
    });
  });

  group('VRail sur TV (T09, .v-tv .v-rail)', () {
    testWidgets('titre tv-title, lien de 22 px, 36 px entre les cartes', (
      tester,
    ) async {
      await pumpTv(tester, SizedBox(width: 1700, child: rail(gap: 10)));
      expect(
        tester.widget<Text>(find.text('Chaînes favorites')).style!.fontSize,
        VerreTheme.dark.text.tvTitle.fontSize,
      );
      expect(
        tester.widget<Text>(find.text('Tout voir')).style!.fontSize,
        VerreMetrics.sectionMoreFontSizeTv,
      );
      final first = tester.getTopRight(tile(0)).dx;
      final second = tester.getTopLeft(tile(1)).dx;
      expect(second - first, VerreMetrics.railGapTv);
    });
  });
}
