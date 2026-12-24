import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design/layout/tv_detection.dart';
import '../core/utils/low_end_device.dart';
import '../features/player/data/media_kit_player_service.dart';
import '../features/player/data/tv_player_service.dart';
import '../features/settings/presentation/settings_providers.dart';
import 'crash_reporting.dart';
import 'licenses.dart';
import 'providers.dart';

/// Initialisation avant `runApp` : licences (polices, bibliothèques
/// natives), moteur de lecture, appareil faible ou non (T11), réglages lus
/// en base (thème et langue justes dès la première image), rapports de
/// plantage.
Future<ProviderContainer> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  registerNativeLicenses();
  // Version d'essai TV : libmpv chargée au premier besoin (T12).
  if (!tvPlayerTrial) initPlayerEngine();
  final lowEnd = await detectLowEndDevice();
  if (lowEnd) {
    PaintingBinding.instance.imageCache.maximumSizeBytes =
        lowEndImageCacheBytes;
  }
  final container = ProviderContainer(
    overrides: [
      ...appProviderOverrides,
      lowEndDeviceProvider.overrideWithValue(lowEnd),
    ],
  );
  await container.read(settingsControllerProvider.notifier).load();
  installCrashReporting(container);
  return container;
}
