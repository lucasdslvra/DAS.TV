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

/// Contenu de la rangée « Reprendre » (US08) : un film entamé, ou l'épisode
/// où en est une série.
sealed class ResumeEntry {
  const ResumeEntry(this.progress);

  /// Position de départ ; zéro pour un épisode suivant à lancer du début.
  final PlaybackPosition progress;

  /// Faux pour un épisode suivant pas encore entamé.
  bool get isStarted => progress.position > Duration.zero;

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

/// Dernier épisode regardé d'une série s'il est entamé, sinon celui qui le
/// suit (ADR 0029).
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

  /// Contenus à reprendre des sources actives, du plus récemment regardé au
  /// plus ancien, au plus [limit] (US08). Une seule entrée par série : son
  /// dernier épisode regardé, ou le suivant s'il est fini ; la série part
  /// après son dernier épisode disponible.
  Stream<List<ResumeEntry>> watchResume({
    ResumeKind kind = ResumeKind.all,
    int limit = resumeRailLimit,
  });
}
