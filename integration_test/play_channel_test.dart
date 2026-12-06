// Parcours de la spec « Import → liste → lecture d'un flux HLS de test »
// (US02) : lecture réelle par libmpv, sur appareil, émulateur ou poste de
// bureau.
//
//   flutter test integration_test/play_channel_test.dart -d <appareil>
//
// Critère « la lecture démarre en moins de 3 s sur une connexion correcte » :
// le temps entre le tap sur la chaîne et la première image est affiché et
// comparé au budget. Sur un réseau lent (CI), le relâcher avec
// `--dart-define=DASTV_START_BUDGET_MS=<ms>`.
import 'dart:convert';

import 'package:dastv/app/app.dart';
import 'package:dastv/app/providers.dart';
import 'package:dastv/app/router.dart';
import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/core/database/database_provider.dart';
import 'package:dastv/features/player/data/media_kit_player_service.dart';
import 'package:dastv/features/player/domain/player_service.dart';
import 'package:dastv/features/player/presentation/player_providers.dart';
import 'package:dastv/features/sources/data/drift_playlist_importer.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// Budget de démarrage (spec : moins de 3 s sur 20 Mbit/s ou plus).
const _startBudget = Duration(
  milliseconds: int.fromEnvironment(
    'DASTV_START_BUDGET_MS',
    defaultValue: 3000,
  ),
);

/// Délai maximal d'attente avant de conclure à un échec.
const _timeout = Duration(seconds: 60);

/// Playlist de test : noms fictifs de la charte, flux libres de droits
/// (Big Buck Bunny, CC-BY 3.0, Blender Foundation, servi par Mux pour les
/// tests de lecteurs), en HTTPS puis en HTTP en clair.
const _playlist = '''
#EXTM3U
#EXTINF:-1 group-title="Démo",Canal Nord
https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8
#EXTINF:-1 group-title="Démo",Atlas Info
http://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8
''';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initPlayerEngine);

  testWidgets('import, liste, tap : la chaîne démarre dans le budget', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.runAsync(
      () => DriftPlaylistImporter(db).importNewSource(
        draft: const M3uSourceDraft(name: 'Démo', url: 'file:///demo.m3u'),
        bytes: utf8.encode(_playlist),
        untitledName: 'Chaîne {n}',
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...appProviderOverrides,
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: DastvApp(
          locale: const Locale('fr'),
          router: buildRouter(enableDevRoutes: false),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Accueil encore vide (US14) → écran Direct.
    await tester.tap(find.text('Voir les chaînes'));
    await tester.pumpAndSettle();
    expect(find.text('Canal Nord'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.text('Canal Nord')),
    );
    final player = container.read(playerServiceProvider);

    final stopwatch = Stopwatch()..start();
    await tester.tap(find.text('Canal Nord'));
    while (stopwatch.elapsed < _timeout) {
      await tester.pump(const Duration(milliseconds: 50));
      final status = player.state.status;
      if (status == PlaybackStatus.playing || status == PlaybackStatus.failed) {
        break;
      }
    }
    stopwatch.stop();
    debugPrint('Démarrage de la lecture : ${stopwatch.elapsedMilliseconds} ms');

    expect(player.state.status, PlaybackStatus.playing);
    expect(
      stopwatch.elapsed,
      lessThan(_startBudget),
      reason: 'démarrage en ${stopwatch.elapsedMilliseconds} ms',
    );

    // Première image : l'historique est écrit (sans doublon, US02).
    await tester.pump(const Duration(seconds: 1));
    final history = await tester.runAsync(() => db.select(db.history).get());
    expect(history, hasLength(1));
    expect(history!.single.streamUrl, startsWith('https://test-streams'));

    // Quitter l'app libère le lecteur.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
