import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/features/epg/domain/default_guide.dart';
import 'package:dastv/features/epg/presentation/epg_providers.dart';
import 'package:dastv/features/sources/presentation/sources_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import '../../epg/epg_fakes.dart';
import '../../sources/presentation/sources_fakes.dart';
import '../pairing_fakes.dart';

/// Écran TV avec jumelage en mémoire, import et guide simulés (US09).
final class PairingTestBed {
  PairingTestBed({this.address = fakeTvAddress}) : host = FakePairingHost();

  /// Adresse locale de la TV ; `null` = aucun réseau.
  final String? address;
  final FakePairingHost host;
  final repository = FakeSourceRepository();
  final loader = FakeLoader();
  final importer = FakeImporter();
  final xtream = FakeXtreamImporter();

  /// Guide par défaut déjà proposé : aucune question après l'ajout.
  final guideStore = FakeDefaultGuideStore(
    const DefaultGuideStatus(offered: true),
  );

  Future<void> pump(WidgetTester tester, Widget screen) async {
    setSurface(tester, const Size(1920, 1080));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sourceRepositoryProvider.overrideWithValue(repository),
          playlistLoaderProvider.overrideWithValue(loader),
          playlistImporterProvider.overrideWithValue(importer),
          xtreamImporterProvider.overrideWithValue(xtream),
          epgImporterProvider.overrideWithValue(FakeEpgImporter()),
          defaultGuideStoreProvider.overrideWithValue(guideStore),
          ...pairingOverrides(host: host, address: address),
        ],
        child: verreHarness(screen, formFactor: FormFactor.tv, center: false),
      ),
    );
    // Adresse locale, puis démarrage du serveur.
    await tester.pump();
    await tester.pump();
  }
}
