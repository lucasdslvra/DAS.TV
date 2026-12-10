import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_dialog.dart';
import 'package:dastv/core/design/widgets/v_episode.dart';
import 'package:dastv/features/player/presentation/vod_player_screen.dart';
import 'package:dastv/features/vod/domain/playback_progress.dart';
import 'package:dastv/features/vod/domain/series.dart';
import 'package:dastv/features/vod/presentation/movie_detail_screen.dart';
import 'package:dastv/features/vod/presentation/series_detail_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../core/design/verre_harness.dart';
import '../../epg/epg_fakes.dart' show testNow;
import '../../player/presentation/live_player_fakes.dart';
import '../vod_fakes.dart';

/// US08, critère 1 : rouvrir un contenu entamé propose « Reprendre à
/// 42:10 » ou « Depuis le début ».

const _stopped = Duration(minutes: 42, seconds: 10);
const _length = Duration(minutes: 104);

final _phare = testMovie(1, 'Le Dernier Phare', year: 2024, duration: _length);

PlaybackPosition _at(
  Duration position, {
  Duration? duration = _length,
  DateTime? updatedAt,
}) => PlaybackPosition(
  position: position,
  duration: duration,
  updatedAt: updatedAt ?? testNow,
);

final class _MovieHarness {
  final bed = ScreenTestBed();
  final List<(int, Duration?)> played = [];

  Future<void> pump(
    WidgetTester tester, {
    PlaybackPosition? progress,
    FormFactor formFactor = FormFactor.desktop,
    double textScale = 1,
  }) async {
    bed.vod.movies = [_phare];
    if (progress != null) bed.progress.positions[_phare.key] = progress;
    setSurface(
      tester,
      formFactor == FormFactor.mobile
          ? const Size(390, 844)
          : const Size(1440, 900),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: bed.overrides,
        child: verreHarness(
          MovieDetailScreen(
            movieId: 1,
            onPlay: (id, {start}) => played.add((id, start)),
            onOpenMovie: (_) {},
            onClose: () {},
          ),
          formFactor: formFactor,
          textScale: textScale,
          center: false,
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }
  }
}

final _km = testSeries(1, 'Kilomètre 0', seasonCount: 1, episodeCount: 4);

/// Épisodes 1 à 4 ; [progress] : positions enregistrées par numéro.
List<Episode> _episodes(Map<int, PlaybackPosition> progress) => [
  for (var number = 1; number <= 4; number++)
    testEpisode(
      10 + number,
      seriesId: 1,
      number: number,
      title: const [
        'Le départ',
        'Le col',
        'La piste',
        'La frontière',
      ][number - 1],
      duration: const Duration(minutes: 51),
      seen:
          progress[number] != null &&
          isSeen(progress[number]!.position, progress[number]!.duration),
      progress: progress[number],
    ),
];

final class _SeriesHarness {
  final bed = ScreenTestBed();
  final List<(int, Duration?)> played = [];

  Future<void> pump(
    WidgetTester tester, {
    Map<int, PlaybackPosition> progress = const {},
    FormFactor formFactor = FormFactor.desktop,
  }) async {
    bed.series.series = [_km];
    bed.series.episodes = {1: _episodes(progress)};
    // PC : assez haut pour voir toute la liste sous le hero.
    setSurface(
      tester,
      formFactor == FormFactor.mobile
          ? const Size(390, 844)
          : const Size(1440, 1400),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: bed.overrides,
        child: verreHarness(
          SeriesDetailScreen(
            seriesId: 1,
            onPlayEpisode: (id, {start}) => played.add((id, start)),
            onClose: () {},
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
}

void main() {
  group('Fiche film entamé (US08)', () {
    testWidgets('PC : avancement, « Reprendre à 42:10 » et « Depuis le '
        'début »', (tester) async {
      final h = _MovieHarness();
      await h.pump(tester, progress: _at(_stopped));
      expect(find.text('42:10 sur 1 h 44'), findsOneWidget);
      expect(find.text('Lecture'), findsNothing);

      await tester.tap(find.text('Reprendre à 42:10'));
      await tester.pump();
      expect(h.played, [(1, _stopped)]);

      await tester.tap(find.text('Depuis le début'));
      await tester.pump();
      expect(h.played.last, (1, null));
    });

    testWidgets('PC : « Reprendre à » a le focus au départ', (tester) async {
      final h = _MovieHarness();
      await h.pump(tester, progress: _at(_stopped));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(h.played, [(1, _stopped)]);
    });

    testWidgets(
      'mobile : Lecture ouvre la feuille « Reprendre la lecture ? »',
      (tester) async {
        final h = _MovieHarness();
        await h.pump(
          tester,
          progress: _at(_stopped),
          formFactor: FormFactor.mobile,
        );
        await tester.tap(find.text('Lecture'));
        await tester.pumpAndSettle();
        expect(find.byType(VDialog), findsOneWidget);
        expect(find.text('Reprendre la lecture ?'), findsOneWidget);
        expect(
          find.text('Vous vous êtes arrêté à 42:10 sur 1 h 44.'),
          findsOneWidget,
        );
        await tester.tap(find.text('Reprendre à 42:10'));
        await tester.pumpAndSettle();
        expect(h.played, [(1, _stopped)]);

        await tester.tap(find.text('Lecture'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Depuis le début'));
        await tester.pumpAndSettle();
        expect(h.played.last, (1, null));

        // Fermée sans choix : rien ne se lance.
        await tester.tap(find.text('Lecture'));
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byType(VDialog), findsNothing);
        expect(h.played, hasLength(2));
      },
    );

    testWidgets('durée inconnue : « Vous vous êtes arrêté à 42:10. »', (
      tester,
    ) async {
      final h = _MovieHarness();
      await h.pump(
        tester,
        progress: _at(_stopped, duration: null),
        formFactor: FormFactor.mobile,
      );
      await tester.tap(find.text('Lecture'));
      await tester.pumpAndSettle();
      expect(find.text('Vous vous êtes arrêté à 42:10.'), findsOneWidget);
    });

    for (final (label, position) in [
      ('moins de 30 s', const Duration(seconds: 20)),
      ('vu à plus de 90 %', const Duration(minutes: 100)),
    ]) {
      for (final formFactor in [FormFactor.desktop, FormFactor.mobile]) {
        testWidgets('$label : Lecture depuis le début, sans choix '
            '(${formFactor.name})', (tester) async {
          final h = _MovieHarness();
          await h.pump(tester, progress: _at(position), formFactor: formFactor);
          expect(find.text('Depuis le début'), findsNothing);
          await tester.tap(find.text('Lecture'));
          await tester.pumpAndSettle();
          expect(find.byType(VDialog), findsNothing);
          expect(h.played, [(1, null)]);
        });
      }
    }

    testWidgets('texte à 200 % sans débordement (PC et mobile)', (
      tester,
    ) async {
      for (final formFactor in [FormFactor.desktop, FormFactor.mobile]) {
        final h = _MovieHarness();
        await h.pump(
          tester,
          progress: _at(_stopped),
          formFactor: formFactor,
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('Fiche série entamée (US08)', () {
    testWidgets('« Reprendre S1 · É4 » reprend le dernier épisode regardé', (
      tester,
    ) async {
      final h = _SeriesHarness();
      await h.pump(
        tester,
        progress: {
          // Épisode 1 entamé plus tôt, épisode 4 regardé en dernier.
          1: _at(
            const Duration(minutes: 20),
            updatedAt: testNow.subtract(const Duration(days: 1)),
          ),
          4: _at(const Duration(minutes: 18)),
        },
      );
      expect(find.text('Reprendre S1 · É4'), findsOneWidget);
      await tester.tap(find.text('Reprendre S1 · É4'));
      await tester.pump();
      expect(h.played, [(14, const Duration(minutes: 18))]);
    });

    testWidgets('dernier épisode fini : « Lecture » du premier pas vu', (
      tester,
    ) async {
      final h = _SeriesHarness();
      await h.pump(
        tester,
        progress: {
          1: PlaybackPosition(
            position: const Duration(minutes: 51),
            duration: const Duration(minutes: 51),
            updatedAt: testNow,
          ),
        },
      );
      expect(find.text('Lecture S1 · É2'), findsOneWidget);
      await tester.tap(find.text('Lecture S1 · É2'));
      await tester.pump();
      expect(h.played, [(12, null)]);
    });

    for (final formFactor in [FormFactor.desktop, FormFactor.mobile]) {
      testWidgets('épisode entamé de la liste : choix de reprise, barre de '
          'progression (${formFactor.name})', (tester) async {
        final h = _SeriesHarness();
        await h.pump(
          tester,
          formFactor: formFactor,
          progress: {3: _at(const Duration(minutes: 25, seconds: 30))},
        );
        final piste = tester.widget<VEpisode>(
          find.ancestor(
            of: find.text('3. La piste'),
            matching: find.byType(VEpisode),
          ),
        );
        expect(piste.progress, closeTo(25.5 / 104, 0.001));

        await tester.ensureVisible(find.text('3. La piste'));
        await tester.tap(find.text('3. La piste'));
        await tester.pumpAndSettle();
        expect(find.text('Reprendre la lecture ?'), findsOneWidget);
        await tester.tap(find.text('Reprendre à 25:30'));
        await tester.pumpAndSettle();
        expect(h.played, [(13, const Duration(minutes: 25, seconds: 30))]);

        // Épisode jamais lancé : lancé aussitôt, depuis le début.
        await tester.ensureVisible(find.text('2. Le col'));
        await tester.tap(find.text('2. Le col'));
        await tester.pumpAndSettle();
        expect(find.byType(VDialog), findsNothing);
        expect(h.played.last, (12, null));
      });
    }
  });

  group('Lecteur (US08)', () {
    testWidgets('reprend à la position demandée', (tester) async {
      final bed = ScreenTestBed();
      bed.vod.movies = [_phare];
      setSurface(tester, const Size(1440, 900));
      await tester.pumpWidget(
        ProviderScope(
          overrides: bed.overrides,
          child: verreHarness(
            VodPlayerScreen(movieId: 1, start: _stopped, onClose: () {}),
            center: false,
          ),
        ),
      );
      for (var i = 0; i < 4; i++) {
        await tester.pump();
      }
      expect(bed.service.openStarts, [_stopped]);
    });

    testWidgets('sans position : depuis le début', (tester) async {
      final bed = ScreenTestBed();
      bed.vod.movies = [_phare];
      setSurface(tester, const Size(1440, 900));
      await tester.pumpWidget(
        ProviderScope(
          overrides: bed.overrides,
          child: verreHarness(
            VodPlayerScreen(movieId: 1, onClose: () {}),
            center: false,
          ),
        ),
      );
      for (var i = 0; i < 4; i++) {
        await tester.pump();
      }
      expect(bed.service.openStarts, [null]);
    });
  });
}
