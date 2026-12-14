import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_button.dart';
import 'package:dastv/core/design/widgets/v_player_controls.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/player/domain/player_service.dart';
import 'package:dastv/features/player/presentation/live_player_controller.dart';
import 'package:dastv/features/player/presentation/vod_player_controller.dart';
import 'package:dastv/features/player/presentation/vod_player_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import '../../vod/vod_fakes.dart';
import 'live_player_fakes.dart';

const _duration = Duration(minutes: 104);

final _phare = testMovie(
  1,
  'Le Dernier Phare',
  year: 2024,
  duration: _duration,
);

/// Lecteur des films monté sur le lecteur scripté.
final class _Harness {
  final bed = ScreenTestBed();
  int closes = 0;

  /// Faux : l'écran est démonté (route fermée), l'app reste.
  final shown = ValueNotifier(true);

  ScriptedPlayerService get service => bed.service;

  Future<void> pump(
    WidgetTester tester, {
    FormFactor formFactor = FormFactor.desktop,
    double textScale = 1,
  }) async {
    bed.vod.movies = [_phare];
    setSurface(
      tester,
      formFactor == FormFactor.mobile
          ? const Size(844, 390)
          : const Size(1440, 900),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: bed.overrides,
        child: verreHarness(
          ValueListenableBuilder(
            valueListenable: shown,
            builder: (context, shown, _) => shown
                ? VodPlayerScreen(movieId: 1, onClose: () => closes++)
                : const SizedBox(),
          ),
          formFactor: formFactor,
          textScale: textScale,
          center: false,
        ),
      ),
    );
    for (var i = 0; i < 4; i++) {
      await tester.pump();
    }
  }

  /// Le film joue à [at], sur 1 h 44.
  Future<void> playAt(WidgetTester tester, Duration at) async {
    service.emitStatus(PlaybackStatus.playing);
    service.emitProgress(
      at,
      duration: _duration,
      buffered: at + const Duration(minutes: 5),
    );
    await tester.pump();
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(VodPlayerScreen)));
}

void main() {
  group('Lecteur des films (US06)', () {
    testWidgets('le film s\'ouvre en mode VOD', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      expect(h.service.opens, hasLength(1));
      expect(h.service.opens.single.isLive, isFalse);
      expect(
        h.service.opens.single.url,
        Uri.parse('http://vod.example.test/movie/1.mp4'),
      );
      expect(find.text('Le Dernier Phare'), findsOneWidget);
      expect(find.text('Film · 2024'), findsOneWidget);
      // Arrêt à la fermeture.
      h.shown.value = false;
      await tester.pump();
      await tester.pump();
      expect(h.service.stops, greaterThanOrEqualTo(1));
    });

    testWidgets('pause puis reprise', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await h.playAt(tester, const Duration(minutes: 10));
      await tester.tap(find.bySemanticsLabel('Pause'));
      await tester.pump();
      expect(h.service.pauses, 1);
      await tester.tap(find.bySemanticsLabel('Lecture'));
      await tester.pump();
      expect(h.service.plays, 1);
    });

    testWidgets('avance et retour de 10 s', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await h.playAt(tester, const Duration(minutes: 10));
      await tester.tap(find.bySemanticsLabel('Avancer de 10 secondes'));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Avancer de 10 secondes'));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Reculer de 10 secondes'));
      await tester.pump();
      expect(h.service.seeks, const [
        Duration(minutes: 10, seconds: 10),
        Duration(minutes: 10, seconds: 20),
        Duration(minutes: 10, seconds: 10),
      ]);
    });

    testWidgets('bornes : pas avant le début ni après la fin', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await h.playAt(tester, const Duration(seconds: 4));
      await tester.tap(find.bySemanticsLabel('Reculer de 10 secondes'));
      await tester.pump();
      await h.playAt(tester, _duration - const Duration(seconds: 3));
      await tester.tap(find.bySemanticsLabel('Avancer de 10 secondes'));
      await tester.pump();
      expect(h.service.seeks, [Duration.zero, _duration]);
    });

    testWidgets('clavier : Espace met en pause, ← et → reculent et avancent', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      await h.playAt(tester, const Duration(minutes: 10));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(h.service.seeks, const [
        Duration(minutes: 10, seconds: 10),
        Duration(minutes: 10),
      ]);
      expect(h.service.pauses, 1);
    });

    testWidgets('TV (TV-12) : ni fermeture ni boutons de transport, aide '
        'sous la barre ; OK met en pause, ↑ mène à « Audio et sous-titres »', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester, formFactor: FormFactor.tv);
      await h.playAt(tester, const Duration(minutes: 10));

      expect(find.bySemanticsLabel('Fermer le lecteur'), findsNothing);
      expect(find.bySemanticsLabel('Reculer de 10 secondes'), findsNothing);
      expect(find.bySemanticsLabel('Avancer de 10 secondes'), findsNothing);
      expect(
        find.text('← → : ±10 s · maintenir pour aller plus vite'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(VButton, 'Audio et sous-titres'),
        findsOneWidget,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(h.service.seeks, const [Duration(minutes: 10, seconds: 10)]);

      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pump();
      expect(h.service.pauses, 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus!.context!;
      expect(
        focused.findAncestorWidgetOfExactType<VButton>()?.label,
        'Audio et sous-titres',
      );
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('↓ cache les commandes, ↓ les remontre ; depuis un bouton '
        '(TV), ↓ les cache et rend la main à la vidéo', (tester) async {
      bool visible() =>
          tester.widget<VPlayerControls>(find.byType(VPlayerControls)).visible;
      for (final formFactor in [FormFactor.desktop, FormFactor.tv]) {
        final h = _Harness();
        await h.pump(tester, formFactor: formFactor);
        await h.playAt(tester, const Duration(minutes: 10));
        expect(visible(), isTrue);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        expect(visible(), isFalse, reason: formFactor.name);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        expect(visible(), isTrue, reason: formFactor.name);
        expect(h.service.seeks, isEmpty);
        await tester.pumpWidget(const SizedBox());
      }

      final h = _Harness();
      await h.pump(tester, formFactor: FormFactor.tv);
      await h.playAt(tester, const Duration(minutes: 10));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      await tester.pump();
      expect(
        FocusManager.instance.primaryFocus!.context!
            .findAncestorWidgetOfExactType<VButton>()
            ?.label,
        'Audio et sous-titres',
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(visible(), isFalse);
      expect(
        FocusManager.instance.primaryFocus!.context!
            .findAncestorWidgetOfExactType<VButton>(),
        isNull,
      );
      // Les touches de la vidéo marchent de nouveau.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(h.service.seeks, const [Duration(minutes: 10, seconds: 10)]);
    });

    testWidgets('télécommande : avance et retour rapides, lecture/pause '
        '(T09)', (tester) async {
      final h = _Harness();
      await h.pump(tester, formFactor: FormFactor.tv);
      await h.playAt(tester, const Duration(minutes: 10));
      await tester.sendKeyEvent(LogicalKeyboardKey.mediaFastForward);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.mediaRewind);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.mediaPlayPause);
      await tester.pump();
      expect(h.service.seeks, const [
        Duration(minutes: 10, seconds: 10),
        Duration(minutes: 10),
      ]);
      expect(h.service.pauses, 1);
    });

    testWidgets('barre de temps : toucher va à la position choisie', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      await h.playAt(tester, const Duration(minutes: 10));
      final bar = find.byType(VVodScrubber);
      expect(find.text('10:00'), findsOneWidget);
      expect(find.text('−1:34:00'), findsOneWidget);
      await tester.tapAt(tester.getCenter(bar));
      await tester.pump();
      expect(h.service.seeks, hasLength(1));
      final target = h.service.seeks.single;
      expect(target, greaterThan(const Duration(minutes: 35)));
      expect(target, lessThan(const Duration(minutes: 70)));
    });

    testWidgets('barre de temps : glisser jusqu\'au bout, un seul saut', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      await h.playAt(tester, const Duration(minutes: 10));
      final bar = find.byType(VVodScrubber);
      final start = tester.getCenter(bar);
      final end = tester.getTopRight(bar);
      await tester.dragFrom(start, Offset(end.dx - start.dx, 0));
      await tester.pump();
      expect(h.service.seeks, hasLength(1));
      expect(h.service.seeks.single, greaterThan(const Duration(minutes: 90)));
    });

    testWidgets('barre de temps annoncée comme un curseur', (tester) async {
      final h = _Harness();
      final semantics = tester.ensureSemantics();
      await h.pump(tester);
      await h.playAt(tester, const Duration(minutes: 10));
      expect(
        tester.getSemantics(find.byType(VVodScrubber)),
        isSemantics(
          label: 'Position de lecture',
          value: '10:00 sur 1:44:00',
          increasedValue: '10:10 sur 1:44:00',
          decreasedValue: '9:50 sur 1:44:00',
          isSlider: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('fin du film : retour à la fiche', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await h.playAt(tester, _duration);
      h.service.emitStatus(PlaybackStatus.ended);
      await tester.pump();
      expect(h.closes, 1);
    });

    testWidgets('le direct cède le lecteur', (tester) async {
      final h = _Harness();
      final container = ProviderContainer(overrides: h.bed.overrides);
      addTearDown(container.dispose);
      final channel = Channel(
        sourceId: 1,
        streamUrl: 'http://stream.example.test/live/1.ts',
        name: 'Canal Nord',
        position: 0,
      );
      await container
          .read(livePlayerProvider.notifier)
          .start([channel], 0, appLanguage: 'fr');
      await container
          .read(vodPlayerProvider.notifier)
          .start(_phare, appLanguage: 'fr');
      expect(container.read(livePlayerProvider).queue, isNull);
      expect(h.service.stops, 1);
      expect(h.service.opens.map((m) => m.isLive), [true, false]);
      expect(container.read(vodPlayerProvider).item?.id, 1);
    });

    testWidgets('mobile : −10 s, Pause et +10 s au centre', (tester) async {
      final h = _Harness();
      await h.pump(tester, formFactor: FormFactor.mobile);
      await h.playAt(tester, const Duration(minutes: 10));
      final controls = tester.widget<VPlayerControls>(
        find.byType(VPlayerControls),
      );
      expect(controls.centerControls, isNotNull);
      expect(controls.primaryAction, isNull);
      await tester.tap(find.bySemanticsLabel('Avancer de 10 secondes'));
      await tester.pump();
      expect(h.service.seeks, const [Duration(minutes: 10, seconds: 10)]);
    });

    for (final formFactor in [FormFactor.mobile, FormFactor.desktop]) {
      testWidgets('texte à 200 % sans débordement (${formFactor.name})', (
        tester,
      ) async {
        final h = _Harness();
        await h.pump(tester, formFactor: formFactor, textScale: 2);
        await h.playAt(tester, const Duration(minutes: 10));
        expect(tester.takeException(), isNull);
        expect(h.container(tester).read(vodPlayerProvider).item, isNotNull);
      });
    }
  });
}
