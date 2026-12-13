import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/v_badge.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

void main() {
  group('VBadge TV (T09, .v-tv .v-badge)', () {
    testWidgets('32 px de haut, texte de 16 px', (tester) async {
      await tester.pumpWidget(
        verreHarness(formFactor: FormFactor.tv, const VBadge(label: '4K')),
      );
      expect(
        tester.getSize(find.byType(VBadge)).height,
        VerreMetrics.badgeHeightTv,
      );
      expect(
        tester.widget<Text>(find.text('4K')).style!.fontSize,
        VerreMetrics.badgeFontSizeTv,
      );
    });
  });

  setUpAll(loadInter);
  const colors = VerreTheme.dark;

  group('VBadge (US02, fiche Badges)', () {
    testWidgets('EN DIRECT : rouge live, capitales, lu en casse normale', (
      tester,
    ) async {
      await tester.pumpWidget(
        verreHarness(const VBadge(label: 'En direct', tone: VBadgeTone.live)),
      );
      expect(find.text('EN DIRECT'), findsOneWidget);
      expect(backgroundsOf(tester, find.byType(VBadge)), [
        colors.colors.live,
        colors.colors.onMedia,
      ]);
      expect(find.bySemanticsLabel('En direct'), findsOneWidget);
    });

    testWidgets('neutre sur surface-2, états en texte seul', (tester) async {
      await tester.pumpWidget(verreHarness(const VBadge(label: '4K')));
      expect(backgroundsOf(tester, find.byType(VBadge)), [
        colors.colors.surface2,
      ]);

      await tester.pumpWidget(
        verreHarness(const VBadge(label: 'Erreur', tone: VBadgeTone.danger)),
      );
      expect(backgroundsOf(tester, find.byType(VBadge)), isEmpty);
      expect(
        tester.widget<Text>(find.text('ERREUR')).style?.color,
        colors.colors.danger,
      );
    });

    testWidgets('hauteur 22 px, texte à 200 % sans débordement', (
      tester,
    ) async {
      await tester.pumpWidget(verreHarness(const VBadge(label: 'HD')));
      expect(tester.getSize(find.byType(VBadge)).height, 22);
      await tester.pumpWidget(
        verreHarness(
          const VBadge(label: 'Expire dans 5 j', tone: VBadgeTone.warning),
          textScale: 2,
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
