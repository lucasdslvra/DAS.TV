import 'dart:convert';

import '../../../core/database/app_database.dart';
import '../domain/settings_repository.dart';

/// Clés de la table `settings` (US15).
abstract final class SettingKeys {
  static const String audioLanguage = 'audio_language';
}

/// Réglages dans drift : une valeur JSON par clé (ADR 0003).
final class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db);

  final AppDatabase _db;

  @override
  Future<String?> audioLanguage() async {
    final value = await _read(SettingKeys.audioLanguage);
    return value is String && value.trim().isNotEmpty ? value : null;
  }

  /// Valeur décodée de [key] ; `null` si absente ou illisible.
  Future<Object?> _read(String key) async {
    final row = await (_db.select(
      _db.settings,
    )..where((s) => s.cle.equals(key))).getSingleOrNull();
    if (row == null) return null;
    try {
      return jsonDecode(row.valeur);
    } on FormatException {
      return null;
    }
  }
}
