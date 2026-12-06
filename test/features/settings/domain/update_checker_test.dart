import 'package:dastv/core/network/network_exception.dart';
import 'package:dastv/features/settings/domain/settings_repository.dart';
import 'package:dastv/features/settings/domain/update_checker.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../player/presentation/live_player_fakes.dart';
import '../presentation/settings_fakes.dart';

/// Réglages dont la lecture ou l'écriture de la date échoue.
final class _BrokenStore implements SettingsRepository {
  @override
  Future<AppSettings> load() async => AppSettings.defaults;

  @override
  Future<void> save(AppSettings settings) async {}

  @override
  Future<DateTime?> lastUpdateCheck() => Future.error(StateError('base'));

  @override
  Future<void> saveLastUpdateCheck(DateTime at) =>
      Future.error(StateError('base'));
}

void main() {
  group('Vérification des mises à jour (US17)', () {
    late FakeReleaseSource source;
    late FakeSettings store;
    late DateTime now;

    setUp(() {
      source = FakeReleaseSource();
      store = FakeSettings();
      now = DateTime.utc(2026, 12, 7, 9);
    });

    UpdateChecker checker({
      String current = '1.0.0',
      SettingsRepository? storeOverride,
    }) => UpdateChecker(
      source: source,
      store: storeOverride ?? store,
      current: AppVersion.parse(current),
      clock: () => now,
    );

    test(
      'version plus récente : proposée, avec la page de la release',
      () async {
        source.release = testRelease('v1.1.0');
        final result = await checker().checkAtStartup();
        expect(result, isA<UpdateAvailable>());
        final available = result as UpdateAvailable;
        expect(available.release.version.toString(), '1.1.0');
        expect(available.current.toString(), '1.0.0');
        expect(
          available.release.pageUrl.toString(),
          'https://github.com/lucasdslvra/DAS.TV/releases/tag/v1.1.0',
        );
      },
    );

    test('même version ou plus ancienne : à jour', () async {
      for (final tag in ['v1.0.0', 'v0.9.0', 'v1.0.0-rc3']) {
        source.release = testRelease(tag);
        expect(await checker().checkNow(), isA<UpToDate>(), reason: tag);
      }
    });

    test('au démarrage, au plus une fois par 24 h', () async {
      source.release = testRelease('v1.1.0');
      expect(await checker().checkAtStartup(), isA<UpdateAvailable>());
      expect(store.lastCheck, now);
      expect(source.calls, 1);

      now = now.add(const Duration(hours: 23, minutes: 59));
      expect(await checker().checkAtStartup(), isA<UpdateCheckSkipped>());
      expect(source.calls, 1);

      now = now.add(const Duration(minutes: 1));
      expect(await checker().checkAtStartup(), isA<UpdateAvailable>());
      expect(source.calls, 2);
    });

    test('date enregistrée en UTC avant la requête', () async {
      now = DateTime(2026, 12, 7, 10); // heure locale
      source.error = const NetworkException(NetworkErrorKind.connection);
      await checker().checkAtStartup();
      expect(store.lastCheck, now.toUtc());
      expect(store.lastCheck!.isUtc, isTrue);
    });

    test('hors ligne : échec, et pas de nouvel essai avant 24 h', () async {
      source.error = const NetworkException(NetworkErrorKind.connection);
      final result = await checker().checkAtStartup();
      expect(result, isA<UpdateCheckFailed>());
      expect((result as UpdateCheckFailed).error, isA<NetworkException>());

      now = now.add(const Duration(hours: 1));
      expect(await checker().checkAtStartup(), isA<UpdateCheckSkipped>());
      expect(source.calls, 1);
    });

    test('réponse illisible ou erreur du serveur : échec', () async {
      for (final error in [
        const FormatException('JSON'),
        const NetworkException(NetworkErrorKind.badStatus, statusCode: 403),
        const NetworkException(NetworkErrorKind.timeout),
      ]) {
        source.error = error;
        expect(await checker().checkNow(), isA<UpdateCheckFailed>());
      }
    });

    test('à la demande : sans limite d\'une par jour', () async {
      await checker().checkNow();
      await checker().checkNow();
      expect(source.calls, 2);
    });

    test('date dans le futur (horloge reculée) : vérification', () async {
      store.lastCheck = now.add(const Duration(days: 3));
      await checker().checkAtStartup();
      expect(source.calls, 1);
    });

    test('date illisible ou non enregistrable : vérification quand même', () {
      final broken = _BrokenStore();
      source.release = testRelease('v2.0.0');
      expect(
        checker(storeOverride: broken).checkAtStartup(),
        completion(isA<UpdateAvailable>()),
      );
    });
  });
}
