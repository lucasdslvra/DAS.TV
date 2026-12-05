/// Plein écran du système pendant la lecture.
///
/// PC : la fenêtre passe en plein écran. Mobile : paysage forcé et mode
/// immersif (charte, « Adapter aux écrans »). L'implémentation vit dans
/// `player/data/` (media_kit_video).
abstract interface class ScreenMode {
  Future<void> enterFullscreen();

  /// Rend la fenêtre, l'orientation et les barres système.
  Future<void> exitFullscreen();
}
