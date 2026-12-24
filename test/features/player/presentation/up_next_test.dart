import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/widgets/v_button.dart';
import 'package:dastv/core/design/widgets/v_up_next.dart';
import 'package:dastv/features/player/domain/player_service.dart';
import 'package:dastv/features/player/presentation/vod_player_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/tv_app_harness.dart' show focusedLeaf;
import '../../../core/design/verre_harness.dart';
import '../../vod/vod_fakes.dart';
import 'live_player_fakes.dart';

const _duration = Duration(minutes: 45);

final _episodes = [
  testEpisode(11, seriesId: 1, number: 1, title: 'Le départ'),
  testEpisode(12, seriesId: 1, number: 2, title: 'Le col'),
];

/// Lecteur d'un épisode de Kilomètre 0, monté sur le lecteur scripté.
final class _Harness {
  final bed = ScreenTestBed();
  int closes = 0;

  /// Faux : l'écran est démonté (route fermée), l'app reste.
  final shown = ValueNotifier(true);

  ScriptedPlayerService get service => bed.service;

  Future<void> pump(
    WidgetTester tester, {
    int episodeId = 11,
    bool autoNext = true,
    FormFactor formFactor = FormFactor.desktop,
  }) async {
    bed.series.series = [testSeries(1, 'Kilomètre 0')];
    bed.series.episodes = {1: _episodes};
    bed.settings.value = bed.settings.value.copyWith(autoNextEpisode: autoNext);
    setSurface(
      tester,
      formFactor == FormFactor.mobile
          ? const Size(844, 390)
          : formFactor == FormFactor.tv
          ? const Size(1920, 1080)
          : const Size(1440, 900),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: bed.overrides,
        child: verreHarness(
          ValueListenableBuilder(
            valueListenable: shown,
            builder: (context, shown, _) => shown
                ? VodPlayerScreen.episode(
                    seriesId: 1,
                    episodeId: episodeId,
                    onClose: () => closes++,
                  )
                : const SizedBox(),
          ),
          formFactor: formFactor,
          center: false,
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }
  }

  Future<void> playAt(WidgetTester tester, Duration at) async {
    service.emitStatus(PlaybackStatus.playing);
    service.emitProgress(at, duration: _duration);
    await tester.pump();
  }

  /// [left] avant la fin de l'épisode.
  Future<void> before(WidgetTester tester, Duration left) =>
      playAt(tester, _duration - left);

  /// L'épisode se termine.
  Future<void> end(WidgetTester tester) async {
    service.emitStatus(PlaybackStatus.ended);
    await tester.pump();
    await tester.pump();
  }

  /// Ferme le lecteur, puis laisse les minuteries s'éteindre.
  Future<void> dispose(WidgetTester tester) async {
    shown.value = false;
    await tester.pump();
    await tester.pump(const Duration(seconds: 30));
  }
}

void main() {
  group('Épisode suivant (US07)', () {
    testWidgets('l\'épisode s\'ouvre, titre et rappel de la série', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      expect(h.service.opens, hasLength(1));
      expect(h.service.opens.single.isLive, isFalse);
      expect(
        h.service.opens.single.url,
        Uri.parse('http://vod.example.test/series/11.mkv'),
      );
      expect(find.text('Le départ'), findsOneWidget);
      expect(find.textContaining('Kilomètre 0'), findsWidgets);
      await h.dispose(tester);
    });

    testWidgets('carte 10 s avant la fin, compte à rebours sur le temps '
        'qui reste, le suivant démarre dès la fin', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await h.before(tester, const Duration(seconds: 30));
      expect(find.byType(VUpNext), findsNothing);

      await h.before(tester, const Duration(seconds: 10));
      expect(find.byType(VUpNext), findsOneWidget);
      expect(find.text('Épisode suivant dans 10 s'), findsOneWidget);
      expect(find.text('S1 · É2 — Le col'), findsOneWidget);
      expect(find.text('Lire maintenant'), findsOneWidget);
      expect(find.text('Annuler'), findsOneWidget);

      await h.before(tester, const Duration(milliseconds: 4200));
      expect(find.text('Épisode suivant dans 5 s'), findsOneWidget);
      expect(h.service.opens, hasLength(1));

      await h.end(tester);
      expect(h.service.opens, hasLength(2));
      expect(h.service.opens.last.url.path, '/series/12.mkv');
      expect(find.byType(VUpNext), findsNothing);
      expect(h.closes, 0);
      // L'épisode terminé est enregistré entier : il compte comme vu.
      expect(
        h.bed.progress.saves.where((s) => s.$1 == _episodes.first.key).last,
        (_episodes.first.key, _duration, _duration),
      );
      await h.dispose(tester);
    });

    testWidgets('retour en arrière : la carte part', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await h.before(tester, const Duration(seconds: 8));
      expect(find.byType(VUpNext), findsOneWidget);
      await h.before(tester, const Duration(minutes: 2));
      expect(find.byType(VUpNext), findsNothing);
      await h.dispose(tester);
    });

    testWidgets('Lire maintenant : le suivant démarre aussitôt', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      await h.before(tester, const Duration(seconds: 8));
      await tester.tap(find.text('Lire maintenant'));
      await tester.pump();
      await tester.pump();
      expect(h.service.opens, hasLength(2));
      expect(h.service.opens.last.url.path, '/series/12.mkv');
      expect(find.byType(VUpNext), findsNothing);
      await h.dispose(tester);
    });

    testWidgets('Annuler : la carte part ; à la fin, retour à la fiche', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      await h.before(tester, const Duration(seconds: 8));
      await tester.tap(find.text('Annuler'));
      await tester.pump();
      expect(find.byType(VUpNext), findsNothing);
      await h.before(tester, const Duration(seconds: 3));
      expect(find.byType(VUpNext), findsNothing);
      await h.end(tester);
      expect(h.service.opens, hasLength(1));
      expect(h.closes, 1);
      await h.dispose(tester);
    });

    testWidgets('Échap annule aussi', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await h.before(tester, const Duration(seconds: 8));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(find.byType(VUpNext), findsNothing);
      expect(h.closes, 0);
      await h.dispose(tester);
    });

    testWidgets('durée inconnue : carte à la fin, suivant après 10 s', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      h.service.emitStatus(PlaybackStatus.playing);
      await tester.pump();
      await h.end(tester);
      expect(find.text('Épisode suivant dans 10 s'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Épisode suivant dans 9 s'), findsOneWidget);
      await tester.pump(const Duration(seconds: 9));
      await tester.pump();
      expect(h.service.opens, hasLength(2));
      expect(h.closes, 0);
      await h.dispose(tester);
    });

    testWidgets('dernier épisode : retour à la fiche', (tester) async {
      final h = _Harness();
      await h.pump(tester, episodeId: 12);
      await h.before(tester, const Duration(seconds: 5));
      expect(find.byType(VUpNext), findsNothing);
      await h.end(tester);
      expect(find.byType(VUpNext), findsNothing);
      expect(h.closes, 1);
      await h.dispose(tester);
    });

    testWidgets('réglage désactivé : pas de carte, retour à la fiche', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester, autoNext: false);
      await h.before(tester, const Duration(seconds: 5));
      expect(find.byType(VUpNext), findsNothing);
      await h.end(tester);
      expect(find.byType(VUpNext), findsNothing);
      expect(h.closes, 1);
      await h.dispose(tester);
    });

    testWidgets('liste des épisodes dans le lecteur', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await h.playAt(tester, const Duration(minutes: 5));
      await tester.tap(find.text('Épisodes'));
      await tester.pump();
      await tester.tap(find.text('2. Le col'));
      await tester.pump();
      await tester.pump();
      expect(h.service.opens, hasLength(2));
      expect(h.service.opens.last.url.path, '/series/12.mkv');
      // La position de l'épisode quitté est gardée.
      expect(h.bed.progress.saves.first, (
        _episodes.first.key,
        const Duration(minutes: 5),
        _duration,
      ));
      await h.dispose(tester);
    });
  });

  group('Progression (RG9)', () {
    testWidgets('toutes les 10 s pendant la lecture, et à la fermeture', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      await h.playAt(tester, const Duration(minutes: 5));
      await tester.pump(const Duration(seconds: 10));
      expect(h.bed.progress.saves, [
        (_episodes.first.key, const Duration(minutes: 5), _duration),
      ]);
      // Position inchangée : pas de nouvel enregistrement.
      await tester.pump(const Duration(seconds: 10));
      expect(h.bed.progress.saves, hasLength(1));

      await h.playAt(tester, const Duration(minutes: 6));
      h.shown.value = false;
      await tester.pump();
      await tester.pump();
      expect(h.bed.progress.saves.last, (
        _episodes.first.key,
        const Duration(minutes: 6),
        _duration,
      ));
      await tester.pump(const Duration(seconds: 30));
    });
  });

  group('Épisode suivant sur TV', () {
    setUpAll(loadInter);

    Future<_Harness> card(WidgetTester tester) async {
      final h = _Harness();
      await h.pump(tester, formFactor: FormFactor.tv);
      await h.before(tester, const Duration(seconds: 8));
      await tester.pump();
      return h;
    }

    String? focusedButton() =>
        focusedLeaf()?.context?.findAncestorWidgetOfExactType<VButton>()?.label;

    testWidgets('dans la zone de sécurité, au-dessus de la barre de temps', (
      tester,
    ) async {
      final h = await card(tester);
      final rect = tester.getRect(find.byType(VUpNext));
      expect(rect.width, VerreMetrics.upNextWidthTv);
      expect(rect.right, 1920 - 96);
      expect(rect.bottom, lessThan(tester.getRect(find.text('Le départ')).top));
      await h.dispose(tester);
    });

    testWidgets('la carte prend le focus : → va sur Annuler sans avancer, '
        'OK annule et rend la main à la vidéo', (tester) async {
      final h = await card(tester);
      expect(focusedButton(), 'Lire maintenant');
      final seeks = h.service.seeks.length;

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(focusedButton(), 'Annuler');
      expect(h.service.seeks, hasLength(seeks));

      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pump();
      await tester.pump();
      expect(find.byType(VUpNext), findsNothing);
      expect(h.service.opens, hasLength(1));

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(h.service.seeks, hasLength(seeks + 1));
      await h.dispose(tester);
    });

    testWidgets('OK lance l\'épisode suivant', (tester) async {
      final h = await card(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pump();
      await tester.pump();
      expect(h.service.opens, hasLength(2));
      expect(h.service.opens.last.url.path, '/series/12.mkv');
      expect(find.byType(VUpNext), findsNothing);
      await h.dispose(tester);
    });
  });
}
