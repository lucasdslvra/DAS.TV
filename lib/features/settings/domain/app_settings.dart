import '../../../core/utils/app_version.dart';
import '../../sources/domain/m3u_classifier.dart';

/// Thème choisi dans Réglages › Affichage (US15). Sombre par défaut ; sur
/// TV, seul le sombre existe et le réglage est masqué.
enum ThemePreference { dark, light, system }

/// Langue de l'app : celle du système (repli en français), ou imposée.
enum LanguagePreference { system, fr, en }

/// Réglages de l'app (US15, table `settings`, ADR 0003).
///
/// Une valeur `null` reprend le défaut : [userAgent] suit alors la version
/// de l'app ([defaultUserAgent]), [audioLanguage] la langue de l'app.
final class AppSettings {
  const AppSettings({
    this.userAgent,
    this.referer,
    this.bufferSeconds = defaultBufferSeconds,
    this.theme = ThemePreference.dark,
    this.language = LanguagePreference.system,
    this.audioLanguage,
    this.crashReports = false,
    this.imageCacheLimitMb = defaultImageCacheLimitMb,
    this.vodGroupPrefixes = defaultVodGroupPrefixes,
    this.autoNextEpisode = true,
  });

  /// Valeurs par défaut, avant toute modification.
  static const AppSettings defaults = AppSettings();

  /// Mémoire tampon proposée, en secondes.
  static const List<int> bufferChoices = [1, 3, 5, 10];
  static const int defaultBufferSeconds = 3;

  /// Limites proposées pour le cache des images, en Mo (RG11, US06).
  static const List<int> imageCacheLimitChoices = [250, 500, 1000, 2000];
  static const int defaultImageCacheLimitMb = 500;

  /// User-Agent par défaut imposé par l'utilisateur ; `null` :
  /// [defaultUserAgent].
  final String? userAgent;

  /// Referer par défaut ; `null` : aucun.
  final String? referer;

  /// Mémoire tampon de lecture, une des [bufferChoices].
  final int bufferSeconds;
  final ThemePreference theme;
  final LanguagePreference language;

  /// Langue audio préférée (code ISO 639-1) ; `null` : langue de l'app.
  final String? audioLanguage;

  /// Rapports de plantage locaux (ADR 0005), désactivés par défaut.
  final bool crashReports;

  /// Limite du cache des images (logos et affiches), en Mo, une des
  /// [imageCacheLimitChoices].
  final int imageCacheLimitMb;

  /// Préfixes de `group-title` des films et séries (RG7), appliqués au
  /// prochain import ou rafraîchissement d'une playlist M3U.
  final List<String> vodGroupPrefixes;

  /// À la fin d'un épisode, le suivant démarre après un compte à rebours
  /// (US07) ; activé par défaut (maquettes PC-14, MO-14).
  final bool autoNextEpisode;

  int get imageCacheLimitBytes => imageCacheLimitMb * 1024 * 1024;

  /// User-Agent réellement envoyé quand ni la chaîne ni la source n'en
  /// imposent.
  String get effectiveUserAgent => userAgent ?? defaultUserAgent;

  /// Copie modifiée. Les valeurs facultatives se passent par une fonction,
  /// pour pouvoir les remettre à `null` : `copyWith(referer: () => null)`.
  AppSettings copyWith({
    String? Function()? userAgent,
    String? Function()? referer,
    int? bufferSeconds,
    ThemePreference? theme,
    LanguagePreference? language,
    String? Function()? audioLanguage,
    bool? crashReports,
    int? imageCacheLimitMb,
    List<String>? vodGroupPrefixes,
    bool? autoNextEpisode,
  }) => AppSettings(
    userAgent: userAgent == null ? this.userAgent : userAgent(),
    referer: referer == null ? this.referer : referer(),
    bufferSeconds: bufferSeconds ?? this.bufferSeconds,
    theme: theme ?? this.theme,
    language: language ?? this.language,
    audioLanguage: audioLanguage == null ? this.audioLanguage : audioLanguage(),
    crashReports: crashReports ?? this.crashReports,
    imageCacheLimitMb: imageCacheLimitMb ?? this.imageCacheLimitMb,
    vodGroupPrefixes: vodGroupPrefixes ?? this.vodGroupPrefixes,
    autoNextEpisode: autoNextEpisode ?? this.autoNextEpisode,
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.userAgent == userAgent &&
      other.referer == referer &&
      other.bufferSeconds == bufferSeconds &&
      other.theme == theme &&
      other.language == language &&
      other.audioLanguage == audioLanguage &&
      other.crashReports == crashReports &&
      other.imageCacheLimitMb == imageCacheLimitMb &&
      other.autoNextEpisode == autoNextEpisode &&
      _sameList(other.vodGroupPrefixes, vodGroupPrefixes);

  @override
  int get hashCode => Object.hash(
    userAgent,
    referer,
    bufferSeconds,
    theme,
    language,
    audioLanguage,
    crashReports,
    imageCacheLimitMb,
    Object.hashAll(vodGroupPrefixes),
    autoNextEpisode,
  );

  @override
  String toString() =>
      'AppSettings(buffer: $bufferSeconds s, theme: ${theme.name}, '
      'language: ${language.name}, audio: $audioLanguage, '
      'crashReports: $crashReports, cache: $imageCacheLimitMb Mo, '
      'prefixes: $vodGroupPrefixes, autoNext: $autoNextEpisode)';
}

bool _sameList(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Préfixes saisis (« VOD, Films , Séries ») : séparés par des virgules,
/// sans espaces de bord ni doublon (casse et accents ignorés), dans
/// l'ordre. Une saisie vide reprend [defaultVodGroupPrefixes].
List<String> parseVodGroupPrefixes(String text) {
  final seen = <String>{};
  final prefixes = [
    for (final part in text.split(','))
      if (part.trim() case final prefix
          when prefix.isNotEmpty && seen.add(prefix.toLowerCase()))
        prefix,
  ];
  return prefixes.isEmpty ? defaultVodGroupPrefixes : prefixes;
}

/// Valeur d'un champ texte ramenée à `null` si elle est vide ou ne contient
/// que des espaces, sinon débarrassée de ses espaces de bord.
String? normalizedSetting(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
