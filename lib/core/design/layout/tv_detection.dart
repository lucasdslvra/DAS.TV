import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Canal de `MainActivity` (Android) qui dit si l'appareil est une TV.
const MethodChannel deviceChannel = MethodChannel('dastv/device');

/// Format forcé à la compilation, pour les essais sur PC :
/// `flutter run -d linux --dart-define=DASTV_FORM_FACTOR=tv`.
const String forcedFormFactor = String.fromEnvironment('DASTV_FORM_FACTOR');

/// L'appareil est-il une TV (Android TV ou Fire TV) ? (T09, ADR 0030)
///
/// Android seulement : `MainActivity` regarde la fonction système leanback,
/// le mode d'interface télévision et la fonction `amazon.hardware.fire_tv`.
/// Ailleurs, et si le canal ne répond pas, ce n'est pas une TV, sauf
/// forçage par [forced] (`tv`).
Future<bool> detectTelevision({
  TargetPlatform? platform,
  MethodChannel channel = deviceChannel,
  String forced = forcedFormFactor,
}) async {
  if (forced == 'tv') return true;
  if ((platform ?? defaultTargetPlatform) != TargetPlatform.android) {
    return false;
  }
  try {
    return await channel.invokeMethod<bool>('isTelevision') ?? false;
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false;
  }
}
