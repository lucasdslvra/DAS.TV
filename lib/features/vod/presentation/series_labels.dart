import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/series.dart';
import 'movie_labels.dart';

/// Titre d'un épisode : le sien, sinon « Épisode 4 ».
String episodeTitle(AppLocalizations l10n, Episode episode) =>
    episode.title.isEmpty ? l10n.episodeNumber(episode.number) : episode.title;

/// Ligne de la liste des épisodes : « 4. La frontière », ou « Épisode 4 »
/// sans titre.
String episodeLabel(AppLocalizations l10n, Episode episode) =>
    episode.title.isEmpty
    ? l10n.episodeNumber(episode.number)
    : l10n.episodeListTitle(episode.number, episode.title);

/// Au-dessus du titre dans le lecteur : « Kilomètre 0 · Saison 1 · Épisode
/// 4 » (PC-12).
String episodeKicker(AppLocalizations l10n, Episode episode) => [
  if (episode.seriesTitle.isNotEmpty) episode.seriesTitle,
  l10n.seriesSeason(episode.season),
  l10n.episodeNumber(episode.number),
].join(' · ');

/// « S1 · É5 » : bouton Lecture de la fiche, carte « Épisode suivant ».
String episodeCode(AppLocalizations l10n, Episode episode) =>
    l10n.episodeCode(episode.season, episode.number);

/// Carte « Épisode suivant » : « S1 · É5 — Le retour ».
String upNextTitle(AppLocalizations l10n, Episode episode) =>
    episode.title.isEmpty
    ? episodeCode(l10n, episode)
    : '${episodeCode(l10n, episode)} — ${episode.title}';

/// Légende d'une affiche de série : « 2 saisons », « 1 saison · 8
/// épisodes », sinon l'année ; `null` si rien n'est connu.
String? seriesCaption(AppLocalizations l10n, TvSeries series) {
  if (series.seasonCount > 1) return l10n.seriesSeasons(series.seasonCount);
  if (series.seasonCount == 1) {
    return '${l10n.seriesSeasons(1)} · '
        '${l10n.seriesEpisodes(series.episodeCount)}';
  }
  return series.year == null ? null : '${series.year}';
}

/// Durée d'un épisode : « 48 min », « 1 h 05 ».
String episodeDuration(AppLocalizations l10n, Duration duration) =>
    movieDuration(l10n, duration);
