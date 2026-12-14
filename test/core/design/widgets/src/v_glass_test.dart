import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/src/v_glass.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../verre_harness.dart';

void main() {
  Widget glass() => const SizedBox(
    width: 200,
    height: 80,
    child: VGlass(
      borderRadius: BorderRadius.all(Radius.circular(16)),
      child: SizedBox.expand(),
    ),
  );

  Color? fill(WidgetTester tester) {
    final box = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(VGlass),
        matching: find.byType(DecoratedBox),
      ),
    );
    return (box.decoration as BoxDecoration).color;
  }

  testWidgets('verre normal : flou de l\'arrière-plan, teinte `glass`', (
    tester,
  ) async {
    await tester.pumpWidget(verreHarness(glass()));
    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(fill(tester), VerreTheme.dark.colors.glass);
  });

  testWidgets('effets réduits (T11) : sans flou, fond `glass-strong`', (
    tester,
  ) async {
    await tester.pumpWidget(verreHarness(glass(), reducedEffects: true));
    expect(find.byType(BackdropFilter), findsNothing);
    expect(fill(tester), VerreTheme.dark.colors.glassStrong);
  });
}
