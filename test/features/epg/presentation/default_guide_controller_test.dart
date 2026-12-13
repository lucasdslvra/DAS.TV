import 'dart:async';

import 'package:dastv/features/epg/domain/default_guide.dart';
import 'package:dastv/features/epg/domain/epg_importer.dart';
import 'package:dastv/features/epg/presentation/default_guide_controller.dart';
import 'package:dastv/features/epg/presentation/epg_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../sources/presentation/sources_fakes.dart';
import '../epg_fakes.dart';

/// Guide par défaut (US04, ADR 0026) : rien sans accord, une mise à jour
/// par jour, Wi-Fi sur téléphone, retrait complet.
void main() {
  late FakeDefaultGuideStore store;
  late FakeEpgImporter importer;
  late bool unmetered;
  late DateTime now;
  late ProviderContainer container;

  final day = DateTime.utc(2026, 12, 6, 8);

  setUp(() {
    store = FakeDefaultGuideStore();
    importer = FakeEpgImporter();
    unmetered = true;
    now = day;
    container = ProviderContainer(
      overrides: [
        defaultGuideStoreProvider.overrideWithValue(store),
        epgImporterProvider.overrideWithValue(importer),
        unmeteredNetworkCheckProvider.overrideWithValue(() async => unmetered),
        clockProvider.overrideWithValue(() => now),
        deviceCountryProvider.overrideWithValue(() => 'FR'),
      ],
    );
    addTearDown(container.dispose);
  });

  DefaultGuideController controller() =>
      container.read(defaultGuideControllerProvider.notifier);
  DefaultGuideState state() => container.read(defaultGuideControllerProvider);

  DefaultGuideStatus enabled({
    DateTime? updatedAt,
    String? etag,
    bool mobileData = false,
  }) => DefaultGuideStatus(
    enabled: true,
    offered: true,
    updatedAt: updatedAt,
    etag: etag,
    mobileData: mobileData,
    programmeCount: updatedAt == null ? null : 10,
  );

  test('sans accord : rien n\'est téléchargé ; la proposition reste à '
      'faire', () async {
    await controller().start();
    expect(importer.defaults, isEmpty);
    expect(state().shouldOffer, isTrue);
    expect(store.country, 'FR');
  });

  test('« Activer » : première mise à jour aussitôt, résultat '
      'enregistré', () async {
    await controller().load();
    await controller().enable();
    await pumpEventQueue();
    expect(importer.defaults.single, (Uri.parse(defaultGuideUrl), null));
    expect(state().updating, isTrue);
    importer.onProgress!(0.4);
    expect(state().progress, 0.4);

    now = day.add(const Duration(minutes: 5));
    importer.pendingDefault!.complete(
      const DefaultGuideImported(programmes: 1234, etag: '"v1"'),
    );
    await pumpEventQueue();
    expect(state().updating, isFalse);
    expect(state().shouldOffer, isFalse);
    expect(store.status.enabled, isTrue);
    expect(store.status.etag, '"v1"');
    expect(store.status.programmeCount, 1234);
    expect(store.status.updatedAt, now);
    expect(store.status.failure, isNull);
  });

  test('« Plus tard » : plus proposé, rien téléchargé', () async {
    await controller().load();
    await controller().decline();
    expect(state().shouldOffer, isFalse);
    expect(store.status.enabled, isFalse);
    expect(importer.defaults, isEmpty);
  });

  test('moins de 24 h : rien ; au-delà : mise à jour avec l\'ETag, fichier '
      'inchangé noté', () async {
    store.status = enabled(
      updatedAt: day.subtract(const Duration(hours: 23)),
      etag: '"v1"',
    );
    await controller().start();
    expect(importer.defaults, isEmpty);

    now = day.add(const Duration(hours: 2));
    final update = controller().updateIfDue();
    await pumpEventQueue();
    expect(importer.defaults.single.$2, '"v1"');
    importer.pendingDefault!.complete(const DefaultGuideUnchanged());
    await update;
    expect(store.status.updatedAt, now);
    expect(store.status.programmeCount, 10, reason: 'guide gardé');
  });

  test('téléphone hors Wi-Fi : en attente ; données mobiles permises : '
      'mise à jour', () async {
    unmetered = false;
    store.status = enabled();
    await controller().start();
    expect(importer.defaults, isEmpty);
    expect(state().waitingForWifi, isTrue);

    await controller().setMobileData(true);
    await pumpEventQueue();
    expect(importer.defaults, hasLength(1));
    expect(state().waitingForWifi, isFalse);
  });

  test('« Mettre à jour maintenant » : sans attendre 24 h ni le '
      'Wi-Fi', () async {
    unmetered = false;
    store.status = enabled(updatedAt: day, etag: '"v1"');
    await controller().load();
    final update = controller().updateNow();
    await pumpEventQueue();
    expect(importer.defaults, hasLength(1));
    expect(importer.defaults.single.$2, isNull, reason: 'relu même inchangé');
    // Une seule mise à jour à la fois : la seconde demande attend la
    // première.
    final second = controller().updateNow();
    await pumpEventQueue();
    expect(importer.defaults, hasLength(1));
    importer.pendingDefault!.complete(
      const DefaultGuideImported(programmes: 5, etag: '"v2"'),
    );
    await update;
    await second;
    expect(store.status.etag, '"v2"');
  });

  test('demandes simultanées (démarrage, « Activer », nouvelle source) : '
      'une seule mise à jour', () async {
    store.status = enabled();
    await controller().load();
    final first = controller().updateIfDue();
    final second = controller().updateIfDue();
    final third = controller().updateNow();
    await pumpEventQueue();
    expect(importer.defaults, hasLength(1));
    importer.pendingDefault!.complete(
      const DefaultGuideImported(programmes: 5),
    );
    await Future.wait([first, second, third]);
    expect(importer.defaults, hasLength(1));
  });

  test('échec noté, effacé par la réussite suivante', () async {
    store.status = enabled();
    await controller().load();
    var update = controller().updateNow();
    await pumpEventQueue();
    importer.pendingDefault!.completeError(
      const EpgImportException(EpgImportFailure.download),
    );
    await update;
    expect(store.status.failure, EpgImportFailure.download);
    expect(state().updating, isFalse);

    update = controller().updateNow();
    await pumpEventQueue();
    importer.pendingDefault!.complete(
      const DefaultGuideImported(programmes: 5),
    );
    await update;
    expect(store.status.failure, isNull);
  });

  test('retrait : mise à jour abandonnée, guide effacé, état '
      'remis à zéro', () async {
    store.status = enabled(updatedAt: day, etag: '"v1"');
    await controller().load();
    final update = controller().updateNow();
    await pumpEventQueue();
    var cancelled = false;
    unawaited(importer.defaultCancelled!.then((_) => cancelled = true));

    await controller().disable();
    await pumpEventQueue();
    expect(cancelled, isTrue);
    expect(importer.clears, 1);
    expect(store.status.enabled, isFalse);
    expect(store.status.etag, isNull);
    expect(store.status.updatedAt, isNull);
    expect(state().shouldOffer, isFalse, reason: 'refus noté');

    // L'import finit quand même : effacé à son tour.
    importer.pendingDefault!.complete(
      const DefaultGuideImported(programmes: 5, etag: '"v2"'),
    );
    await update;
    expect(importer.clears, 2);
    expect(store.status.enabled, isFalse);
    expect(store.status.etag, isNull);
  });

  test('nouvelle source : guide relu même inchangé (sans ETag)', () async {
    store.status = enabled(updatedAt: day, etag: '"v1"');
    await controller().load();
    await controller().channelsChanged();
    await pumpEventQueue();
    expect(importer.defaults.single.$2, isNull);
    importer.pendingDefault!.complete(
      const DefaultGuideImported(programmes: 8, etag: '"v1"'),
    );
    await pumpEventQueue();
    expect(store.status.stale, isFalse);

    // Éteint : une nouvelle source ne lance rien.
    await controller().disable();
    await controller().channelsChanged();
    await pumpEventQueue();
    expect(importer.defaults, hasLength(1));
  });

  test('nouvelle source pendant une mise à jour : une autre suit, sans '
      'ETag', () async {
    store.status = enabled(updatedAt: day, etag: '"v1"');
    await controller().load();
    final update = controller().updateNow();
    await pumpEventQueue();
    final first = importer.pendingDefault!;

    // Source ajoutée pendant la lecture : ses chaînes n'étaient pas dans la
    // liste lue au début.
    await controller().channelsChanged();
    await pumpEventQueue();
    expect(importer.defaults, hasLength(1), reason: 'une seule à la fois');
    first.complete(const DefaultGuideImported(programmes: 0, etag: '"v2"'));
    await update;
    expect(store.status.stale, isTrue, reason: 'relecture gardée');

    await pumpEventQueue();
    expect(importer.defaults, hasLength(2));
    expect(importer.defaults.last.$2, isNull);
    importer.pendingDefault!.complete(
      const DefaultGuideImported(programmes: 38, etag: '"v2"'),
    );
    await pumpEventQueue();
    expect(store.status.programmeCount, 38);
    expect(store.status.stale, isFalse);
    expect(importer.defaults, hasLength(2), reason: 'pas de troisième');
  });

  test('dernière lecture sans programme : relue sans ETag', () async {
    store.status = enabled(
      updatedAt: day.subtract(const Duration(hours: 25)),
      etag: '"v1"',
    ).copyWith(programmeCount: () => 0);
    final start = controller().start();
    await pumpEventQueue();
    expect(importer.defaults.single.$2, isNull);
    importer.pendingDefault!.complete(
      const DefaultGuideImported(programmes: 38, etag: '"v2"'),
    );
    await start;
    expect(store.status.programmeCount, 38);
    container.dispose();
  });

  test('nouvelle adresse : relue aussitôt ; vide : adresse proposée', () async {
    store.status = enabled(updatedAt: day, etag: '"v1"');
    await controller().load();
    await controller().setUrl(' https://guide.example.test/autre.xml ');
    await pumpEventQueue();
    expect(importer.defaults.single, (
      Uri.parse('https://guide.example.test/autre.xml'),
      null,
    ));
    importer.pendingDefault!.complete(
      const DefaultGuideImported(programmes: 3),
    );
    await pumpEventQueue();
    await controller().setUrl('');
    expect(store.status.url, defaultGuideUrl);
  });

  test('adresse qui n\'est pas http(s) : échec, sans appel', () async {
    store.status = enabled().copyWith(url: 'ftp://guide.example.test/a.xml');
    await controller().load();
    await controller().updateNow();
    expect(importer.defaults, isEmpty);
    expect(store.status.failure, EpgImportFailure.download);
  });

  testWidgets('app ouverte : vérification toutes les heures', (tester) async {
    store.status = enabled(
      updatedAt: day.subtract(const Duration(hours: 23, minutes: 30)),
    );
    await controller().start();
    expect(importer.defaults, isEmpty);

    now = day.add(const Duration(hours: 1));
    await tester.pump(defaultGuideCheckInterval);
    await tester.pump();
    expect(importer.defaults, hasLength(1));
    container.dispose();
  });
}
