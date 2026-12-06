import 'app_settings.dart';

export 'app_settings.dart';

/// Réglages enregistrés (table `settings`, ADR 0003).
abstract interface class SettingsRepository {
  /// Réglages enregistrés ; une valeur absente ou illisible reprend son
  /// défaut.
  Future<AppSettings> load();

  /// Enregistre [settings]. Une valeur égale au défaut n'est pas écrite.
  Future<void> save(AppSettings settings);

  /// Date (UTC) de la dernière vérification des mises à jour (US17) ;
  /// `null` si elle n'a jamais eu lieu ou est illisible.
  Future<DateTime?> lastUpdateCheck();

  /// Enregistre la date de la dernière vérification des mises à jour.
  Future<void> saveLastUpdateCheck(DateTime at);
}
