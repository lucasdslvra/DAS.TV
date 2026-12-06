import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/player/data/media_kit_player_service.dart';
import '../features/settings/presentation/settings_providers.dart';
import 'crash_reporting.dart';
import 'licenses.dart';
import 'providers.dart';

/// Initialisation avant `runApp` : licences (polices, bibliothèques
/// natives), moteur de lecture, réglages lus en base (thème et langue justes
/// dès la première image), rapports de plantage.
Future<ProviderContainer> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  registerNativeLicenses();
  initPlayerEngine();
  final container = ProviderContainer(overrides: appProviderOverrides);
  await container.read(settingsControllerProvider.notifier).load();
  installCrashReporting(container);
  return container;
}
