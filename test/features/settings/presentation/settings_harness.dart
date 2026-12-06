import 'package:dastv/app/app.dart';
import 'package:dastv/app/router.dart';
import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/features/channels/presentation/channels_providers.dart';
import 'package:dastv/features/settings/presentation/settings_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_harness.dart';
import '../../../core/design/verre_harness.dart';
import '../../channels/presentation/channels_harness.dart';
import '../../player/presentation/live_player_fakes.dart';
import '../../sources/presentation/sources_fakes.dart';
import 'settings_fakes.dart';

const Size settingsDesktop = Size(1440, 1000);
const Size settingsPhone = Size(390, 844);

/// L'app complète, réglages de départ dans [screen].settings, ouverte sur
/// l'écran Réglages : le thème et la langue y suivent les réglages. Langue
/// du système : [pump].systemLocales (français par défaut).
final class SettingsAppHarness {
  final screen = ScreenTestBed();
  final settings = SettingsTestBed();

  /// Routeur de l'app, après [pump].
  late GoRouter router;

  Future<void> pump(
    WidgetTester tester, {
    Size size = settingsDesktop,
    FormFactor? formFactor,
    double textScale = 1,
    bool openSettings = true,
    List<Locale> systemLocales = const [Locale('fr', 'FR')],
  }) async {
    setSurface(tester, size);
    tester.platformDispatcher.localesTestValue = systemLocales;
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final router = this.router = buildRouter();
    addTearDown(router.dispose);
    Widget app = withProviders(
      DastvApp(router: router),
      sources: FakeSourceRepository(const ['Maison']),
      overrides: [
        ...screen.overrides,
        ...settings.overrides,
        channelRepositoryProvider.overrideWithValue(
          FakeChannels(testPlaylist, screen.favorites),
        ),
      ],
    );
    if (formFactor != null) {
      app = VerreLayout(formFactor: formFactor, child: app);
    }
    if (textScale != 1) {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    if (openSettings) {
      router.go(AppRoutes.settings);
      await tester.pumpAndSettle();
    }
  }

  /// Luminosité du thème appliqué à l'écran Réglages.
  Brightness brightness(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(SettingsScreen))).brightness;
}
