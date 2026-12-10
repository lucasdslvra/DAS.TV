/// Position de lecture des films et épisodes (RG9) et règle « entamé »
/// (US08).
library;

/// Part de la durée au-delà de laquelle un film ou un épisode est « vu »
/// (RG9).
const double seenRatio = 0.9;

/// Intervalle d'enregistrement de la position pendant la lecture (RG9).
const Duration progressSaveInterval = Duration(seconds: 10);

/// Position en deçà de laquelle un contenu n'est pas « entamé » : ni choix
/// de reprise, ni rangée « Reprendre » (US08, ADR 0029).
const Duration resumeMinimum = Duration(seconds: 30);

/// Contenus de la rangée « Reprendre » (US08).
const int resumeRailLimit = 20;

/// Vrai si [position] dépasse [seenRatio] de [duration] (RG9).
bool isSeen(Duration position, Duration? duration) =>
    duration != null &&
    duration > Duration.zero &&
    position.inMilliseconds >= duration.inMilliseconds * seenRatio;

/// Vrai si un contenu arrêté à [position] est entamé (US08, ADR 0029) : au
/// moins [resumeMinimum], et pas encore vu à 90 % (RG9).
///
/// La règle tient à la position et non à la mention « vu », qui ne se perd
/// plus (ADR 0028) : un film déjà vu, revu jusqu'à la moitié, se reprend.
bool canResume(Duration position, Duration? duration) =>
    position >= resumeMinimum && !isSeen(position, duration);

/// Position enregistrée d'un film ou d'un épisode (RG9).
final class PlaybackPosition {
  const PlaybackPosition({
    required this.position,
    this.duration,
    required this.updatedAt,
  });

  final Duration position;

  /// Durée connue du contenu ; `null` si ni le lecteur ni le fournisseur ne
  /// la donnent.
  final Duration? duration;

  /// Dernier enregistrement, en UTC.
  final DateTime updatedAt;

  /// Entamé : « Reprendre à 42:10 » (US08).
  bool get isResumable => canResume(position, duration);

  /// Avancement de 0 à 1 ; `null` sans durée connue.
  double? get fraction {
    final duration = this.duration;
    if (duration == null || duration <= Duration.zero) return null;
    return (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);
  }

  /// Temps qui reste ; `null` sans durée connue.
  Duration? get remaining {
    final duration = this.duration;
    if (duration == null || duration <= Duration.zero) return null;
    final left = duration - position;
    return left < Duration.zero ? Duration.zero : left;
  }

  @override
  bool operator ==(Object other) =>
      other is PlaybackPosition &&
      other.position == position &&
      other.duration == duration &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(position, duration, updatedAt);

  @override
  String toString() => 'PlaybackPosition($position / $duration)';
}
