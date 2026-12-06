import 'dart:convert';

import '../../../core/database/app_database.dart';
import '../../../core/database/migrations.dart';
import '../domain/default_guide.dart';
import '../domain/epg_importer.dart';

/// Clé de la table `settings` qui porte [DefaultGuideStatus].
const String defaultGuideSettingKey = 'default_guide';

/// [DefaultGuideStatus] dans la table `settings` : une valeur JSON (ADR
/// 0003). Aucun secret : l'URL du guide par défaut est publique.
final class DriftDefaultGuideStore implements DefaultGuideStore {
  DriftDefaultGuideStore(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  @override
  Future<DefaultGuideStatus> load() async {
    final value = await _read(defaultGuideSettingKey);
    if (value is! Map<String, Object?>) return DefaultGuideStatus.initial;
    const initial = DefaultGuideStatus.initial;
    final url = value['url'];
    final updatedAt = value['updated_at'];
    final count = value['programmes'];
    final etag = value['etag'];
    final failure = value['failure'];
    return DefaultGuideStatus(
      enabled: value['enabled'] == true,
      url: url is String && url.trim().isNotEmpty ? url : initial.url,
      mobileData: value['mobile_data'] == true,
      offered: value['offered'] == true,
      etag: etag is String ? etag : null,
      updatedAt: updatedAt is String
          ? DateTime.tryParse(updatedAt)?.toUtc()
          : null,
      programmeCount: count is int ? count : null,
      failure: failure is String
          ? EpgImportFailure.values.where((f) => f.name == failure).firstOrNull
          : null,
      stale: value['stale'] == true,
    );
  }

  @override
  Future<void> save(DefaultGuideStatus status) => _write(
    defaultGuideSettingKey,
    status == DefaultGuideStatus.initial
        ? null
        : {
            'enabled': status.enabled,
            if (status.url != defaultGuideUrl) 'url': status.url,
            'mobile_data': status.mobileData,
            'offered': status.offered,
            'etag': ?status.etag,
            'updated_at': ?status.updatedAt?.toUtc().toIso8601String(),
            'programmes': ?status.programmeCount,
            'failure': ?status.failure?.name,
            'stale': status.stale,
          },
  );

  @override
  Future<void> saveCountry(String? country) {
    final code = country?.trim().toLowerCase();
    return _write(
      epgCountrySettingKey,
      code != null && RegExp(r'^[a-z]{2}$').hasMatch(code) ? code : null,
    );
  }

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

  Future<void> _write(String key, Object? value) async {
    if (value == null) {
      await (_db.delete(_db.settings)..where((s) => s.cle.equals(key))).go();
      return;
    }
    await _db
        .into(_db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(
            cle: key,
            valeur: jsonEncode(value),
            majLe: _clock().toUtc(),
          ),
        );
  }
}
