import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/widgets/v_focusable.dart';
import 'package:dastv/core/design/widgets/v_poster.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';
import 'tv_test_helpers.dart';

void main() {
  setUpAll(loadInter);

  group('VPoster (US06, fiche Poster)', () {
    testWidgets(
      'légende à hauteur de ligne imposée : un titre dans une autre écriture '
      'ne déborde pas de la case',
      (tester) async {
        await tester.pumpWidget(
          verreHarness(
            Center(
              child: SizedBox(
                width: 160,
                child: VPoster(
                  title: '서울의 밤 : 라이브',
                  subtitle: 'Film · 2026',
                  caption: true,
                  fluid: true,
                  onPressed: () {},
                ),
              ),
            ),
          ),
        );
        // Les deux lignes de la légende (sans image, le titre est aussi
        // écrit dans l'affiche, sur plusieurs lignes).
        final texts = tester
            .widgetList<Text>(
              find.descendant(
                of: find.byType(VPoster),
                matching: find.byType(Text),
              ),
            )
            .where((text) => text.maxLines == 1);
        expect(texts.map((text) => text.data), ['서울의 밤 : 라이브', 'Film · 2026']);
        for (final text in texts) {
          expect(text.strutStyle?.forceStrutHeight, isTrue, reason: text.data);
        }
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('intérêt : survol, focus, appui ; un glissement ne compte '
        'pas, le tap ouvre toujours', (tester) async {
      final intents = <VPosterIntent>[];
      var opened = 0;
      await tester.pumpWidget(
        verreHarness(
          Center(
            child: VPoster(
              title: 'Le Dernier Phare',
              onPressed: () => opened++,
              onIntent: intents.add,
            ),
          ),
        ),
      );
      final center = tester.getCenter(find.byType(VPoster));

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(center);
      await tester.pump();
      expect(intents, [VPosterIntent.hover]);
      await mouse.moveTo(Offset.zero);
      await tester.pump();

      intents.clear();
      final drag = await tester.startGesture(center);
      await drag.moveBy(const Offset(0, 60));
      await tester.pump(const Duration(milliseconds: 200));
      await drag.up();
      await tester.pump();
      expect(intents, isEmpty);

      await tester.tap(find.byType(VPoster));
      await tester.pump();
      expect(intents, [VPosterIntent.press]);
      expect(opened, 1);

      intents.clear();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(intents, [VPosterIntent.focus]);
    });
  });

  group('VPoster sur TV (T09, .v-tv .v-poster)', () {
    Widget poster() => VPoster(title: 'Les Sommets', onPressed: () {});

    testWidgets('220 px, titre de 26 px ; liseré blanc au focus seulement', (
      tester,
    ) async {
      await pumpTv(tester, poster());
      expect(tester.getSize(find.byType(VPoster)).width, 220);
      expect(
        tester.widget<Text>(find.text('Les Sommets')).style!.fontSize,
        VerreMetrics.posterTitleFontSizeTv,
      );
      expect(hasTvFocusRing(tester, find.byType(VPoster)), isFalse);

      await pumpTv(tester, poster(), focused: true);
      expect(hasTvFocusRing(tester, find.byType(VPoster)), isTrue);
      expect(focusScaleOf(tester, find.byType(VPoster)), closeTo(1.08, 1e-9));
    });

    testWidgets('pas de liseré au focus hors TV', (tester) async {
      await tester.pumpWidget(
        verreHarness(
          VFocusPreview(child: poster()),
          formFactor: FormFactor.desktop,
        ),
      );
      await tester.pumpAndSettle();
      expect(hasTvFocusRing(tester, find.byType(VPoster)), isFalse);
    });
  });
}
