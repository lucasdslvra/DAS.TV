import 'player_failure.dart';

/// Étape de la lecture.
enum PlaybackStatus {
  /// Rien d'ouvert.
  idle,

  /// Ouverture du flux en cours.
  opening,

  /// Lecture demandée, en attente de données.
  buffering,
  playing,
  paused,

  /// Coupure détectée, nouvelle tentative en attente ou en cours.
  reconnecting,

  /// Fin d'un contenu à la demande.
  ended,

  /// Échec définitif, voir `PlaybackState.failure`.
  failed,
}

/// État du lecteur à un instant donné.
final class PlaybackState {
  const PlaybackState({
    required this.status,
    this.reconnectAttempt = 0,
    this.failure,
  });

  static const PlaybackState idle = PlaybackState(status: PlaybackStatus.idle);

  final PlaybackStatus status;

  /// Numéro de la tentative de reconnexion en cours (1 à 3), 0 sinon.
  final int reconnectAttempt;

  /// Renseigné quand [status] vaut [PlaybackStatus.failed].
  final PlayerFailure? failure;

  /// Vrai tant que l'utilisateur attend une image : ouverture, lecture,
  /// mise en mémoire tampon ou reconnexion.
  bool get isActive => switch (status) {
    PlaybackStatus.opening ||
    PlaybackStatus.buffering ||
    PlaybackStatus.playing ||
    PlaybackStatus.reconnecting => true,
    PlaybackStatus.idle ||
    PlaybackStatus.paused ||
    PlaybackStatus.ended ||
    PlaybackStatus.failed => false,
  };

  @override
  bool operator ==(Object other) =>
      other is PlaybackState &&
      other.status == status &&
      other.reconnectAttempt == reconnectAttempt &&
      other.failure == failure;

  @override
  int get hashCode => Object.hash(status, reconnectAttempt, failure);

  @override
  String toString() =>
      'PlaybackState($status, attempt: $reconnectAttempt, failure: $failure)';
}
