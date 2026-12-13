import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/v_progress.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

void main() {
  group('VProgress TV (T09, .v-tv .v-progress)', () {
    testWidgets('5 px quelle que soit la taille', (tester) async {
      await tester.pumpWidget(
        verreHarness(
          formFactor: FormFactor.tv,
          const SizedBox(width: 200, child: VProgress(value: 0.5)),
        ),
      );
      expect(
        tester.getSize(find.byType(VProgress)).height,
        VerreMetrics.progressHeightTv,
      );
    });
  });

  const colors = VerreTheme.dark;

  group('VProgress (US01, fiche Progression)', () {
    testWidgets('hauteurs 3, 4 et 5 px', (tester) async {
      for (final (size, height) in [
        (VProgressSize.small, VerreMetrics.progressHeight),
        (VProgressSize.medium, VerreMetrics.progressHeightMd),
        (VProgressSize.large, VerreMetrics.progressHeightLg),
      ]) {
        await tester.pumpWidget(
          verreHarness(
            SizedBox(width: 200, child: VProgress(value: 0.5, size: size)),
          ),
        );
        expect(tester.getSize(find.byType(VProgress)).height, height);
      }
    });

    testWidgets('remplissage proportionnel, accent pour l\'import', (
      tester,
    ) async {
      await tester.pumpWidget(
        verreHarness(
          const SizedBox(
            width: 200,
            child: VProgress(value: 0.72, tone: VProgressTone.accent),
          ),
        ),
      );
      final fill = tester.widget<FractionallySizedBox>(
        find.byType(FractionallySizedBox),
      );
      expect(fill.widthFactor, 0.72);
      expect(
        backgroundsOf(tester, find.byType(VProgress)),
        containsAll([colors.colors.progressTrack, colors.colors.accent]),
      );
    });

    testWidgets('valeur bornée et annoncée en pourcentage', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        verreHarness(
          const SizedBox(
            width: 200,
            child: VProgress(value: 1.4, semanticLabel: 'Import'),
          ),
        ),
      );
      final fill = tester.widget<FractionallySizedBox>(
        find.byType(FractionallySizedBox),
      );
      expect(fill.widthFactor, 1);
      final node = tester.getSemantics(find.byType(VProgress));
      expect(node.label, 'Import');
      expect(node.value, '100 %');
      semantics.dispose();
    });
  });
}
