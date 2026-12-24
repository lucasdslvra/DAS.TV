import 'package:dastv/features/player/data/exo_engine.dart';
import 'package:dastv/features/player/data/tv_video_view.dart';
import 'package:dastv/features/player/domain/player_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Échanges avec `ExoVideoPlayer.kt` (T12, ADR 0035).
void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  late List<MethodCall> calls;
  late ExoEngine engine;

  setUp(() {
    calls = [];
    binding.defaultBinaryMessenger.setMockMethodCallHandler(exoChannel, (
      call,
    ) async {
      calls.add(call);
      return null;
    });
    engine = ExoEngine(lowEnd: true);
  });

  tearDown(() async {
    await engine.dispose();
    binding.defaultBinaryMessenger.setMockMethodCallHandler(exoChannel, null);
  });

  Future<void> emit(int id, String type, Object? value) async {
    await binding.defaultBinaryMessenger.handlePlatformMessage(
      exoChannel.name,
      exoChannel.codec.encodeMethodCall(
        MethodCall('event', {'id': id, 'type': type, 'value': value}),
      ),
      (_) {},
    );
    await Future<void>.delayed(Duration.zero);
  }

  final media = PlayableMedia(
    url: Uri.parse('http://stream.example.test/live/1.ts'),
    userAgent: 'dastv/1',
    buffer: const Duration(seconds: 5),
  );

  test('ouverture : URL, en-têtes, tampon et reprise', () async {
    await engine.open(media, play: true, start: const Duration(seconds: 2));
    final args = calls.single.arguments as Map;
    expect(calls.single.method, 'open');
    expect(args['headers'], {'User-Agent': 'dastv/1'});
    expect(args['bufferMs'], 5000);
    expect(args['startMs'], 2000);
    expect(args['live'], isTrue);
    expect(args['maxBytes'], 32 * 1024 * 1024);
  });

  test('les événements d\'une chaîne quittée sont ignorés', () async {
    final positions = <Duration>[];
    engine.position.listen(positions.add);
    await engine.open(media, play: true);
    await engine.open(media, play: true);
    await emit(1, 'position', 9000);
    await emit(2, 'position', 1000);
    expect(positions, [const Duration(seconds: 1)]);
    await engine.stop();
    await emit(2, 'position', 2000);
    expect(positions, hasLength(1));
  });

  test('pistes et erreurs', () async {
    final tracks = <MediaTracks>[];
    final errors = <PlayerFailureKind>[];
    engine.tracks.listen(tracks.add);
    engine.errors.listen(errors.add);
    await engine.open(media, play: true);
    await emit(1, 'tracks', {
      'audio': [
        {'id': '1:0', 'title': null, 'language': 'fr', 'selected': false},
        {'id': '2:0', 'title': 'VO', 'language': 'en', 'selected': true},
      ],
      'subtitles': <Object?>[],
    });
    expect(tracks.single.audio.map((t) => t.language), ['fr', 'en']);
    expect(tracks.single.selectedAudioId, '2:0');
    expect(tracks.single.selectedSubtitleId, isNull);

    await emit(1, 'error', {'code': 'X', 'unsupported': true});
    await emit(1, 'error', {'code': 'Y', 'unsupported': false});
    expect(errors, [PlayerFailureKind.unsupported, PlayerFailureKind.network]);
  });

  testWidgets('le trou suit la vidéo, même pendant un défilement', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final rects = <Rect>[];
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ListView(
          controller: scroll,
          children: [
            const SizedBox(height: 50),
            SizedBox(height: 100, child: VideoHole(onRect: rects.add)),
            const SizedBox(height: 2000),
          ],
        ),
      ),
    );
    expect(rects.single.top, 100);
    expect(rects.single.height, 200);
    scroll.jumpTo(20);
    await tester.pump();
    expect(rects.last.top, 60);
  });
}
