import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/tokens/verre_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

void main() {
  const space = VerreSpacing.standard;
  const effects = VerreEffects.standard;

  group('FormFactor (T02, charte « Adapter aux écrans »)', () {
    test('mobile sous 600 px de petit côté, PC au-delà', () {
      expect(FormFactor.fromSize(const Size(390, 844)), FormFactor.mobile);
      expect(FormFactor.fromSize(const Size(599, 900)), FormFactor.mobile);
      expect(FormFactor.fromSize(const Size(600, 900)), FormFactor.desktop);
      expect(FormFactor.fromSize(const Size(1280, 800)), FormFactor.desktop);
    });

    test('un téléphone en paysage (lecteur) reste mobile', () {
      expect(FormFactor.fromSize(const Size(844, 390)), FormFactor.mobile);
    });

    test('la TV est injectée, pas déduite de la taille', () {
      expect(FormFactor.fromSize(const Size(1920, 1080)), FormFactor.desktop);
      expect(
        FormFactor.fromSize(const Size(960, 540), isTv: true),
        FormFactor.tv,
      );
    });

    test('marges : space-5, space-12, space-tv', () {
      expect(FormFactor.mobile.pageMargin(space), 20);
      expect(FormFactor.desktop.pageMargin(space), 48);
      expect(FormFactor.tv.pageMargin(space), 96);
    });

    test('cartes 16:9 : 240, 320 et 420 px', () {
      expect(FormFactor.mobile.mediaCardWidth, 240);
      expect(FormFactor.desktop.mediaCardWidth, 320);
      expect(FormFactor.tv.mediaCardWidth, 420);
    });

    test('affiches : grille de 3 colonnes, 160 et 220 px', () {
      expect(FormFactor.mobile.posterColumns, 3);
      expect(FormFactor.mobile.posterWidth, isNull);
      expect(FormFactor.desktop.posterWidth, 160);
      expect(FormFactor.tv.posterWidth, 220);
      expect(FormFactor.tv.posterColumns, isNull);
    });

    test('hero : carte vedette 176 px, 640 px, plein écran', () {
      expect(FormFactor.mobile.heroHeight, 176);
      expect(FormFactor.desktop.heroHeight, 640);
      expect(FormFactor.tv.heroHeight, isNull);
    });

    test('focus : 1.05, 1.08 et toujours visible sur TV', () {
      expect(FormFactor.desktop.focusScale(effects), 1.05);
      expect(FormFactor.mobile.focusScale(effects), 1.05);
      expect(FormFactor.tv.focusScale(effects), 1.08);
      expect(FormFactor.tv.alwaysShowsFocus, isTrue);
      expect(FormFactor.desktop.alwaysShowsFocus, isFalse);
      expect(FormFactor.tv.usesTvTypography, isTrue);
      expect(FormFactor.mobile.usesTvTypography, isFalse);
    });

    testWidgets('of() suit la fenêtre, VerreLayout l\'impose', (tester) async {
      late FormFactor detected;
      final probe = Builder(
        builder: (context) {
          detected = FormFactor.of(context);
          return const SizedBox();
        },
      );

      setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(verreHarness(probe));
      expect(detected, FormFactor.mobile);

      setSurface(tester, const Size(1280, 800));
      await tester.pumpWidget(verreHarness(probe));
      expect(detected, FormFactor.desktop);

      await tester.pumpWidget(verreHarness(probe, formFactor: FormFactor.tv));
      expect(detected, FormFactor.tv);
    });
  });
}
