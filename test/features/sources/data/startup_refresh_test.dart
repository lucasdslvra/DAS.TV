import 'dart:convert';

import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:dastv/features/sources/domain/refresh_policy.dart';
import 'package:dastv/features/sources/domain/source_naming.dart';
import 'package:dastv/features/sources/presentation/source_refresh_controller.dart';
import 'package:dastv/features/sources/presentation/sources_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../presentation/sources_fakes.dart';

final _now = DateTime.utc(2026, 12, 6, 20);

/// US11, RG4 : au lancement, une source active mise à jour il y a plus de
/// 24 h se rafraîchit en arrière-plan, l'une après l'autre.
void main() {
  group('Règle du lancement (RG4)', () {
    test('plus de 24 h : à rafraîchir ; 24 h ou moins : non', () {
      final old = fakeSource(
        1,
        'Maison',
        updatedAt: _now.subtract(const Duration(hours: 24, minutes: 1)),
      );
      final exact = fakeSource(
        2,
        'Bureau',
        updatedAt: _now.subtract(const Duration(hours: 24)),
      );
      final recent = fakeSource(
        3,
        'Chalet',
        updatedAt: _now.subtract(const Duration(hours: 3)),
      );
      expect(needsStartupRefresh(old, _now), isTrue);
      expect(needsStartupRefresh(exact, _now), isFalse);
      expect(needsStartupRefresh(recent, _now), isFalse);
    });

    test('jamais mise à jour : à rafraîchir', () {
      expect(
        needsStartupRefresh(fakeSource(1, 'Maison', neverUpdated: true), _now),
        isTrue,
      );
    });

    test('désactivée ou fichier local : jamais au lancement', () {
      final old = _now.subtract(const Duration(days: 3));
      expect(
        needsStartupRefresh(
          fakeSource(1, 'Maison', active: false, updatedAt: old),
          _now,
        ),
        isFalse,
      );
      expect(
        needsStartupRefresh(
          fakeSource(
            2,
            'Fichier',
            url: localFileSourceUrl('maison.m3u'),
            updatedAt: old,
          ),
          _now,
        ),
        isFalse,
      );
    });

    test('heure locale ou UTC : même décision', () {
      final source = fakeSource(
        1,
        'Maison',
        updatedAt: _now.subtract(const Duration(hours: 25)).toLocal(),
      );
      expect(needsStartupRefresh(source, _now.toLocal()), isTrue);
    });
  });

  group('Rafraîchissement au lancement', () {
    late FakeSourceRepository repository;
    late FakeLoader loader;
    late FakeImporter importer;
    late ProviderContainer container;

    setUp(() {
      final old = _now.subtract(const Duration(days: 2));
      repository = FakeSourceRepository.withSources([
        fakeSource(1, 'Maison', updatedAt: old),
        fakeSource(2, 'Récente', updatedAt: _now),
        fakeSource(3, 'Bureau', updatedAt: old),
        fakeSource(4, 'Éteinte', updatedAt: old, active: false),
        fakeSource(
          5,
          'Fichier',
          url: localFileSourceUrl('maison.m3u'),
          updatedAt: old,
        ),
      ]);
      loader = FakeLoader();
      importer = FakeImporter();
      container = ProviderContainer(
        overrides: [
          sourceRepositoryProvider.overrideWithValue(repository),
          playlistLoaderProvider.overrideWithValue(loader),
          playlistImporterProvider.overrideWithValue(importer),
          playlistFilePickerProvider.overrideWithValue(
            () async => throw StateError('pas de sélecteur au lancement'),
          ),
        ],
      );
      addTearDown(container.dispose);
    });

    Map<int, SourceActivity> activity() =>
        container.read(sourceRefreshControllerProvider);

    test('seules les sources actives de plus de 24 h, l\'une après '
        'l\'autre, sans bloquer l\'appelant', () async {
      await container
          .read(sourceRefreshControllerProvider.notifier)
          .refreshStale(untitledName: 'Chaîne {n}', now: _now);
      // L'appel rend la main tout de suite : rien n'est encore téléchargé
      // de bout en bout, les deux sources sont en attente ou en cours.
      expect(activity().keys, unorderedEquals([1, 3]));
      await pumpEventQueue();

      // Une seule à la fois : Bureau attend que Maison ait fini.
      expect(loader.requests.map((r) => r.$1.path), ['/1.m3u']);
      loader.last!.completer.complete(utf8.encode('#EXTM3U\n'));
      await pumpEventQueue();
      expect(importer.refreshes, [(1, null)]);
      expect(loader.requests, hasLength(1));
      importer.pending!.complete(
        const ImportReport(sourceId: 1, channelCount: 1),
      );
      await pumpEventQueue();

      expect(loader.requests.map((r) => r.$1.path), ['/1.m3u', '/3.m3u']);
      expect(activity().keys, [3]);
      loader.last!.completer.complete(utf8.encode('#EXTM3U\n'));
      await pumpEventQueue();
      importer.pending!.complete(
        const ImportReport(sourceId: 3, channelCount: 1),
      );
      await pumpEventQueue();

      expect(importer.refreshes, [(1, null), (3, null)]);
      expect(activity(), isEmpty);
    });

    test('un échec ne bloque pas la suite et laisse la source en '
        'erreur', () async {
      await container
          .read(sourceRefreshControllerProvider.notifier)
          .refreshStale(untitledName: 'Chaîne {n}', now: _now);
      await pumpEventQueue();
      loader.last!.completer.completeError(
        const PlaylistImportException(PlaylistImportFailure.unreachable),
      );
      await pumpEventQueue();

      expect(activity()[1], isA<SourceFailed>());
      expect(loader.requests.map((r) => r.$1.path), ['/1.m3u', '/3.m3u']);
    });

    test('rien à rafraîchir : aucun téléchargement', () async {
      repository.sources
        ..clear()
        ..add(fakeSource(1, 'Maison', updatedAt: _now));
      await container
          .read(sourceRefreshControllerProvider.notifier)
          .refreshStale(untitledName: 'Chaîne {n}', now: _now);
      await pumpEventQueue();
      expect(loader.requests, isEmpty);
      expect(activity(), isEmpty);
    });
  });
}
