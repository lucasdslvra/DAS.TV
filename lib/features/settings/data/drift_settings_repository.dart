import 'dart:convert';

import '../../../core/database/app_database.dart';
import '../../../core/utils/app_version.dart';
import '../domain/settings_repository.dart';

/// Clés de la table `settings` (US15).
abstract final class SettingKeys {
  static const String userAgent = 'user_agent';
  static const String referer = 'referer';
  static const String bufferSeconds = 'buffer_s';
  static const String theme = 'theme';
  static const String locale = 'locale';
  static const String audioLanguage = 'audio_language';
  static const String crashReports = 'crash_reports';
  static const String imageCacheLimitMb = 'image_cache_limit_mb';
  static const String vodGroupPrefixes = 'vod_group_prefixes';
  static const String autoNextEpisode = 'auto_next_episode';

  /// Dernière vérification des mises à jour (US17), hors [AppSettings] :
  /// ce n'est pas un réglage.
  static const String updateCheckedAt = 'update_checked_at';
}

/// Réglages dans drift : une valeur JSON par clé (ADR 0003).
///
/// Une valeur égale au défaut n'est pas écrite (la ligne est supprimée) :
/// un User-Agent laissé par défaut suit ainsi la version de l'app.
final class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  @override
  Future<AppSettings> load() async {
    final rows = await _db.select(_db.settings).get();
    final values = <String, Object?>{
      for (final row in rows) row.cle: _decode(row.valeur),
    };
    const defaults = AppSettings.defaults;
    final buffer = values[SettingKeys.bufferSeconds];
    return AppSettings(
      userAgent: _text(values[SettingKeys.userAgent]),
      referer: _text(values[SettingKeys.referer]),
      bufferSeconds: buffer is int && AppSettings.bufferChoices.contains(buffer)
          ? buffer
          : defaults.bufferSeconds,
      theme:
          _enum(ThemePreference.values, values[SettingKeys.theme]) ??
          defaults.theme,
      language:
          _enum(LanguagePreference.values, values[SettingKeys.locale]) ??
          defaults.language,
      audioLanguage: _text(values[SettingKeys.audioLanguage]),
      crashReports: values[SettingKeys.crashReports] == true,
      imageCacheLimitMb: switch (values[SettingKeys.imageCacheLimitMb]) {
        final int limit
            when AppSettings.imageCacheLimitChoices.contains(limit) =>
          limit,
        _ => defaults.imageCacheLimitMb,
      },
      vodGroupPrefixes: switch (values[SettingKeys.vodGroupPrefixes]) {
        final List<Object?> list when list.isNotEmpty => parseVodGroupPrefixes(
          list.whereType<String>().join(','),
        ),
        _ => defaults.vodGroupPrefixes,
      },
      autoNextEpisode: values[SettingKeys.autoNextEpisode] != false,
    );
  }

  @override
  Future<void> save(AppSettings settings) {
    const defaults = AppSettings.defaults;
    final userAgent = normalizedSetting(settings.userAgent);
    final values = <String, Object?>{
      SettingKeys.userAgent: userAgent == defaultUserAgent ? null : userAgent,
      SettingKeys.referer: normalizedSetting(settings.referer),
      SettingKeys.bufferSeconds:
          settings.bufferSeconds == defaults.bufferSeconds
          ? null
          : settings.bufferSeconds,
      SettingKeys.theme: settings.theme == defaults.theme
          ? null
          : settings.theme.name,
      SettingKeys.locale: settings.language == defaults.language
          ? null
          : settings.language.name,
      SettingKeys.audioLanguage: normalizedSetting(settings.audioLanguage),
      SettingKeys.crashReports: settings.crashReports ? true : null,
      SettingKeys.imageCacheLimitMb:
          settings.imageCacheLimitMb == defaults.imageCacheLimitMb
          ? null
          : settings.imageCacheLimitMb,
      SettingKeys.vodGroupPrefixes:
          settings.vodGroupPrefixes.join(',') ==
              defaults.vodGroupPrefixes.join(',')
          ? null
          : settings.vodGroupPrefixes,
      SettingKeys.autoNextEpisode: settings.autoNextEpisode ? null : false,
    };
    final now = _clock().toUtc();
    return _db.transaction(() async {
      for (final MapEntry(:key, :value) in values.entries) {
        if (value == null) {
          await (_db.delete(
            _db.settings,
          )..where((s) => s.cle.equals(key))).go();
        } else {
          await _db
              .into(_db.settings)
              .insertOnConflictUpdate(
                SettingsCompanion.insert(
                  cle: key,
                  valeur: jsonEncode(value),
                  majLe: now,
                ),
              );
        }
      }
    });
  }

  @override
  Future<DateTime?> lastUpdateCheck() async {
    final row =
        await (_db.select(_db.settings)
              ..where((s) => s.cle.equals(SettingKeys.updateCheckedAt)))
            .getSingleOrNull();
    final value = row == null ? null : _decode(row.valeur);
    return value is String ? DateTime.tryParse(value)?.toUtc() : null;
  }

  @override
  Future<void> saveLastUpdateCheck(DateTime at) {
    final utc = at.toUtc();
    return _db
        .into(_db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(
            cle: SettingKeys.updateCheckedAt,
            valeur: jsonEncode(utc.toIso8601String()),
            majLe: utc,
          ),
        );
  }

  /// Valeur JSON décodée ; `null` si elle est illisible.
  static Object? _decode(String raw) {
    try {
      return jsonDecode(raw);
    } on FormatException {
      return null;
    }
  }

  static String? _text(Object? value) =>
      value is String ? normalizedSetting(value) : null;

  static T? _enum<T extends Enum>(List<T> values, Object? name) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}
