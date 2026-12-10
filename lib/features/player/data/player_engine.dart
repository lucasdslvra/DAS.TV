import '../domain/player_service.dart';

/// Moteur de lecture brut, sans reconnexion ni wakelock.
///
/// Fine couche au-dessus de media_kit (`MediaKitEngine`), remplacée par un
/// faux moteur dans les tests. La logique commune (reconnexion, délai de
/// démarrage, wakelock) vit dans `EnginePlayerService`.
abstract interface class PlayerEngine {
  /// Lecture demandée (vrai même pendant la mise en mémoire tampon).
  Stream<bool> get playing;

  /// En attente de données.
  Stream<bool> get buffering;

  /// Fin du flux atteinte.
  Stream<bool> get completed;

  /// Erreurs du moteur, déjà classées. Le message brut n'est jamais transmis :
  /// il peut contenir l'URL et ses identifiants.
  Stream<PlayerFailureKind> get errors;

  /// Erreurs définitives : la lecture ne peut pas aboutir, même si le son
  /// joue (vidéo sans décodeur, ADR 0014). Ni délai de grâce ni reconnexion.
  Stream<PlayerFailureKind> get fatalErrors;

  Stream<Duration> get position;

  /// Fin de la mémoire tampon.
  Stream<Duration> get buffer;

  /// Durée, `null` pour un direct.
  Stream<Duration?> get duration;

  Stream<MediaTracks> get tracks;

  Future<void> open(PlayableMedia media, {required bool play, Duration? start});
  Future<void> play();
  Future<void> pause();
  Future<void> stop();
  Future<void> seek(Duration position);
  Future<void> selectAudioTrack(String trackId);
  Future<void> selectSubtitleTrack(String? trackId);

  /// Volume du moteur, de 0 (muet) à 1.
  Future<void> setVolume(double volume);
  Future<void> dispose();
}
