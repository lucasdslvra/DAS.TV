// Prototype de lecture (T03) : lecture réelle par libmpv, sur appareil,
// émulateur, simulateur ou poste de bureau.
//
//   flutter test integration_test/player_prototype_test.dart -d <appareil>
//
// Sur iOS, le job GitHub Actions `ios-prototype` l'exécute sur simulateur,
// avec et sans exception ATS (voir ADR 0007).
import 'dart:convert';
import 'dart:io';

import 'package:dastv/app/app.dart';
import 'package:dastv/core/design/theme/verre_theme_data.dart';
import 'package:dastv/core/l10n/generated/app_localizations.dart';
import 'package:dastv/features/player/data/media_kit_player_service.dart';
import 'package:dastv/features/player/data/media_kit_video_view.dart';
import 'package:dastv/features/player/domain/player_service.dart';
import 'package:dastv/features/player/presentation/player_prototype_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// Délai laissé au flux pour démarrer (réseau de CI, simulateur lent).
const _startTimeout = Duration(seconds: 60);

/// Position à atteindre pour considérer que l'image avance vraiment.
const _minPosition = Duration(seconds: 3);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initPlayerEngine);

  Future<void> expectPlays(
    WidgetTester tester, {
    required String button,
    required Uri url,
  }) async {
    MediaKitPlayerService? service;
    // Journal mpv (URL masquées), affiché en CI pour diagnostiquer un échec.
    final log = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: buildVerreTheme(Brightness.dark),
        locale: const Locale('fr'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: PlayerPrototypeScreen(
          createService: () {
            final created = createMediaKitPlayerService(verboseLog: true);
            created.diagnostics.listen((line) {
              log.add(line);
              debugPrint('mpv $line');
            });
            return service = created;
          },
          buildVideoView: (context, service) =>
              MediaKitVideoView(service: service),
        ),
      ),
    );
    await tester.tap(find.text(button));
    await tester.pump();

    final player = service!;
    final deadline = DateTime.now().add(_startTimeout);
    while (DateTime.now().isBefore(deadline)) {
      await tester.pump(const Duration(milliseconds: 500));
      final status = player.state.status;
      if (status == PlaybackStatus.failed) break;
      if (status == PlaybackStatus.playing && player.position >= _minPosition) {
        break;
      }
    }
    expect(
      player.state.status,
      PlaybackStatus.playing,
      reason:
          'flux ${url.scheme} : ${player.state}\n'
          'journal mpv :\n${log.join('\n')}',
    );
    expect(player.position, greaterThanOrEqualTo(_minPosition));
    expect(find.text('État : lecture'), findsOneWidget);

    // Quitter l'écran libère le lecteur.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('libmpv lit le flux HLS en HTTPS', (tester) async {
    await expectPlays(
      tester,
      button: 'HLS en HTTPS',
      url: PrototypeStreams.hlsHttps,
    );
  });

  testWidgets('libmpv lit le flux HLS en HTTP en clair', (tester) async {
    await expectPlays(
      tester,
      button: 'HLS en HTTP en clair',
      url: PrototypeStreams.hlsHttp,
    );
  });

  testWidgets('le client HTTP Dart charge une playlist en HTTP en clair', (
    tester,
  ) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 20);
    addTearDown(client.close);
    final body = await tester.runAsync(() async {
      final request = await client.getUrl(PrototypeStreams.hlsHttp);
      final response = await request.close();
      expect(response.statusCode, HttpStatus.ok);
      return response.transform(utf8.decoder).join();
    });
    expect(body, startsWith('#EXTM3U'));
  });
}
