import 'app_settings.dart';

export 'app_settings.dart';

/// Réglages enregistrés (table `settings`, ADR 0003).
abstract interface class SettingsRepository {
  /// Réglages enregistrés ; une valeur absente ou illisible reprend son
  /// défaut.
  Future<AppSettings> load();

  /// Enregistre [settings]. Une valeur égale au défaut n'est pas écrite.
  Future<void> save(AppSettings settings);
}
