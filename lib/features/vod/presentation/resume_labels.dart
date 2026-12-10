import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/playback_progress.dart';
import 'movie_labels.dart';
import 'series_labels.dart';

/// « Reprendre à 42:10 » (US08).
String resumeAtLabel(AppLocalizations l10n, PlaybackPosition progress) =>
    l10n.resumeAt(playbackTime(progress.position));

/// Avancement d'un contenu entamé : « 42:10 sur 1 h 44 », ou « 42:10 » sans
/// durée connue.
String resumeProgressLabel(AppLocalizations l10n, PlaybackPosition progress) {
  final duration = progress.duration;
  final time = playbackTime(progress.position);
  return duration == null
      ? time
      : l10n.resumeProgress(time, movieDuration(l10n, duration));
}

/// Texte du choix de reprise : « Vous vous êtes arrêté à 42:10 sur 1 h 44. »
String resumePromptText(AppLocalizations l10n, PlaybackPosition progress) {
  final duration = progress.duration;
  final time = playbackTime(progress.position);
  return duration == null
      ? l10n.resumePromptTextNoDuration(time)
      : l10n.resumePromptText(time, movieDuration(l10n, duration));
}

/// Temps qui reste : « 18 min restantes », « 1 h 02 restantes », comme le
/// hero de l'Accueil ; `null` sans durée connue.
String? resumeRemainingLabel(AppLocalizations l10n, PlaybackPosition progress) {
  final remaining = progress.remaining;
  if (remaining == null) return null;
  final minutes = (remaining.inSeconds / 60).ceil();
  if (minutes < 60) return l10n.programmeRemainingMinutes(minutes);
  return l10n.programmeRemainingHours(
    minutes ~/ 60,
    (minutes % 60).toString().padLeft(2, '0'),
  );
}

/// Méta de gauche d'une carte « Reprendre » : « S1 · É4 — La frontière »
/// pour un épisode ; pour un film, « Film » sur l'Accueil ([mixed]) et
/// « Reprendre à 42:10 » sur l'écran Films (PC-04, PC-07).
String resumeCardMeta(
  AppLocalizations l10n,
  ResumeEntry entry, {
  required bool mixed,
}) => switch (entry) {
  ResumeEpisode(:final episode) => upNextTitle(l10n, episode),
  ResumeMovie() =>
    mixed ? l10n.resumeKindMovie : resumeAtLabel(l10n, entry.progress),
};
