import 'dart:convert';
import 'dart:io';

import 'package:dastv/app/app.dart';
import 'package:dastv/core/design/theme/verre_context.dart';
import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/theme/verre_theme_data.dart';
import 'package:dastv/core/design/tokens/verre_tokens.g.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_harness.dart';
import '../verre_harness.dart';

Future<VerreTheme> _verreIn(WidgetTester tester, Brightness brightness) async {
  late VerreTheme theme;
  await tester.pumpWidget(
    verreHarness(
      Builder(
        builder: (context) {
          theme = context.verre;
          return const SizedBox();
        },
      ),
      brightness: brightness,
    ),
  );
  return theme;
}

void main() {
  group('VerreTheme (T02)', () {
    testWidgets('context.verre expose le thème sombre', (tester) async {
      final verre = await _verreIn(tester, Brightness.dark);
      expect(verre.brightness, Brightness.dark);
      expect(verre.colors.bg, const Color(0xFF0A0A0C));
      expect(verre.colors.inverseBg, const Color(0xFFF5F5F7));
      expect(verre.colors.accent, const Color(0xFF0A84FF));
      expect(verre.shadows.focus.first.color, const Color(0x8C000000));
    });

    testWidgets('context.verre expose le thème clair', (tester) async {
      final verre = await _verreIn(tester, Brightness.light);
      expect(verre.brightness, Brightness.light);
      expect(verre.colors.bg, const Color(0xFFF5F5F7));
      expect(verre.colors.inverseBg, const Color(0xFF1D1D1F));
      expect(verre.colors.accent, const Color(0xFF0066CC));
      expect(verre.shadows.focus.first.color, const Color(0x2E000000));
    });

    test('couleurs et ombres changent avec le thème, le reste est commun', () {
      const dark = VerreTheme.dark;
      const light = VerreTheme.light;
      expect(dark.colors.byName.keys, light.colors.byName.keys);
      expect(dark.colors.byName, hasLength(22));
      expect(dark.colors.live, light.colors.live);
      expect(dark.colors.onMedia, const Color(0xFFFFFFFF));
      expect(dark.colors.progressFill, dark.colors.textPrimary);
      expect(light.colors.progressFill, light.colors.textPrimary);
      expect(identical(dark.text, light.text), isTrue);
      expect(identical(dark.space, light.space), isTrue);
    });

    test('expose typographie, espacements, rayons, flous et durées', () {
      const verre = VerreTheme.dark;
      expect(verre.text.byName, hasLength(16));
      // `tv-headline` (30/38, 600), ajouté par T09.
      final headline = verre.text.byName['tv-headline']!;
      expect(headline.fontSize, 30);
      expect(headline.fontWeight, FontWeight.w600);
      expect(headline.height! * headline.fontSize!, closeTo(38, 0.01));
      expect(verre.text.display.fontSize, 60);
      expect(verre.text.tvCaption.fontSize, 24);
      expect(verre.text.label.letterSpacing, closeTo(0.44, 0.001));
      expect(verre.space.s5, 20);
      expect(verre.space.s12, 48);
      expect(verre.space.tv, 96);
      expect(verre.radius.full, 999);
      expect(verre.radius.xl, 22);
      expect(verre.effects.blurGlass, 24);
      expect(verre.effects.blurBar, 30);
      expect(verre.effects.focusScale, 1.05);
      expect(verre.effects.durationFocus, const Duration(milliseconds: 200));
      expect(verre.shadows.float, hasLength(1));
    });

    test('lerp rejoint chaque thème à ses extrémités', () {
      const dark = VerreTheme.dark;
      const light = VerreTheme.light;
      expect(dark.lerp(light, 0).colors.bg, dark.colors.bg);
      expect(dark.lerp(light, 1).colors.bg, light.colors.bg);
      expect(dark.lerp(light, 1).brightness, Brightness.light);
      expect(dark.lerp(null, 0.5), same(dark));
    });

    test('buildVerreTheme déclare l\'extension et les couleurs Verre', () {
      final theme = buildVerreTheme(Brightness.light);
      expect(theme.extension<VerreTheme>(), same(VerreTheme.light));
      expect(theme.scaffoldBackgroundColor, VerreTheme.light.colors.bg);
      expect(theme.colorScheme.primary, VerreTheme.light.colors.inverseBg);
    });

    testWidgets('context.verre échoue sans buildVerreTheme', (tester) async {
      Object? error;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              try {
                context.verre;
              } catch (e) {
                error = e;
              }
              return const SizedBox();
            },
          ),
        ),
      );
      expect(error, isA<FlutterError>());
    });

    testWidgets('l\'application est en thème sombre par défaut', (
      tester,
    ) async {
      await tester.pumpWidget(
        withProviders(const DastvApp(locale: Locale('fr'))),
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(Scaffold).first);
      expect(Theme.of(context).brightness, Brightness.dark);
      expect(context.verre, same(VerreTheme.dark));
    });

    testWidgets('le thème clair reste disponible', (tester) async {
      await tester.pumpWidget(
        withProviders(
          const DastvApp(locale: Locale('fr'), themeMode: ThemeMode.light),
        ),
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(Scaffold).first);
      expect(context.verre, same(VerreTheme.light));
    });

    test('tabular ajoute les chiffres tabulaires', () {
      final style = VerreTheme.dark.text.caption.tabular;
      expect(style.fontFeatures, [const FontFeature.tabularFigures()]);
      expect(style.fontSize, 12);
    });
  });

  group('Effets réduits d\'un appareil faible (T11, ADR 0034)', () {
    test(
      'ni flou ni ombre floutée ; liseré du focus, agrandissement gardés',
      () {
        for (final brightness in Brightness.values) {
          final base = VerreTheme.of(brightness);
          final reduced = base.reduced();
          expect(reduced.reducesEffects, isTrue);
          expect(base.reducesEffects, isFalse);
          expect(reduced.effects.blurGlass, 0);
          expect(reduced.effects.blurBar, 0);
          expect(reduced.effects.focusScale, base.effects.focusScale);
          expect(reduced.effects.durationFocus, base.effects.durationFocus);
          expect(
            [
              ...reduced.shadows.focus,
              ...reduced.shadows.float,
            ].map((s) => s.blurRadius),
            everyElement(0),
          );
          expect(
            reduced.shadows.focus,
            base.shadows.focus.where((s) => s.blurRadius == 0).toList(),
          );
          expect(reduced.colors, base.colors);
        }
      },
    );

    test('buildVerreTheme(reducedEffects: true) porte le thème réduit', () {
      final theme = buildVerreTheme(Brightness.dark, reducedEffects: true);
      expect(theme.extension<VerreTheme>()!.reducesEffects, isTrue);
      expect(
        buildVerreTheme(Brightness.dark)
            .extension<VerreTheme>()!
            .reducesEffects,
        isFalse,
      );
    });
  });

  group('Police Inter embarquée (T02)', () {
    const weights = {
      400: 'Regular',
      500: 'Medium',
      600: 'SemiBold',
      700: 'Bold',
      800: 'ExtraBold',
    };

    test('tous les styles et le thème utilisent Inter', () {
      expect(VerreTextStyles.fontSans, 'Inter');
      for (final style in VerreTextStyles.standard.byName.values) {
        expect(style.fontFamily, 'Inter');
      }
      final theme = buildVerreTheme(Brightness.dark);
      expect(theme.textTheme.bodyMedium!.fontFamily, 'Inter');
      expect(theme.textTheme.displayMedium!.fontFamily, 'Inter');
    });

    testWidgets('la famille Inter est résolue avec ses 5 graisses', (
      tester,
    ) async {
      final manifest =
          jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
      final inter = manifest.cast<Map<String, dynamic>>().singleWhere(
        (family) => family['family'] == 'Inter',
      );
      final fonts = (inter['fonts'] as List).cast<Map<String, dynamic>>();
      expect({for (final f in fonts) f['weight']}, weights.keys.toSet());
      for (final MapEntry(key: weight, value: name) in weights.entries) {
        final asset = 'assets/fonts/Inter-$name.ttf';
        expect(fonts.any((f) => f['asset'] == asset), isTrue, reason: asset);
        expect(File(asset).existsSync(), isTrue, reason: '$weight');
      }

      await tester.pumpWidget(verreHarness(const Text('Canal Nord')));
      final style = tester
          .widget<RichText>(find.byType(RichText).first)
          .text
          .style!;
      expect(style.fontFamily, 'Inter');
    });

    test('la licence OFL d\'Inter est fournie', () {
      expect(
        File('assets/fonts/OFL.txt').readAsStringSync(),
        contains('SIL Open Font License'),
      );
    });

    test('google_fonts n\'est ni déclaré ni importé', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(
        RegExp(r'^\s+google_fonts\s*:', multiLine: true).hasMatch(pubspec),
        isFalse,
      );
      final imports = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .where((f) => f.readAsStringSync().contains('package:google_fonts/'));
      expect(imports, isEmpty);
    });
  });
}
