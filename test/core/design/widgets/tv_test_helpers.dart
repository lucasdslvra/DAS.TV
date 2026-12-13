import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/widgets/v_focusable.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

/// Pose [child] en TV (`VerreLayout`), en haut à gauche d'une surface
/// 1920 × 1080 ; [focused] force l'état focalisé (`.is-focused`).
Future<void> pumpTv(
  WidgetTester tester,
  Widget child, {
  bool focused = false,
}) async {
  setSurface(tester, const Size(1920, 1080));
  await tester.pumpWidget(
    verreHarness(
      Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.all(48),
          child: focused ? VFocusPreview(child: child) : child,
        ),
      ),
      formFactor: FormFactor.tv,
      center: false,
    ),
  );
  await tester.pumpAndSettle();
}

/// Le liseré blanc de 4 px de la fiche Focus TV est-il peint sous [finder] ?
bool hasTvFocusRing(WidgetTester tester, Finder finder) => tester
    .widgetList<DecoratedBox>(
      find.descendant(of: finder, matching: find.byType(DecoratedBox)),
    )
    .any(
      (box) => switch (box.decoration) {
        BoxDecoration(border: final Border border) =>
          border.top.color == VerreMetrics.tvFocusRingColor &&
              border.top.width == VerreMetrics.tvFocusRingWidth,
        _ => false,
      },
    );
