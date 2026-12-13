import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/widgets/v_focusable.dart';
import 'package:dastv/core/design/widgets/v_media_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';
import 'tv_test_helpers.dart';

void main() {
  setUpAll(loadInter);

  Widget card() => VMediaCard(
    title: 'Les Sommets',
    meta: 'S1 · É4',
    trailing: '18 min restantes',
    progress: 0.4,
    onPressed: () {},
  );

  group('VMediaCard sur TV (T09, .v-tv .v-media-card)', () {
    testWidgets('420 px, titre de 30 px, méta de 22 px', (tester) async {
      await pumpTv(tester, card());
      expect(tester.getSize(find.byType(VMediaCard)).width, 420);
      expect(
        tester.widget<Text>(find.text('Les Sommets')).style!.fontSize,
        VerreMetrics.mediaCardOverlayTitleFontSizeTv,
      );
      expect(
        tester.widget<Text>(find.text('S1 · É4')).style!.fontSize,
        VerreMetrics.mediaCardMetaFontSizeTv,
      );
    });

    testWidgets('focus : 1.08 et liseré blanc de 4 px autour de l\'image', (
      tester,
    ) async {
      await pumpTv(tester, card());
      expect(hasTvFocusRing(tester, find.byType(VMediaCard)), isFalse);

      await pumpTv(tester, card(), focused: true);
      expect(hasTvFocusRing(tester, find.byType(VMediaCard)), isTrue);
      expect(
        focusScaleOf(tester, find.byType(VMediaCard)),
        closeTo(VerreMetrics.tvFocusScale, 1e-9),
      );
    });

    testWidgets('hors TV : 320 px et pas de liseré', (tester) async {
      await tester.pumpWidget(
        verreHarness(
          VFocusPreview(child: card()),
          formFactor: FormFactor.desktop,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(VMediaCard)).width, 320);
      expect(hasTvFocusRing(tester, find.byType(VMediaCard)), isFalse);
    });
  });
}
