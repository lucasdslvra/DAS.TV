import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_chips.dart';
import 'package:dastv/core/design/widgets/v_empty_state.dart';
import 'package:dastv/core/design/widgets/v_media_card.dart';
import 'package:dastv/core/design/widgets/v_poster.dart';
import 'package:dastv/core/design/widgets/v_rail.dart';
import 'package:dastv/core/design/widgets/v_search_field.dart';
import 'package:dastv/features/vod/domain/playback_progress.dart';
import 'package:dastv/features/vod/presentation/movies_screen.dart';
import 'package:dastv/features/vod/presentation/series_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import '../../epg/epg_fakes.dart' show testNow;
import '../../home/presentation/home_harness.dart';
import '../../player/presentation/live_player_fakes.dart';
import '../vod_fakes.dart';

/// Rangée « Reprendre » (US08) sur l'Accueil, l'écran Films et l'écran
/// Séries : cartes, méta, ordre et reprise.

PlaybackPosition _at(Duration position, Duration duration) => PlaybackPosition(
  position: position,
  duration: duration,
  updatedAt: testNow,
);

final _episode = ResumeEpisode(
  testEpisode(
    14,
    seriesId: 1,
    number: 4,
    title: 'La frontière',
    duration: const Duration(minutes: 51),
  ),
  _at(const Duration(minutes: 33), const Duration(minutes: 51)),
);

final _phare = testMovie(
  1,
  'Le Dernier Phare',
  duration: const Duration(minutes: 104),
);

final _movie = ResumeMovie(
  _phare,
  _at(const Duration(minutes: 42, seconds: 10), const Duration(minutes: 104)),
);

/// Cartes de la rangée, dans l'ordre.
List<VMediaCard> _cards(WidgetTester tester) => tester
    .widgetList<VMediaCard>(find.byType(VMediaCard))
    .where((card) => card.onPressed != null)
    .toList();

Finder _rail(String title) =>
    find.byWidgetPredicate((w) => w is VRail && w.title == title);

void main() {
  group('Accueil (US08)', () {
    testWidgets('PC : rangée en tête, la plus récente d\'abord, méta et '
        'temps restant', (tester) async {
      final h = HomeScreenHarness();
      h.bed.progress.resume = [_episode, _movie];
      final channels = testPlaylist;
      h.favorites.keys.add(channels.first.key);
      await h.pump(tester, channels);

      expect(_rail('Reprendre'), findsOneWidget);
      final rails = tester.widgetList<VRail>(find.byType(VRail)).toList();
      expect(rails.first.title, 'Reprendre');
      expect(h.bed.progress.resumeRequests, contains(ResumeKind.all));

      final cards = _cards(tester);
      expect(cards.map((c) => (c.title, c.meta, c.trailing)), [
        ('Kilomètre 0', 'S1 · É4 — La frontière', '18 min restantes'),
        ('Le Dernier Phare', 'Film', '1 h 02 restantes'),
      ]);
      expect(cards.first.progress, closeTo(33 / 51, 1e-9));

      await tester.tap(find.text('Le Dernier Phare'));
      await tester.pump();
      expect(h.resumed, [_movie]);
    });

    testWidgets('épisode suivant pas entamé : durée entière, sans barre ni '
        '« Reprendre à »', (tester) async {
      final h = HomeScreenHarness();
      final next = ResumeEpisode(
        _episode.episode,
        _at(Duration.zero, const Duration(minutes: 51)),
      );
      h.bed.progress.resume = [next];
      await h.pump(tester, testPlaylist);
      final card = _cards(tester).single;
      expect(card.meta, 'S1 · É4 — La frontière');
      expect(card.trailing, '51 min restantes');
      expect(card.progress, isNull);
      expect(card.semanticLabel, isNot(contains('Reprendre à')));

      await tester.tap(find.text('Kilomètre 0'));
      await tester.pump();
      expect(h.resumed, [next]);
    });

    testWidgets('mobile : « S1 · É4 » seul', (tester) async {
      final h = HomeScreenHarness();
      h.bed.progress.resume = [_episode];
      await h.pump(tester, testPlaylist, formFactor: FormFactor.mobile);
      expect(_cards(tester).single.meta, 'S1 · É4');
      expect(_cards(tester).single.trailing, '18 min restantes');
    });

    testWidgets('seulement des contenus entamés : pas d\'état vide', (
      tester,
    ) async {
      final h = HomeScreenHarness();
      h.bed.progress.resume = [_movie];
      await h.pump(tester, testPlaylist);
      expect(find.byType(VEmptyState), findsNothing);
      expect(_rail('Reprendre'), findsOneWidget);
    });

    testWidgets('rien d\'entamé : pas de rangée', (tester) async {
      final h = HomeScreenHarness();
      final channels = testPlaylist;
      h.favorites.keys.add(channels.first.key);
      await h.pump(tester, channels);
      expect(_rail('Reprendre'), findsNothing);
    });

    testWidgets('texte à 200 % sans débordement', (tester) async {
      for (final formFactor in [FormFactor.desktop, FormFactor.mobile]) {
        final h = HomeScreenHarness();
        h.bed.progress.resume = [_episode, _movie];
        await h.pump(
          tester,
          testPlaylist,
          formFactor: formFactor,
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('Écrans Films et Séries (US08)', () {
    Future<(ScreenTestBed, List<ResumeEntry>)> pumpMovies(
      WidgetTester tester, {
      FormFactor formFactor = FormFactor.desktop,
    }) async {
      final bed = ScreenTestBed();
      final resumed = <ResumeEntry>[];
      bed.vod.movies = [
        testMovie(
          1,
          'Le Dernier Phare',
          duration: const Duration(minutes: 104),
          progress: _movie.progress,
        ),
        testMovie(2, 'Nuit blanche'),
      ];
      bed.progress.resume = [_episode, _movie];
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
            MoviesScreen(onOpenMovie: (_) {}, onResume: resumed.add),
            formFactor: formFactor,
            center: false,
          ),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump();
      }
      return (bed, resumed);
    }

    testWidgets('Films (PC) : films seuls, au-dessus des chips ; « Reprendre '
        'à 42:10 »', (tester) async {
      final (bed, resumed) = await pumpMovies(tester);
      expect(bed.progress.resumeRequests, [ResumeKind.movies]);
      final card = _cards(tester).single;
      expect(card.title, 'Le Dernier Phare');
      expect(card.meta, 'Reprendre à 42:10');
      expect(card.trailing, '1 h 02 restantes');
      expect(
        tester.getTopLeft(_rail('Reprendre')).dy,
        lessThan(tester.getTopLeft(find.byType(VChips)).dy),
      );

      await tester.tap(find.byType(VMediaCard).last);
      await tester.pump();
      expect(resumed, [_movie]);
    });

    testWidgets('Films : barre de reprise sur l\'affiche d\'un film entamé', (
      tester,
    ) async {
      await pumpMovies(tester);
      final posters = {
        for (final poster in tester.widgetList<VPoster>(find.byType(VPoster)))
          poster.title: poster.progress,
      };
      expect(posters['Le Dernier Phare'], closeTo(2530 / 6240, 1e-9));
      expect(posters['Nuit blanche'], isNull);
    });

    testWidgets('Films (mobile) : cartes sans méta (MO-07)', (tester) async {
      await pumpMovies(tester, formFactor: FormFactor.mobile);
      final card = _cards(tester).single;
      expect(card.meta, isNull);
      expect(card.trailing, isNull);
    });

    testWidgets('Films : masquée pendant une recherche', (tester) async {
      await pumpMovies(tester);
      await tester.enterText(find.byType(VSearchField), 'phare');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump();
      expect(_rail('Reprendre'), findsNothing);
    });

    testWidgets('Séries : épisodes seuls', (tester) async {
      final bed = ScreenTestBed();
      final resumed = <ResumeEntry>[];
      bed.series.series = [testSeries(1, 'Kilomètre 0')];
      bed.progress.resume = [_episode, _movie];
      setSurface(tester, const Size(1440, 900));
      await tester.pumpWidget(
        ProviderScope(
          overrides: bed.overrides,
          child: verreHarness(
            SeriesScreen(onOpenSeries: (_) {}, onResume: resumed.add),
            center: false,
          ),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump();
      }
      expect(bed.progress.resumeRequests, [ResumeKind.series]);
      final card = _cards(tester).single;
      expect(card.title, 'Kilomètre 0');
      expect(card.meta, 'S1 · É4 — La frontière');
      await tester.tap(find.byType(VMediaCard).last);
      await tester.pump();
      expect(resumed, [_episode]);
    });
  });
}
