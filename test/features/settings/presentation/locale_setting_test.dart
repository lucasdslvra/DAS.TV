import 'package:dastv/app/app.dart';
import 'package:dastv/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import 'settings_harness.dart';

void main() {
  setUpAll(loadInter);

  late SettingsAppHarness h;

  setUp(() => h = SettingsAppHarness());

  Future<void> choose(WidgetTester tester, String row, String option) async {
    await tester.tap(find.text(row));
    await tester.pumpAndSettle();
    await tester.tap(find.text(option).last);
    await tester.pumpAndSettle();
  }

  group('Langue (US15)', () {
    test('réglage → langue imposée', () {
      expect(localeFor(LanguagePreference.system), isNull);
      expect(localeFor(LanguagePreference.fr), const Locale('fr'));
      expect(localeFor(LanguagePreference.en), const Locale('en'));
    });

    testWidgets('Système par défaut : la langue du système', (tester) async {
      await h.pump(tester, systemLocales: const [Locale('en', 'US')]);
      expect(find.text('Settings'), findsOneWidget);
      await tester.tap(find.text('Language'));
      await tester.pumpAndSettle();
      // « System » coché.
      expect(find.text('System'), findsWidgets);
    });

    testWidgets('Système : repli en français pour une autre langue', (
      tester,
    ) async {
      await h.pump(tester, systemLocales: const [Locale('de', 'DE')]);
      expect(find.text('Réglages'), findsOneWidget);
    });

    testWidgets('English s\'applique aussitôt et s\'enregistre', (
      tester,
    ) async {
      await h.pump(tester);
      expect(find.text('Réglages'), findsOneWidget);
      await choose(tester, 'Langue', 'English');
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Language'), findsOneWidget);
      expect(h.screen.settings.saved.last.language, LanguagePreference.en);

      await choose(tester, 'Language', 'Français');
      expect(find.text('Réglages'), findsOneWidget);
      expect(h.screen.settings.saved.last.language, LanguagePreference.fr);
    });

    testWidgets('Français imposé malgré un système en anglais', (tester) async {
      await h.pump(tester, systemLocales: const [Locale('en', 'US')]);
      await choose(tester, 'Language', 'Français');
      expect(find.text('Réglages'), findsOneWidget);
    });

    testWidgets('persiste : relancée, l\'app reprend la langue enregistrée', (
      tester,
    ) async {
      h.screen.settings.value = const AppSettings(
        language: LanguagePreference.en,
      );
      await h.pump(tester);
      expect(find.text('Settings'), findsOneWidget);
    });
  });
}
