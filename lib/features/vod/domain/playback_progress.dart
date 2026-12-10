import '../../channels/domain/channel.dart';
import 'playback_position.dart';
import 'series.dart';

export 'playback_position.dart';

/// Contenus que la rangée « Reprendre » propose (US08).
enum ResumeKind {
  /// Films et séries (Accueil).
  all,

  /// Films seulement (écran Films).
  movies,

  /// Séries seulement (écran Séries).
  series,
}

/// Contenu entamé de la rangée « Reprendre » (US08) : un film, ou l'épisode
/// entamé le plus récent d'une série.
sealed class ResumeEntry {
  const ResumeEntry(this.progress);

  final PlaybackPosition progress;

  /// Ce que le lecteur relance.
  VodPlayable get item;
}

/// Film entamé.
final class ResumeMovie extends ResumeEntry {
  const ResumeMovie(this.movie, super.progress, {this.backdrop});

  final Movie movie;

  /// Image de fond des détails (`get_vod_info`), si elle est connue.
  final String? backdrop;

  @override
  VodPlayable get item => movie;

  @override
  String toString() => 'ResumeMovie(${movie.id}, $progress)';
}

/// Épisode entamé, le plus récent de sa série.
final class ResumeEpisode extends ResumeEntry {
  const ResumeEpisode(
    this.episode,
    super.progress, {
    this.seriesPoster,
    this.seriesBackdrop,
  });

  final Episode episode;
  final String? seriesPoster;
  final String? seriesBackdrop;

  @override
  VodPlayable get item => episode;

  @override
  String toString() => 'ResumeEpisode(${episode.id}, $progress)';
}

/// Progression de lecture des films et épisodes (RG9), sur la clé stable
/// source + URL de flux : elle survit au rafraîchissement de la source.
abstract interface class PlaybackProgressRepository {
  /// Enregistre [position] sur [duration]. Un contenu vu à plus de 90 % est
  /// marqué « vu », et le reste si on le revoit depuis le début.
  Future<void> save(
    ChannelKey key, {
    required Duration position,
    Duration? duration,
  });

  /// Position enregistrée de [key] ; `null` si rien n'est enregistré.
  /// Réémise à chaque enregistrement.
  Stream<PlaybackPosition?> watch(ChannelKey key);

  /// Contenus entamés des sources actives, du plus récent au plus ancien,
  /// au plus [limit] ; une seule entrée par série, son épisode entamé le
  /// plus récent (US08).
  Stream<List<ResumeEntry>> watchResume({
    ResumeKind kind = ResumeKind.all,
    int limit = resumeRailLimit,
  });
}
