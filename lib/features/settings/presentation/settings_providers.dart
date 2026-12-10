import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../../../core/network/network_provider.dart';
import '../../../core/network/source_headers.dart';
import '../../../core/utils/app_log.dart';
import '../../../core/utils/app_version.dart';
import '../domain/crash_report.dart';
import '../domain/image_cache_store.dart';
import '../domain/settings_repository.dart';
import '../domain/update_checker.dart';

Never _notWired(String name) => throw UnimplementedError(
  '$name : fourni par appProviderOverrides (app/providers.dart).',
);

/// Fourni par `app/providers.dart` (drift), ou par une doublure en test.
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => _notWired('settingsRepositoryProvider'),
);

/// Cache disque des images (Réglages › Vider le cache).
final imageCacheStoreProvider = Provider<ImageCacheStore>(
  (ref) => _notWired('imageCacheStoreProvider'),
);

/// Rapports de plantage locaux (ADR 0005).
final crashReportRepositoryProvider = Provider<CrashReportRepository>(
  (ref) => _notWired('crashReportRepositoryProvider'),
);

/// Ouvre une adresse dans le navigateur du système ; `false` si aucune
/// application ne peut l'ouvrir.
typedef UrlOpener = Future<bool> Function(Uri url);

/// `url_launcher` dans l'app (ADR 0004), doublure en test.
final urlOpenerProvider = Provider<UrlOpener>(
  (ref) => _notWired('urlOpenerProvider'),
);

/// Dernière release publiée (API GitHub Releases dans l'app, US17).
final releaseSourceProvider = Provider<ReleaseSource>(
  (ref) => _notWired('releaseSourceProvider'),
);

/// Vérification des mises à jour, contre la version de l'app (US17).
final updateCheckerProvider = Provider<UpdateChecker>(
  (ref) => UpdateChecker(
    source: ref.watch(releaseSourceProvider),
    store: ref.watch(settingsRepositoryProvider),
    current: AppVersion.parse(appVersion),
  ),
);

/// Réglages de départ du [SettingsController] : les défauts, sauf en test.
/// L'app les lit en base avant `runApp` ([SettingsController.load]).
final initialSettingsProvider = Provider<AppSettings>(
  (ref) => AppSettings.defaults,
);

/// Réglages courants, appliqués immédiatement et enregistrés en base.
final settingsControllerProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

/// Limite du cache des images tirée des réglages (US06). Posé par
/// `appProviderOverrides`.
final Override imageCacheLimitFromSettings = imageCacheLimitProvider
    .overrideWith(
      (ref) => ref.watch(
        settingsControllerProvider.select((s) => s.imageCacheLimitBytes),
      ),
    );

/// En-têtes par défaut du client HTTP et du lecteur, tirés des réglages
/// (US15). Posé par `appProviderOverrides`.
final Override defaultHeadersFromSettings = defaultHeadersProvider.overrideWith(
  (ref) {
    final settings = ref.watch(settingsControllerProvider);
    return SourceHeaders(
      userAgent: settings.effectiveUserAgent,
      referer: settings.referer,
    );
  },
);

/// Change un réglage : l'état change aussitôt (thème, langue…), puis la
/// valeur est écrite en base. Les écritures passent une à une, dans
/// l'ordre ; un échec est journalisé sans annuler le changement.
class SettingsController extends Notifier<AppSettings> {
  Future<void> _saving = Future.value();

  @override
  AppSettings build() => ref.watch(initialSettingsProvider);

  /// Lit les réglages enregistrés (au démarrage, avant la première image).
  /// En cas d'échec, les défauts restent.
  Future<void> load() async {
    try {
      state = await ref.read(settingsRepositoryProvider).load();
    } on Object catch (error) {
      AppLog.warning('Réglages illisibles, valeurs par défaut', error: error);
    }
  }

  /// En-têtes par défaut. Un champ vide reprend le défaut : `dastv/<version>`
  /// pour le User-Agent, aucun Referer.
  Future<void> setHeaders({
    required String? userAgent,
    required String? referer,
  }) => _update(
    state.copyWith(
      userAgent: () => normalizedSetting(userAgent),
      referer: () => normalizedSetting(referer),
    ),
  );

  Future<void> setBufferSeconds(int seconds) {
    assert(AppSettings.bufferChoices.contains(seconds));
    return _update(state.copyWith(bufferSeconds: seconds));
  }

  Future<void> setTheme(ThemePreference theme) =>
      _update(state.copyWith(theme: theme));

  Future<void> setLanguage(LanguagePreference language) =>
      _update(state.copyWith(language: language));

  /// Code ISO 639-1, ou `null` pour « Langue de l'app ».
  Future<void> setAudioLanguage(String? code) =>
      _update(state.copyWith(audioLanguage: () => normalizedSetting(code)));

  /// Limite du cache des images, une des
  /// [AppSettings.imageCacheLimitChoices]. Une limite abaissée s'applique
  /// aussitôt : les images lues le moins récemment sont supprimées.
  Future<void> setImageCacheLimitMb(int megabytes) async {
    assert(AppSettings.imageCacheLimitChoices.contains(megabytes));
    await _update(state.copyWith(imageCacheLimitMb: megabytes));
    await ref.read(imageCacheBudgetProvider).enforce();
  }

  /// Préfixes des films et séries (RG7), saisis séparés par des virgules ;
  /// vide : les préfixes par défaut.
  Future<void> setVodGroupPrefixes(String text) =>
      _update(state.copyWith(vodGroupPrefixes: parseVodGroupPrefixes(text)));

  /// Épisode suivant automatique (US07).
  Future<void> setAutoNextEpisode(bool enabled) =>
      _update(state.copyWith(autoNextEpisode: enabled));

  /// Désactiver efface les rapports déjà enregistrés.
  Future<void> setCrashReports(bool enabled) async {
    await _update(state.copyWith(crashReports: enabled));
    if (enabled) return;
    try {
      await ref.read(crashReportRepositoryProvider).deleteAll();
    } on Object catch (error) {
      AppLog.warning('Rapports de plantage non effacés', error: error);
    }
  }

  Future<void> _update(AppSettings next) {
    if (next == state) return _saving;
    state = next;
    final repository = ref.read(settingsRepositoryProvider);
    return _saving = _saving.then((_) async {
      try {
        await repository.save(next);
      } on Object catch (error) {
        AppLog.warning('Réglages non enregistrés', error: error);
      }
    });
  }
}

/// Rapports de plantage enregistrés, relus à chaque ouverture de l'écran.
final crashReportsProvider = FutureProvider.autoDispose<List<CrashReport>>(
  (ref) => ref.watch(crashReportRepositoryProvider).list(),
);

/// Place occupée par le cache des images, relue à chaque ouverture des
/// Réglages et après « Vider le cache ».
final imageCacheSizeProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(imageCacheStoreProvider).size(),
);
