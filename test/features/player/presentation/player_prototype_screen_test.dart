import 'package:dastv/app/router.dart';
import 'package:dastv/features/player/data/engine_player_service.dart';
import 'package:dastv/features/player/presentation/player_prototype_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import '../data/player_fakes.dart';

void main() {
  group('Route /dev/player (T03)', () {
    test('existe avec les routes de développement', () {
      final router = buildRouter();
      addTearDown(router.dispose);
      expect(
        router.configuration
            .findMatch(Uri.parse(AppRoutes.playerPrototype))
            .isNotEmpty,
        isTrue,
      );
    });

    test('n\'existe pas sans les routes de développement (release)', () {
      final router = buildRouter(enableDevRoutes: false);
      addTearDown(router.dispose);
      expect(
        router.configuration
            .findMatch(Uri.parse(AppRoutes.playerPrototype))
            .isEmpty,
        isTrue,
      );
    });
  });

  group('Prototype de lecture (T03)', () {
    late FakePlayerEngine engine;
    late EnginePlayerService service;

    Future<void> pumpScreen(WidgetTester tester) async {
      // Haut : la vidéo 16/9 occupe la largeur, l'état est en dessous.
      setSurface(tester, const Size(1280, 1600));
      engine = FakePlayerEngine();
      service = EnginePlayerService(
        engine: engine,
        wakelock: FakeWakelock(),
        delay: FakeDelays().call,
      );
      await tester.pumpWidget(
        verreHarness(
          PlayerPrototypeScreen(
            createService: () => service,
            buildVideoView: (context, service) =>
                const SizedBox(key: Key('video')),
          ),
          center: false,
        ),
      );
    }

    testWidgets('lit le flux HTTP en clair et affiche l\'état', (tester) async {
      await pumpScreen(tester);
      expect(find.byKey(const Key('video')), findsOneWidget);
      expect(find.text('État : arrêté'), findsOneWidget);

      await tester.tap(find.text('HLS en HTTP en clair'));
      await tester.pump();
      expect(engine.opens.single.media.url, PrototypeStreams.hlsHttp);
      expect(find.text('État : ouverture'), findsOneWidget);

      engine.startPlayback(from: const Duration(seconds: 61));
      // Événement livré, puis image reconstruite.
      await tester.pump();
      await tester.pump();
      expect(find.text('État : lecture'), findsOneWidget);
      expect(find.text('Position : 0:01:02'), findsOneWidget);
    });

    test('le même flux de test, en HTTPS et en HTTP en clair', () {
      expect(PrototypeStreams.hlsHttps.scheme, 'https');
      expect(PrototypeStreams.hlsHttp.scheme, 'http');
      expect(PrototypeStreams.hlsHttp.path, PrototypeStreams.hlsHttps.path);
    });

    testWidgets('libère le lecteur en quittant l\'écran', (tester) async {
      await pumpScreen(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(flush);
      expect(engine.disposes, 1);
    });
  });
}
