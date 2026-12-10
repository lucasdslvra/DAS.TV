import 'dart:convert';

import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/core/network/network_provider.dart';
import 'package:dastv/core/network/source_headers.dart';
import 'package:dastv/core/utils/app_version.dart';
import 'package:dastv/features/player/presentation/live_player_controller.dart';
import 'package:dastv/features/settings/data/drift_settings_repository.dart';
import 'package:dastv/features/settings/domain/app_settings.dart';
import 'package:dastv/features/settings/presentation/settings_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../player/data/player_fakes.dart';
import '../../player/presentation/live_player_fakes.dart';

void main() {
  group('Réglages en base (table settings, ADR 0003)', () {
    late AppDatabase db;
    late DriftSettingsRepository repository;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repository = DriftSettingsRepository(db);
    });
    tearDown(() => db.close());

    Future<Map<String, Object?>> rows() async => {
      for (final row in await db.select(db.settings).get())
        row.cle: jsonDecode(row.valeur),
    };

    Future<void> store(String key, String raw) => db
        .into(db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(
            cle: key,
            valeur: raw,
            majLe: DateTime.utc(2026, 12, 6),
          ),
        );

    test('base vide : valeurs par défaut', () async {
      final settings = await repository.load();
      expect(settings, AppSettings.defaults);
      expect(settings.effectiveUserAgent, 'dastv/$appVersion');
      expect(settings.referer, isNull);
      expect(settings.bufferSeconds, 3);
      expect(settings.theme, ThemePreference.dark);
      expect(settings.language, LanguagePreference.system);
      expect(settings.audioLanguage, isNull);
      expect(settings.crashReports, isFalse);
    });

    test('enregistre et relit les 7 réglages', () async {
      const changed = AppSettings(
        userAgent: 'Lecteur/2.0',
        referer: 'http://portail.example.test/',
        bufferSeconds: 10,
        theme: ThemePreference.system,
        language: LanguagePreference.en,
        audioLanguage: 'de',
        crashReports: true,
      );
      await repository.save(changed);
      expect(await repository.load(), changed);
      expect(await rows(), {
        'user_agent': 'Lecteur/2.0',
        'referer': 'http://portail.example.test/',
        'buffer_s': 10,
        'theme': 'system',
        'locale': 'en',
        'audio_language': 'de',
        'crash_reports': true,
      });
    });

    test('une valeur par défaut n\'est pas écrite : le User-Agent suit la '
        'version de l\'app', () async {
      await repository.save(
        const AppSettings(userAgent: 'Lecteur/2.0', bufferSeconds: 5),
      );
      await repository.save(
        const AppSettings(userAgent: 'dastv/$appVersion', referer: '  '),
      );
      expect(await rows(), isEmpty);
      expect(await repository.load(), AppSettings.defaults);
    });

    test('limite du cache et préfixes films et séries (US06)', () async {
      const changed = AppSettings(
        imageCacheLimitMb: 1000,
        vodGroupPrefixes: ['Cinéma', 'VOD'],
      );
      await repository.save(changed);
      expect(await repository.load(), changed);
      await repository.save(AppSettings.defaults);
      expect(await rows(), isEmpty);
    });

    test('limite du cache hors liste : 500 Mo', () async {
      await store(SettingKeys.imageCacheLimitMb, '300');
      expect((await repository.load()).imageCacheLimitMb, 500);
    });

    test('valeurs illisibles ou hors liste : défaut', () async {
      await store(SettingKeys.bufferSeconds, '7');
      await store(SettingKeys.theme, jsonEncode('sepia'));
      await store(SettingKeys.locale, 'pas du json');
      await store(SettingKeys.crashReports, jsonEncode('oui'));
      await store(SettingKeys.userAgent, jsonEncode(42));
      expect(await repository.load(), AppSettings.defaults);
    });

    test('date de la dernière vérification des mises à jour (US17)', () async {
      expect(await repository.lastUpdateCheck(), isNull);
      await repository.saveLastUpdateCheck(DateTime(2026, 12, 7, 10));
      final saved = await repository.lastUpdateCheck();
      expect(saved, DateTime(2026, 12, 7, 10).toUtc());
      expect(saved!.isUtc, isTrue);

      // Persiste dans une autre instance, et save() n'y touche pas.
      final reopened = DriftSettingsRepository(db);
      await reopened.save(AppSettings.defaults);
      await reopened.save(const AppSettings(bufferSeconds: 10));
      expect(await reopened.lastUpdateCheck(), saved);
      expect(await reopened.load(), const AppSettings(bufferSeconds: 10));

      await store(SettingKeys.updateCheckedAt, '"pas une date"');
      expect(await repository.lastUpdateCheck(), isNull);
      await store(SettingKeys.updateCheckedAt, '{oups');
      expect(await repository.lastUpdateCheck(), isNull);
    });
  });

  group('Contrôleur des réglages', () {
    test('applique aussitôt, enregistre dans l\'ordre', () async {
      final repository = FakeSettings();
      final container = ProviderContainer(
        overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      final controller = container.read(settingsControllerProvider.notifier);
      final first = controller.setBufferSeconds(5);
      expect(container.read(settingsControllerProvider).bufferSeconds, 5);
      await first;
      await controller.setHeaders(userAgent: '  ', referer: ' http://r.test/ ');
      expect(repository.saved.map((s) => s.bufferSeconds), [5, 5]);
      expect(repository.value.userAgent, isNull);
      expect(repository.value.referer, 'http://r.test/');
    });

    test('load lit les réglages enregistrés', () async {
      final repository = FakeSettings()
        ..value = const AppSettings(bufferSeconds: 1);
      final container = ProviderContainer(
        overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      await container.read(settingsControllerProvider.notifier).load();
      expect(container.read(settingsControllerProvider).bufferSeconds, 1);
    });
  });

  group('Mémoire tampon et en-têtes appliqués à la lecture (US15)', () {
    late PlayerTestBed bed;
    late ProviderContainer container;

    setUp(() {
      bed = PlayerTestBed();
      addTearDown(bed.service.dispose);
      container = ProviderContainer(
        overrides: [...bed.overrides, defaultHeadersFromSettings],
      );
      addTearDown(container.dispose);
    });

    Future<void> play(int index) async {
      await container
          .read(livePlayerProvider.notifier)
          .start(testGroup, index, appLanguage: 'fr');
      await flush();
    }

    test(
      '3 s par défaut ; un changement vaut dès la lecture suivante',
      () async {
        await play(0);
        expect(bed.engine.opens.last.media.buffer, const Duration(seconds: 3));

        await container
            .read(settingsControllerProvider.notifier)
            .setBufferSeconds(10);
        // La lecture en cours n'est pas rouverte.
        expect(bed.engine.opens, hasLength(1));

        await container.read(livePlayerProvider.notifier).next();
        await flush();
        expect(bed.engine.opens.last.media.buffer, const Duration(seconds: 10));
      },
    );

    test('valeurs proposées : 1, 3, 5 ou 10 s', () {
      expect(AppSettings.bufferChoices, [1, 3, 5, 10]);
    });

    test('en-têtes par défaut : User-Agent dastv/<version>, Referer vide, '
        'puis ceux des réglages ; ceux de la chaîne priment', () async {
      expect(
        container.read(defaultHeadersProvider),
        const SourceHeaders(userAgent: 'dastv/$appVersion'),
      );
      await play(0);
      expect(bed.engine.opens.last.media.userAgent, 'dastv/$appVersion');
      expect(bed.engine.opens.last.media.referer, isNull);

      await container
          .read(settingsControllerProvider.notifier)
          .setHeaders(
            userAgent: 'Lecteur/2.0',
            referer: 'http://portail.example.test/',
          );
      await play(1);
      expect(bed.engine.opens.last.media.userAgent, 'Lecteur/2.0');
      expect(
        bed.engine.opens.last.media.referer,
        'http://portail.example.test/',
      );

      await container
          .read(livePlayerProvider.notifier)
          .start(
            [testChannel(9, 'Atlas Info', userAgent: 'Chaine/1.0')],
            0,
            appLanguage: 'fr',
          );
      await flush();
      expect(bed.engine.opens.last.media.userAgent, 'Chaine/1.0');
      expect(
        bed.engine.opens.last.media.referer,
        'http://portail.example.test/',
      );
    });
  });
}
