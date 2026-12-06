import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/features/epg/data/drift_default_guide_store.dart';
import 'package:dastv/features/epg/domain/default_guide.dart';
import 'package:dastv/features/epg/domain/epg_importer.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Réglages et état du guide par défaut dans la table `settings` (ADR 0026).
void main() {
  late AppDatabase db;
  late DriftDefaultGuideStore store;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = DriftDefaultGuideStore(db);
  });
  tearDown(() => db.close());

  test('rien d\'enregistré : éteint, adresse proposée, pas encore '
      'proposé', () async {
    final status = await store.load();
    expect(status, DefaultGuideStatus.initial);
    expect(status.enabled, isFalse);
    expect(status.url, defaultGuideUrl);
    expect(status.offered, isFalse);
  });

  test('aller-retour de tous les champs', () async {
    final status = DefaultGuideStatus(
      enabled: true,
      url: 'https://guide.example.test/guide.xml.gz',
      mobileData: true,
      offered: true,
      etag: '"v1"',
      updatedAt: DateTime.utc(2026, 12, 6, 6, 17),
      programmeCount: 1234,
      failure: EpgImportFailure.download,
      stale: true,
    );
    await store.save(status);
    expect(await store.load(), status);

    // Revenu à l'état initial : la ligne disparaît.
    await store.save(DefaultGuideStatus.initial);
    expect(await db.select(db.settings).get(), isEmpty);
  });

  test('valeur illisible : état initial', () async {
    await db
        .into(db.settings)
        .insert(
          SettingsCompanion.insert(
            cle: defaultGuideSettingKey,
            valeur: 'pas du json',
            majLe: DateTime.utc(2026, 12, 6),
          ),
        );
    expect(await store.load(), DefaultGuideStatus.initial);
  });

  test('pays de l\'appareil : code de deux lettres en minuscules, sinon '
      'rien', () async {
    Future<String?> stored() async => (await db.select(db.settings).get())
        .where((row) => row.cle == 'epg_country')
        .firstOrNull
        ?.valeur;
    await store.saveCountry('FR');
    expect(await stored(), '"fr"');
    await store.saveCountry('fr-FR; DROP TABLE');
    expect(await stored(), isNull);
    await store.saveCountry(null);
    expect(await stored(), isNull);
  });

  test('mise à jour due : éteint jamais ; allumé après 24 h, sans date ou '
      'avec de nouvelles chaînes', () {
    final now = DateTime.utc(2026, 12, 6, 12);
    expect(DefaultGuideStatus.initial.isDue(now), isFalse);
    final on = DefaultGuideStatus(
      enabled: true,
      updatedAt: now.subtract(const Duration(hours: 23)),
    );
    expect(on.isDue(now), isFalse);
    expect(on.copyWith(stale: true).isDue(now), isTrue);
    expect(on.copyWith(updatedAt: () => null).isDue(now), isTrue);
    expect(
      on
          .copyWith(updatedAt: () => now.subtract(const Duration(hours: 24)))
          .isDue(now),
      isTrue,
    );
  });
}
