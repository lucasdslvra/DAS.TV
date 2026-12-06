import 'package:dastv/features/epg/domain/default_guide.dart';
import 'package:dastv/features/epg/presentation/epg_providers.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:dastv/features/sources/presentation/sources_providers.dart';
import 'package:dastv/features/sources/presentation/startup_refresh.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import '../../sources/presentation/sources_fakes.dart';
import '../epg_fakes.dart';

/// Purge RG5 au lancement (US04, décision du 30/11/2026), avant le
/// rafraîchissement des sources de plus de 24 h (RG4).
void main() {
  late FakeEpgRepository epg;
  late FakeSourceRepository sources;
  late FakeLoader loader;
  late FakeEpgImporter importer;
  late FakeDefaultGuideStore guideStore;

  setUp(() {
    epg = FakeEpgRepository();
    loader = FakeLoader();
    importer = FakeEpgImporter();
    guideStore = FakeDefaultGuideStore();
    sources = FakeSourceRepository.withSources([
      fakeSource(
        1,
        'Maison',
        updatedAt: testNow.subtract(const Duration(days: 2)),
      ),
    ]);
  });

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          epgRepositoryProvider.overrideWithValue(epg),
          clockProvider.overrideWithValue(() => testNow),
          sourceRepositoryProvider.overrideWithValue(sources),
          playlistLoaderProvider.overrideWithValue(loader),
          playlistImporterProvider.overrideWithValue(FakeImporter()),
          playlistFilePickerProvider.overrideWithValue(() async => null),
          epgImporterProvider.overrideWithValue(importer),
          defaultGuideStoreProvider.overrideWithValue(guideStore),
          deviceCountryProvider.overrideWithValue(() => 'FR'),
        ],
        child: verreHarness(
          const StartupSourceRefresh(child: SizedBox.shrink()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('le guide est purgé au lancement, puis les sources anciennes '
      'se rafraîchissent', (tester) async {
    await pump(tester);
    expect(epg.purges, [testNow]);
    expect(loader.requests, hasLength(1));
  });

  testWidgets('une purge en échec n\'empêche pas le rafraîchissement', (
    tester,
  ) async {
    epg.purgeError = StateError('base inaccessible');
    await pump(tester);
    expect(epg.purges, [testNow]);
    expect(loader.requests, hasLength(1));
  });

  testWidgets('fichiers de guide temporaires supprimés ; guide par défaut '
      'mis à jour après le rafraîchissement des sources (ADR 0026)', (
    tester,
  ) async {
    guideStore.status = DefaultGuideStatus(
      enabled: true,
      offered: true,
      updatedAt: testNow.subtract(const Duration(days: 2)).toUtc(),
    );
    await pump(tester);
    expect(importer.temporaryCleanups, 1);
    expect(loader.requests, hasLength(1));
    expect(importer.defaults, isEmpty, reason: 'après les sources');

    // Rafraîchissement terminé (échec réseau) : au tour du guide par défaut.
    loader.last!.completer.completeError(
      const PlaylistImportException(PlaylistImportFailure.unreachable),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(importer.defaults, hasLength(1));
    expect(guideStore.country, 'FR');
    // Arrêt : la vérification horaire s'arrête avec l'app.
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
