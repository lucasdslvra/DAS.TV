import 'media_track.dart';
import 'playable_media.dart';
import 'playback_state.dart';
import 'player_failure.dart';

export 'media_track.dart';
export 'playable_media.dart';
export 'playback_state.dart';
export 'player_failure.dart';

/// Nombre de tentatives de reconnexion après une coupure, avant l'échec.
const int maxReconnectAttempts = 3;

/// Lecteur vidéo, indépendant du moteur (media_kit aujourd'hui, libVLC
/// demain).
///
/// Les écrans ne parlent qu'à cette interface. Une coupure réseau déclenche
/// 3 tentatives de reconnexion à délai croissant
/// ([PlaybackStatus.reconnecting]), puis un échec [PlayerFailureKind.network].
/// L'écran reste allumé tant que l'état est actif
/// ([PlaybackState.isActive]).
abstract interface class PlayerService {
  /// État courant.
  PlaybackState get state;

  /// Changements d'état (sans répétition de la valeur courante).
  Stream<PlaybackState> get states;

  /// Échecs définitifs, aussi visibles dans [state].
  Stream<PlayerFailure> get failures;

  /// Position de lecture courante.
  Duration get position;
  Stream<Duration> get positions;

  /// Fin de la mémoire tampon (barre de temps d'un contenu à la demande).
  Duration get buffered;
  Stream<Duration> get bufferedPositions;

  /// Durée du média, `null` pour un direct ou tant qu'elle est inconnue.
  Duration? get duration;
  Stream<Duration?> get durations;

  /// Pistes audio et sous-titres.
  MediaTracks get tracks;
  Stream<MediaTracks> get trackChanges;

  /// Ouvre [media] et lance la lecture si [autoplay].
  ///
  /// [start] : position de reprise d'un contenu à la demande.
  Future<void> open(
    PlayableMedia media, {
    bool autoplay = true,
    Duration? start,
  });

  Future<void> play();
  Future<void> pause();

  /// Arrête la lecture et ferme le média ; l'état revient à
  /// [PlaybackStatus.idle].
  Future<void> stop();

  Future<void> seek(Duration position);

  /// Sélectionne la piste audio d'identifiant [trackId].
  Future<void> selectAudioTrack(String trackId);

  /// Sélectionne une piste de sous-titres, ou les désactive si `null`.
  Future<void> selectSubtitleTrack(String? trackId);

  /// Son coupé ou non.
  bool get muted;

  /// Coupe ou rétablit le son, sans toucher au volume du système.
  Future<void> setMuted(bool muted);

  /// Libère le moteur. Le service n'est plus utilisable ensuite.
  Future<void> dispose();
}
