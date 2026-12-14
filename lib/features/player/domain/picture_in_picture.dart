/// Changement du mode vignette (picture in picture) signalé par le système.
enum PictureInPictureEvent {
  /// La lecture passe dans la vignette.
  entered,

  /// La vignette s'agrandit : l'app revient en plein écran.
  exited,

  /// La vignette est fermée : la lecture doit s'arrêter.
  dismissed,
}

/// Vignette flottante du système pendant la lecture (Android, T10).
///
/// Le lecteur l'arme pendant la lecture : quitter l'app (bouton Accueil,
/// geste) réduit alors la vidéo en vignette. Ailleurs (iOS, PC, TV), elle
/// n'existe pas ([NoPictureInPicture]).
abstract interface class PictureInPicture {
  /// Arme ou désarme le passage en vignette quand on quitte l'app.
  Future<void> setAutoEnter(bool enabled);

  /// Entrées dans la vignette, retours et fermetures.
  Stream<PictureInPictureEvent> get events;
}

/// Pas de vignette sur cette plateforme.
final class NoPictureInPicture implements PictureInPicture {
  const NoPictureInPicture();

  @override
  Future<void> setAutoEnter(bool enabled) async {}

  @override
  Stream<PictureInPictureEvent> get events => const Stream.empty();
}
