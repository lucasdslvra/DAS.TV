import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/v_badge.dart';
import 'package:dastv/core/design/widgets/v_button.dart';
import 'package:dastv/core/design/widgets/v_hero.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';
import 'tv_test_helpers.dart';

void main() {
  setUpAll(loadInter);

  const placeholderKey = Key('logo');

  Widget hero({Widget? art, Widget? topBar}) => VHero(
    title: 'Canal Nord',
    badge: const VBadge(label: 'En direct', tone: VBadgeTone.live),
    eyebrow: 'Généralistes',
    art: art,
    topBar: topBar,
    placeholder: const SizedBox.expand(key: placeholderKey),
    actions: [VButton(label: 'Regarder', onPressed: () {})],
  );

  Color titleColor(WidgetTester tester) =>
      tester.widget<Text>(find.text('Canal Nord')).style!.color!;

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(1440, 900),
    Brightness brightness = Brightness.dark,
    double textScale = 1,
  }) async {
    setSurface(tester, size);
    await tester.pumpWidget(
      verreHarness(
        child,
        formFactor: FormFactor.desktop,
        brightness: brightness,
        textScale: textScale,
        center: false,
      ),
    );
  }

  group('VHero (US14, fiche Hero)', () {
    testWidgets('PC : 640 px de haut, contenu à 48 px du bord et 96 px du '
        'bas', (tester) async {
      await pump(tester, hero());
      expect(tester.getSize(find.byType(VHero)).height, 640);
      final button = tester.getRect(find.byType(VButton));
      expect(button.left, 48);
      expect(640 - button.bottom, 96);
      expect(find.text('GÉNÉRALISTES'), findsOneWidget);
    });

    testWidgets('titre annoncé comme en-tête', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester, hero());
      expect(
        tester.getSemantics(find.text('Canal Nord')),
        matchesSemantics(label: 'Canal Nord', isHeader: true),
      );
      handle.dispose();
    });

    testWidgets('sans image : surface-1, couleurs du thème, logo à droite', (
      tester,
    ) async {
      for (final brightness in Brightness.values) {
        final verre = VerreTheme.of(brightness);
        await pump(tester, hero(), brightness: brightness);
        // Fin de la transition de thème de MaterialApp.
        await tester.pumpAndSettle();
        expect(titleColor(tester), verre.colors.textPrimary);
        expect(find.byKey(placeholderKey), findsOneWidget);
        expect(
          tester.getRect(find.byKey(placeholderKey)).left,
          greaterThan(48 + 580),
        );
        expect(
          tester
              .widgetList<ColoredBox>(
                find.descendant(
                  of: find.byType(VHero),
                  matching: find.byType(ColoredBox),
                ),
              )
              .map((box) => box.color),
          contains(verre.colors.surface1),
        );
      }
    });

    testWidgets('fenêtre étroite : pas de logo', (tester) async {
      await pump(tester, hero(), size: const Size(800, 900));
      expect(find.byKey(placeholderKey), findsNothing);
    });

    testWidgets('avec image : texte on-media, même en thème clair', (
      tester,
    ) async {
      await pump(
        tester,
        hero(art: const ColoredBox(color: Color(0xFF1A2332))),
        brightness: Brightness.light,
      );
      expect(titleColor(tester), VerreTheme.light.colors.onMedia);
      expect(find.byKey(placeholderKey), findsNothing);
    });

    testWidgets('barre posée en haut du hero', (tester) async {
      const bar = SizedBox(key: Key('bar'), height: 80);
      await pump(tester, hero(topBar: bar));
      expect(tester.getRect(find.byKey(const Key('bar'))).top, 0);
    });

    testWidgets('texte agrandi à 200 % : le hero s\'allonge sans déborder', (
      tester,
    ) async {
      await pump(
        tester,
        SingleChildScrollView(child: hero()),
        size: const Size(1280, 800),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(VHero)).height,
        greaterThanOrEqualTo(640),
      );
    });
  });

  group('VHero sur TV (T09, .v-tv .v-hero)', () {
    testWidgets('titre tv-display, marges space-tv, description de 28 px', (
      tester,
    ) async {
      await pumpTv(
        tester,
        SizedBox(
          width: 1600,
          height: 900,
          child: VHero(
            title: 'Canal Nord',
            eyebrow: 'Généralistes',
            description: 'Le journal du soir.',
            actions: [VButton(label: 'Regarder', onPressed: () {})],
          ),
        ),
      );
      final text = VerreTheme.dark.text;
      expect(
        tester.widget<Text>(find.text('Canal Nord')).style!.fontSize,
        text.tvDisplay.fontSize,
      );
      expect(
        tester.widget<Text>(find.text('Le journal du soir.')).style!.fontSize,
        VerreMetrics.heroDescFontSizeTv,
      );
      expect(
        tester.widget<Text>(find.text('GÉNÉRALISTES')).style!.fontSize,
        VerreMetrics.heroEyebrowFontSizeTv,
      );
      final heroLeft = tester.getTopLeft(find.byType(VHero)).dx;
      expect(
        tester.getTopLeft(find.text('Canal Nord')).dx - heroLeft,
        VerreTheme.dark.space.tv,
      );
    });
  });
}
