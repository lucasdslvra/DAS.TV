import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/v_episode.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';
import 'tv_test_helpers.dart';

void main() {
  setUpAll(loadInter);

  group('VEpisode (US07, fiche Episode)', () {
    Widget episode({
      VoidCallback? onPressed,
      String? seenLabel,
      double? progress,
      bool compact = false,
    }) => SizedBox(
      width: compact ? 360 : 900,
      child: VEpisode(
        title: '4. La frontière',
        meta: '45 min',
        description: 'Le convoi atteint la frontière au petit matin.',
        progress: progress,
        seenLabel: seenLabel,
        compact: compact,
        onPressed: onPressed ?? () {},
      ),
    );

    testWidgets('titre, durée, résumé ; « Vu » seulement si vu', (
      tester,
    ) async {
      await tester.pumpWidget(verreHarness(episode()));
      expect(find.text('4. La frontière'), findsOneWidget);
      expect(find.text('45 min'), findsOneWidget);
      expect(find.textContaining('Le convoi'), findsOneWidget);
      expect(find.text('Vu'), findsNothing);

      await tester.pumpWidget(
        verreHarness(episode(seenLabel: 'Vu', progress: 1)),
      );
      expect(find.text('Vu'), findsOneWidget);
    });

    testWidgets('tap, puis Entrée au clavier', (tester) async {
      var pressed = 0;
      await tester.pumpWidget(
        verreHarness(episode(onPressed: () => pressed++)),
      );
      await tester.tap(find.text('4. La frontière'));
      await tester.pump();
      expect(pressed, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(pressed, 2);
    });

    testWidgets('compact, texte à 200 % : pas de débordement', (tester) async {
      await tester.pumpWidget(
        verreHarness(episode(compact: true, seenLabel: 'Vu'), textScale: 2),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('VEpisode sur TV (T09, .v-tv .v-episode)', () {
    Widget tvEpisode() => SizedBox(
      width: 1400,
      child: VEpisode(
        title: '4. La frontière',
        meta: '45 min',
        description: 'Le convoi atteint la frontière au petit matin.',
        onPressed: () {},
      ),
    );

    testWidgets('titre de 28 px, sans filet ; focus surface-1, 1.03, liseré', (
      tester,
    ) async {
      await pumpTv(tester, tvEpisode());
      expect(
        tester.widget<Text>(find.text('4. La frontière')).style!.fontSize,
        VerreMetrics.episodeTitleFontSizeTv,
      );
      expect(tester.widget<Text>(find.text('45 min')).style!.fontSize, 24);
      final hasSeparator = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(VEpisode),
              matching: find.byType(DecoratedBox),
            ),
          )
          .any(
            (box) =>
                box.decoration is BoxDecoration &&
                (box.decoration as BoxDecoration).border is Border &&
                ((box.decoration as BoxDecoration).border! as Border)
                        .bottom
                        .color ==
                    VerreTheme.dark.colors.separator,
          );
      expect(hasSeparator, isFalse);
      expect(hasTvFocusRing(tester, find.byType(VEpisode)), isFalse);

      await pumpTv(tester, tvEpisode(), focused: true);
      expect(hasTvFocusRing(tester, find.byType(VEpisode)), isTrue);
      expect(
        backgroundsOf(tester, find.byType(VEpisode)),
        contains(VerreTheme.dark.colors.surface1),
      );
      expect(
        focusScaleOf(tester, find.byType(VEpisode)),
        closeTo(VerreMetrics.episodeFocusScaleTv, 1e-9),
      );
    });
  });

  testWidgets('miniature décodée à sa taille affichée (T11, ADR 0034)', (
    tester,
  ) async {
    setSurface(tester, const Size(1280, 800));
    final image = MemoryImage(Uint8List.fromList(const [0]));
    await tester.pumpWidget(
      verreHarness(
        SizedBox(
          width: 900,
          child: VEpisode(
            title: '4. La frontière',
            image: image,
            onPressed: () {},
          ),
        ),
      ),
    );
    final resized = tester.widget<Image>(find.byType(Image)).image;
    expect(resized, isA<ResizeImage>());
    expect((resized as ResizeImage).imageProvider, image);
    expect(resized.width, VerreMetrics.episodeThumbWidth.round());
  });
}
