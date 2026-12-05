import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/audio_language.dart';
import '../domain/media_track.dart';

/// Libellé d'une piste dans le panneau d'options : nom de la langue, suivi du
/// titre du flux s'il en dit plus (« Français (Audiodescription) ») ; à
/// défaut le titre seul, puis « Piste n » ([number], à partir de 1).
String trackLabel(AppLocalizations l10n, MediaTrack track, int number) {
  final code = normalizeLanguageCode(track.language);
  final title = track.title?.trim();
  String? language;
  if (code != null) {
    final name = l10n.playerLanguageName(code);
    language = name.isEmpty ? code.toUpperCase() : name;
  }
  final hasTitle = title != null && title.isNotEmpty;
  if (language != null) {
    final redundant =
        !hasTitle ||
        title.toLowerCase() == language.toLowerCase() ||
        normalizeLanguageCode(title) == code;
    return redundant ? language : '$language ($title)';
  }
  if (hasTitle) return title;
  return l10n.playerTrackNumber(number);
}
