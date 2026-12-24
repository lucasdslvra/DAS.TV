import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/v_channel_logo.dart';
import 'package:dastv/core/design/widgets/v_channel_tile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

void main() {
  setUpAll(loadInter);

  const verre = VerreTheme.dark;

  group('VChannelTile (US14, fiche Tuile de chaîne)', () {
    testWidgets('PC : 210 px, surface 16:9 de 118 px, nom en dessous', (
      tester,
    ) async {
      await tester.pumpWidget(
        verreHarness(
          VChannelTile(name: 'Canal Nord', onPressed: () {}),
          formFactor: FormFactor.desktop,
        ),
      );
      expect(tester.getSize(find.byType(VChannelTile)).width, 210);
      final art = tester.getSize(find.byType(VChannelLogoArt));
      expect(art.width, 210 - 2);
      expect(art.height, closeTo((210 - 2) * 9 / 16, 0.01));
      // Sans logo : le nom écrit dans la surface, et la ligne de titre.
      expect(find.text('Canal Nord'), findsNWidgets(2));
    });

    testWidgets('mobile : 150 px de large', (tester) async {
      await tester.pumpWidget(
        verreHarness(
          VChannelTile(name: 'Canal Nord', onPressed: () {}),
          formFactor: FormFactor.mobile,
        ),
      );
      expect(tester.getSize(find.byType(VChannelTile)).width, 150);
    });

    testWidgets('surface : surface-1, liseré séparateur, rayon lg', (
      tester,
    ) async {
      await tester.pumpWidget(
        verreHarness(VChannelTile(name: 'Canal Nord', onPressed: () {})),
      );
      final box = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      final decoration = box.decoration! as BoxDecoration;
      expect(decoration.color, verre.colors.surface1);
      expect((decoration.border! as Border).top.color, verre.colors.separator);
      expect(decoration.borderRadius, BorderRadius.circular(verre.radius.lg));
      expect(decoration.boxShadow, isNull);
    });

    testWidgets('focus clavier : la tuile grandit, la surface se soulève', (
      tester,
    ) async {
      await tester.pumpWidget(
        verreHarness(
          VChannelTile(name: 'Canal Nord', onPressed: () {}),
          formFactor: FormFactor.desktop,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(
        focusScaleOf(tester, find.byType(VChannelTile)),
        closeTo(verre.effects.focusScale, 0.001),
      );
      final box = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      expect((box.decoration! as BoxDecoration).boxShadow, verre.shadows.focus);
    });

    testWidgets('Entrée lance la chaîne ; nom annoncé comme bouton', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var pressed = 0;
      await tester.pumpWidget(
        verreHarness(
          VChannelTile(name: 'Canal Nord', onPressed: () => pressed++),
        ),
      );
      expect(
        semanticsOf(tester, find.byType(VChannelTile)),
        matchesSemantics(
          label: 'Canal Nord',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(pressed, 1);
      handle.dispose();
    });

    testWidgets('texte agrandi à 200 % : pas de débordement', (tester) async {
      await tester.pumpWidget(
        verreHarness(
          VChannelTile(
            name: 'Découverte HD et une suite bien trop longue',
            onPressed: () {},
          ),
          textScale: 2,
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('TV : aucun texte sous 22 px', (tester) async {
    setSurface(tester, const Size(1920, 1080));
    await tester.pumpWidget(
      verreHarness(
        VChannelTile(
          name: 'Canal Nord',
          title: 'Journal du soir',
          progress: 0.4,
          endTime: '20:30',
          onPressed: () {},
        ),
        formFactor: FormFactor.tv,
      ),
    );
    for (final text in ['Journal du soir', '20:30']) {
      expect(
        tester.widget<Text>(find.text(text)).style!.fontSize,
        greaterThanOrEqualTo(22),
        reason: text,
      );
    }
    expect(tester.takeException(), isNull);
  });
}
