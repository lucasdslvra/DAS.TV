// Version d'essai TV (T12, ADR 0035) : ExoPlayer sous l'app, mpv en secours.
//
//   DASTV_ESSAI=true flutter test integration_test/tv_trial_test.dart \
//     --dart-define=DASTV_ESSAI=true --dart-define=DASTV_TEST_HOST=<serveur>
//
// Flux générés par tool/essai/flux_de_test.sh. Les images sont capturées de
// l'extérieur (`adb screencap`) : la vidéo n'est pas dans l'image de Flutter.
import 'dart:convert';
import 'dart:io';

import 'package:dastv/app/app.dart';
import 'package:dastv/app/providers.dart';
import 'package:dastv/app/router.dart';
import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/core/database/database_provider.dart';
import 'package:dastv/core/utils/app_log.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/channels/presentation/channels_providers.dart';
import 'package:dastv/features/player/data/media_kit_engine.dart';
import 'package:dastv/features/player/data/tv_player_service.dart';
import 'package:dastv/features/player/domain/player_service.dart';
import 'package:dastv/features/player/presentation/live_player_controller.dart';
import 'package:dastv/features/player/presentation/player_providers.dart';
import 'package:dastv/features/sources/data/drift_playlist_importer.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

const _host = String.fromEnvironment(
  'DASTV_TEST_HOST',
  defaultValue: 'http://10.0.2.2:8000',
);

const _playlist =
    '''
#EXTM3U
#EXTINF:-1 group-title="Démo",Canal Nord
$_host/direct.ts
#EXTINF:-1 group-title="Démo",Atlas Info
$_host/hls
#EXTINF:-1 group-title="Démo",Rivage
$_host/mp2.ts
''';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('lecture TV : ExoPlayer, HLS sans extension, relais de mpv', (
    tester,
  ) async {
    expect(tvPlayerTrial, isTrue, reason: 'DASTV_ESSAI=true manquant');
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.runAsync(
      () => DriftPlaylistImporter(db).importNewSource(
        draft: const M3uSourceDraft(name: 'Démo', url: 'file:///demo.m3u'),
        bytes: utf8.encode(_playlist),
        untitledName: 'Chaîne {n}',
      ),
    );
    final router = buildRouter(enableDevRoutes: false);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...appProviderOverrides,
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: DastvApp(isTv: true, locale: const Locale('fr'), router: router),
      ),
    );
    await tester.pump(const Duration(seconds: 3));

    final container = ProviderScope.containerOf(
      tester.element(find.byType(DastvApp)),
    );
    final channels = await container
        .read(channelRepositoryProvider)
        .watchChannels(const AllChannels())
        .first;
    Channel named(String name) => channels.firstWhere((c) => c.name == name);
    final service = container.read(playerServiceProvider) as TvPlayerService;
    final player = container.read(livePlayerProvider.notifier);
    // Journal du test : états, erreurs et mesures.
    AppLog.debugSink = (level, line) => debugPrint('ESSAI $line');
    addTearDown(() => AppLog.debugSink = null);
    service.states.listen(
      (state) => debugPrint('ESSAI état ${state.status.name}'),
    );

    Future<void> play(String name) async {
      await player.start([named(name)], 0, appLanguage: 'fr');
      final deadline = DateTime.now().add(const Duration(seconds: 60));
      while (DateTime.now().isBefore(deadline)) {
        await tester.pump(const Duration(milliseconds: 250));
        if (service.state.status == PlaybackStatus.failed) break;
        if (service.state.status == PlaybackStatus.playing &&
            service.position >= const Duration(seconds: 3)) {
          break;
        }
      }
      debugPrint(
        'ESSAI $name : ${service.state.status.name} à ${service.position}',
      );
    }

    /// Fait photographier l'écran par l'hôte (tool/essai/serveur.py).
    Future<void> capture(String name) async {
      final stats = await service.stats();
      debugPrint(
        'ESSAI $name : ${stats.engine}, ${stats.decoder}, '
        '${stats.width}x${stats.height}, ${stats.dropped} perdues, '
        '${stats.memoryMb} Mo',
      );
      await tester.runAsync(() async {
        final client = HttpClient();
        final request = await client.getUrl(Uri.parse('$_host/capture/$name'));
        await (await request.close()).drain<void>();
        client.close();
      });
    }

    await player.start([named('Canal Nord')], 0, appLanguage: 'fr');
    router.push<void>(AppRoutes.livePlayer).ignore();
    await play('Canal Nord');
    expect(service.state.status, PlaybackStatus.playing);
    expect(service.engine.active.value, service.exo);
    expect(service.tracks.audio.map((t) => t.language), ['en', 'fr']);
    // La langue préférée est appliquée par le contrôleur.
    expect(service.tracks.selectedAudioId, service.tracks.audio.last.id);
    await capture('direct');

    // Mesures (touche Menu), puis la même chaîne avec mpv, puis retour.
    await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('images perdues'), findsOneWidget);
    await capture('mesures');
    await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
    await tester.pump(const Duration(seconds: 12));
    expect(service.engine.active.value, isA<MediaKitEngine>());
    await capture('mpv');
    await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
    await tester.pump(const Duration(seconds: 5));
    expect(service.engine.active.value, service.exo);
    expect(find.textContaining('images perdues'), findsNothing);
    expect(service.state.status, PlaybackStatus.playing);

    await play('Atlas Info');
    expect(service.state.status, PlaybackStatus.playing);
    expect(service.engine.active.value, service.exo);
    await capture('hls');

    // Son sans décodeur : mpv prend le relais tout seul.
    await play('Rivage');
    expect(service.engine.active.value, isA<MediaKitEngine>());
    expect(service.state.status, PlaybackStatus.playing);
    await capture('relais');

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }, timeout: const Timeout(Duration(minutes: 5)));
}
