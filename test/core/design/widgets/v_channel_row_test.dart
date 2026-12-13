import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/v_channel_logo.dart';
import 'package:dastv/core/design/widgets/v_channel_row.dart';
import 'package:dastv/core/design/widgets/v_focusable.dart';
import 'package:dastv/core/design/widgets/v_progress.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';
import 'tv_test_helpers.dart';

Widget _row({
  bool playing = false,
  bool card = false,
  bool separator = true,
  VoidCallback? onPressed,
  String? subtitle,
  double? progress,
}) => SizedBox(
  width: 400,
  child: VChannelRow(
    name: 'Canal Nord',
    logo: const VChannelLogo(name: 'Canal Nord'),
    playing: playing,
    card: card,
    showSeparator: separator,
    onPressed: onPressed,
    subtitle: subtitle,
    progress: progress,
    endTime: subtitle == null ? null : '21:10',
  ),
);

void main() {
  const colors = VerreTheme.dark;

  group('VChannelRow (US01, fiche Ligne de chaîne)', () {
    testWidgets('logo et nom ; programme et progression facultatifs', (
      tester,
    ) async {
      await tester.pumpWidget(verreHarness(_row()));
      expect(find.text('Canal Nord'), findsOneWidget);
      expect(find.byType(VChannelLogo), findsOneWidget);
      expect(find.byType(VProgress), findsNothing);

      await tester.pumpWidget(
        verreHarness(_row(subtitle: 'Journal du soir', progress: 0.7)),
      );
      expect(find.text('Journal du soir'), findsOneWidget);
      expect(find.text('21:10'), findsOneWidget);
      expect(find.byType(VProgress), findsOneWidget);
    });

    testWidgets('résultat de recherche : partie trouvée en accent, source à '
        'droite (US16)', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        verreHarness(
          const SizedBox(
            width: 400,
            child: VChannelRow(
              name: 'Canal Nord',
              logo: VChannelLogo(name: 'Canal Nord'),
              highlight: TextRange(start: 6, end: 10),
              trailing: 'Maison',
            ),
          ),
        ),
      );
      final name = tester.widget<Text>(find.text('Canal Nord'));
      final spans = (name.textSpan! as TextSpan).children!.cast<TextSpan>();
      expect([for (final span in spans) span.text], ['Canal ', 'Nord', '']);
      expect(spans[1].style!.color, colors.colors.accent);
      expect(spans[0].style, isNull);
      expect(find.text('Maison'), findsOneWidget);
      expect(
        semanticsOf(tester, find.byType(VChannelRow)).label,
        allOf(contains('Canal Nord'), contains('Maison')),
      );
      semantics.dispose();
    });

    testWidgets('plage hors du nom ignorée', (tester) async {
      await tester.pumpWidget(
        verreHarness(
          const SizedBox(
            width: 400,
            child: VChannelRow(
              name: 'Canal',
              logo: VChannelLogo(name: 'Canal'),
              highlight: TextRange(start: 2, end: 40),
            ),
          ),
        ),
      );
      final name = tester.widget<Text>(find.text('Canal'));
      expect((name.textSpan! as TextSpan).children, isNull);
    });

    testWidgets('chaîne en lecture : nom en accent', (tester) async {
      await tester.pumpWidget(verreHarness(_row(playing: true)));
      expect(
        tester.widget<Text>(find.text('Canal Nord')).style!.color,
        colors.colors.accent,
      );
    });

    testWidgets('filet séparateur, sauf dernière ligne et variante carte', (
      tester,
    ) async {
      Border? border() => tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(VChannelRow),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => (box.decoration as BoxDecoration).border)
          .whereType<Border>()
          .firstOrNull;

      await tester.pumpWidget(verreHarness(_row()));
      expect(border()!.bottom.color, colors.colors.separator);
      await tester.pumpWidget(verreHarness(_row(separator: false)));
      expect(border(), isNull);
      await tester.pumpWidget(verreHarness(_row(card: true)));
      expect(border(), isNull);
    });

    testWidgets('carte : fond surface-1 au focus, sans agrandissement', (
      tester,
    ) async {
      await tester.pumpWidget(
        verreHarness(VFocusPreview(child: _row(card: true, onPressed: () {}))),
      );
      await tester.pumpAndSettle();
      expect(
        backgroundsOf(tester, find.byType(VChannelRow)),
        contains(colors.colors.surface1),
      );
      expect(focusScaleOf(tester, find.byType(VChannelRow)), 1);
    });

    testWidgets('appui et libellé sémantique', (tester) async {
      var pressed = 0;
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(verreHarness(_row(onPressed: () => pressed++)));
      await tester.tap(find.byType(VChannelRow));
      expect(pressed, 1);
      expect(
        semanticsOf(tester, find.byType(VChannelRow)).label,
        contains('Canal Nord'),
      );
      semantics.dispose();
    });
  });

  group('VChannelRow sur TV (T09, .v-tv .v-channel-row)', () {
    Widget tvRow() => SizedBox(
      width: 900,
      child: VChannelRow(
        name: 'Canal Nord',
        logo: const VChannelLogo(name: 'Canal Nord'),
        subtitle: 'Le journal',
        endTime: '21:10',
        progress: 0.5,
        onPressed: () {},
      ),
    );

    testWidgets('nom de 26 px, programme de 22 px, sans filet', (tester) async {
      await pumpTv(tester, tvRow());
      expect(
        tester.widget<Text>(find.text('Canal Nord')).style!.fontSize,
        VerreMetrics.channelRowNameFontSizeTv,
      );
      expect(
        tester.widget<Text>(find.text('Le journal')).style!.fontSize,
        VerreMetrics.channelRowProgramFontSizeTv,
      );
      // Ligne au repos : ni fond ni filet.
      final row =
          tester
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: find.byType(VChannelRow),
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as BoxDecoration;
      expect(row.color, isNull);
      expect(row.border, isNull);
    });

    testWidgets('focus : blanc inversé, textes secondaires à 72 %, 1.04', (
      tester,
    ) async {
      await pumpTv(tester, tvRow(), focused: true);
      expect(
        backgroundsOf(tester, find.byType(VChannelRow)),
        contains(colors.colors.inverseBg),
      );
      expect(
        tester.widget<Text>(find.text('Canal Nord')).style!.color,
        colors.colors.inverseText,
      );
      expect(
        tester.widget<Text>(find.text('Le journal')).style!.color,
        colors.colors.inverseText.withValues(
          alpha: VerreMetrics.tvInverseSecondaryOpacity,
        ),
      );
      expect(
        focusScaleOf(tester, find.byType(VChannelRow)),
        closeTo(VerreMetrics.channelRowFocusScaleTv, 1e-9),
      );
      // Progression en blanc inversé, pas la VProgress du thème.
      expect(find.byType(VProgress), findsNothing);
    });
  });
}
