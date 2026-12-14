import 'package:dastv/core/design/layout/image_sizing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('images décodées à la taille affichée (T11, ADR 0034)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    late int thumb;
    late int screen;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          thumb = imageCacheWidth(context, 220);
          screen = screenImageCacheWidth(context);
          return const SizedBox();
        },
      ),
    );
    // 220 px logiques à la densité 2 ; l'écran : son plus grand côté.
    expect(thumb, 440);
    expect(screen, 1920);
  });
}
