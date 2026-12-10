import '../../channels/domain/channel.dart';

/// Part de la durée au-delà de laquelle un film ou un épisode est « vu »
/// (RG9).
const double seenRatio = 0.9;

/// Intervalle d'enregistrement de la position pendant la lecture (RG9).
const Duration progressSaveInterval = Duration(seconds: 10);

/// Vrai si [position] dépasse [seenRatio] de [duration] (RG9).
bool isSeen(Duration position, Duration? duration) =>
    duration != null &&
    duration > Duration.zero &&
    position.inMilliseconds >= duration.inMilliseconds * seenRatio;

/// Progression de lecture des films et épisodes (RG9), sur la clé stable
/// source + URL de flux.
abstract interface class PlaybackProgressRepository {
  /// Enregistre [position] sur [duration]. Un contenu vu à plus de 90 % est
  /// marqué « vu », et le reste si on le revoit depuis le début.
  Future<void> save(
    ChannelKey key, {
    required Duration position,
    Duration? duration,
  });
}
