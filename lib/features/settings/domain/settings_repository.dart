/// Réglages enregistrés (table `settings`, ADR 0003).
///
/// US02 n'en lit qu'un ; l'écran Réglages et les autres valeurs arrivent avec
/// US15.
abstract interface class SettingsRepository {
  /// Langue audio préférée (code ISO 639), ou `null` pour « Langue de
  /// l'app », le défaut.
  Future<String?> audioLanguage();
}
