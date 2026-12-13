import 'package:dastv/core/design/layout/v_tv_viewport.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

void main() {
  group('Surface TV 1920 × 1080 (T09)', () {
    for (final (name, screen) in [
      ('720p', Size(1280, 720)),
      ('1080p en dp (densité 2)', Size(960, 540)),
      ('1080p', Size(1920, 1080)),
      ('4K', Size(3840, 2160)),
    ]) {
      testWidgets('$name : 1920 × 1080 logiques, à l\'échelle de l\'écran', (
        tester,
      ) async {
        setSurface(tester, screen);
        late Size seen;
        await tester.pumpWidget(
          verreHarness(
            VTvViewport(
              child: Builder(
                builder: (context) {
                  seen = MediaQuery.sizeOf(context);
                  return const SizedBox.expand(key: Key('surface'));
                },
              ),
            ),
            center: false,
          ),
        );
        expect(seen, VTvViewport.canvas);
        // La surface remplit l'écran : même rapport 16:9.
        final rect = tester.getRect(find.byKey(const Key('surface')));
        expect(rect.width, moreOrLessEquals(screen.width));
        expect(rect.height, moreOrLessEquals(screen.height));
      });
    }

    testWidgets('un écran d\'un autre rapport garde des bandes sur les côtés', (
      tester,
    ) async {
      setSurface(tester, const Size(2000, 1080));
      await tester.pumpWidget(
        verreHarness(
          const VTvViewport(child: SizedBox.expand(key: Key('surface'))),
          center: false,
        ),
      );
      final rect = tester.getRect(find.byKey(const Key('surface')));
      expect(rect.size, const Size(1920, 1080));
      expect(rect.left, 40);
    });

    test('échelle : la plus petite des deux', () {
      expect(VTvViewport.scaleFor(const Size(960, 540)), 0.5);
      expect(VTvViewport.scaleFor(const Size(3840, 2400)), 2);
    });
  });
}
