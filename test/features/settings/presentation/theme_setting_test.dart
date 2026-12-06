import 'package:dastv/app/app.dart';
import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_chips.dart';
import 'package:dastv/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import 'settings_harness.dart';

void main() {
  setUpAll(loadInter);

  late SettingsAppHarness h;

  setUp(() => h = SettingsAppHarness());

  group('Thème (US15)', () {
    test('réglage → mode de thème', () {
      expect(themeModeFor(ThemePreference.dark), ThemeMode.dark);
      expect(themeModeFor(ThemePreference.light), ThemeMode.light);
      expect(themeModeFor(ThemePreference.system), ThemeMode.system);
    });

    testWidgets('sombre par défaut', (tester) async {
      await h.pump(tester);
      expect(h.brightness(tester), Brightness.dark);
      final segmented = tester.widget<VSegmented>(find.byType(VSegmented));
      expect(segmented.labels, ['Sombre', 'Clair', 'Système']);
      expect(segmented.selectedIndex, 0);
    });

    testWidgets('PC : Clair s\'applique aussitôt et s\'enregistre', (
      tester,
    ) async {
      await h.pump(tester);
      await tester.tap(find.text('Clair'));
      await tester.pumpAndSettle();
      expect(h.brightness(tester), Brightness.light);
      expect(h.screen.settings.saved.last.theme, ThemePreference.light);
    });

    testWidgets('Système suit la luminosité du système', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await h.pump(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(VSegmented),
          matching: find.text('Système'),
        ),
      );
      await tester.pumpAndSettle();
      expect(h.brightness(tester), Brightness.light);

      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      expect(h.brightness(tester), Brightness.dark);
    });

    testWidgets('persiste : relancée, l\'app reprend le thème enregistré', (
      tester,
    ) async {
      h.screen.settings.value = const AppSettings(theme: ThemePreference.light);
      await h.pump(tester);
      expect(h.brightness(tester), Brightness.light);
      expect(
        tester.widget<VSegmented>(find.byType(VSegmented)).selectedIndex,
        1,
      );
    });

    testWidgets('mobile : le thème se choisit dans une feuille', (
      tester,
    ) async {
      await h.pump(tester, size: settingsPhone);
      expect(find.byType(VSegmented), findsNothing);
      await tester.tap(find.text('Thème'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clair'));
      await tester.pumpAndSettle();
      expect(h.brightness(tester), Brightness.light);
      // Feuille fermée, valeur affichée sur la ligne.
      expect(find.text('Clair'), findsOneWidget);
    });

    testWidgets('TV : réglage masqué, sombre quel que soit le réglage', (
      tester,
    ) async {
      h.screen.settings.value = const AppSettings(theme: ThemePreference.light);
      await h.pump(tester, formFactor: FormFactor.tv);
      expect(find.text('Thème'), findsNothing);
      expect(find.byType(VSegmented), findsNothing);
      expect(h.brightness(tester), Brightness.dark);
      // La langue reste réglable.
      expect(find.text('Langue'), findsOneWidget);
    });
  });
}
