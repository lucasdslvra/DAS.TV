import 'package:media_kit_video/media_kit_video.dart';

import '../domain/screen_mode.dart';

/// [ScreenMode] de media_kit_video : plein écran natif de la fenêtre sur
/// Windows, Linux et macOS ; paysage forcé et mode immersif sur Android et
/// iOS. Les erreurs de plateforme sont absorbées par media_kit_video.
final class NativeScreenMode implements ScreenMode {
  const NativeScreenMode();

  @override
  Future<void> enterFullscreen() => defaultEnterNativeFullscreen();

  @override
  Future<void> exitFullscreen() => defaultExitNativeFullscreen();
}
