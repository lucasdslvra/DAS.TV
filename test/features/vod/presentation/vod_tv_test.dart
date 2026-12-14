import 'package:dastv/app/main_shell.dart';
import 'package:dastv/app/router.dart';
import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/widgets/v_button.dart';
import 'package:dastv/core/design/widgets/v_chips.dart';
import 'package:dastv/core/design/widgets/v_episode.dart';
import 'package:dastv/core/design/widgets/v_focusable.dart';
import 'package:dastv/core/design/widgets/v_media_card.dart';
import 'package:dastv/core/design/widgets/v_poster.dart';
import 'package:dastv/features/vod/domain/movie.dart';
import 'package:dastv/features/vod/domain/playback_progress.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/tv_app_harness.dart';
import '../../../core/design/verre_harness.dart';
import '../../epg/epg_fakes.dart' show testNow;
import '../vod_fakes.dart';

PlaybackPosition _at(int minutes, int duration) => PlaybackPosition(
  position: Duration(minutes: minutes),
  duration: Duration(minutes: duration),
  updatedAt: testNow,
);

/// Vingt films fictifs : trois lignes d'affiches sur TV.
final _movies = [
  for (var i = 1; i <= 20; i++)
    testMovie(
      i,
      'Film $i',
      category: i.isEven ? 'Drame' : 'Comédie',
      year: 2020,
      duration: const Duration(minutes: 100),
      addedAt: DateTime.utc(2026, 12, 1).subtract(Duration(days: i)),
    ),
];

final _phare = testMovie(
  1,
  'Le Dernier Phare',
  category: 'Drame',
  year: 2024,
  duration: const Duration(minutes: 104),
);

final _km = testSeries(
  1,
  'Kilomètre 0',
  year: 2025,
  seasonCount: 2,
  episodeCount: 3,
  synopsis: 'Une route, des vies.',
);

final _episodes = [
  testEpisode(11, seriesId: 1, number: 1, title: 'Le départ'),
  testEpisode(12, seriesId: 1, number: 2, title: 'Le col'),
  testEpisode(21, seriesId: 1, season: 2, number: 1, title: 'Le retour'),
];

void main() {
  setUpAll(loadInter);

  late TvAppHarness app;

  setUp(() => app = TvAppHarness());

  group('Films (TV-07)', () {
    setUp(() {
      app.bed.vod.movies = _movies;
      app.bed.progress.resume = [ResumeMovie(_movies[2], _at(42, 100))];
    });

    testWidgets('chips, rangée Reprendre en cartes 420, affiches 220 par 7', (
      tester,
    ) async {
      await app.pump(tester, location: AppRoutes.movies);

      expect(find.byType(VChips), findsWidgets);
      expect(find.byType(MainTopBar), findsOneWidget);

      // Tailles lues dans la surface 1920 × 1080 de VTvViewport.
      final card = tester.getSize(find.byType(VMediaCard).first);
      expect(card.width, 420);

      final posters = find.byType(VPoster);
      expect(tester.getSize(posters.first).width, 220);
      final top = tester.getTopLeft(posters.first).dy;
      final firstLine = [
        for (final element in posters.evaluate())
          if (tester.getTopLeft(find.byWidget(element.widget)).dy == top)
            element,
      ];
      expect(firstLine, hasLength(7));
    });

    testWidgets('les chips défilent sans passer sous Genre et Année', (
      tester,
    ) async {
      await app.pump(tester, location: AppRoutes.movies);
      final clip = find.ancestor(
        of: find.byType(VChips).first,
        matching: find.byWidgetPredicate(
          (w) => w is ClipRect && w.clipper != null,
        ),
      );
      expect(clip, findsOneWidget);
      final genre = find
          .ancestor(
            of: find.textContaining('Genre'),
            matching: find.byType(VFocusable),
          )
          .first;
      // Le chip focalisé peut déborder de 16 px (surface ÷ 2 à l'écran),
      // jamais jusqu'au filtre.
      expect(
        tester.getRect(clip).right + VerreMetrics.tvChipsClipOutset / 2,
        lessThan(tester.getRect(genre).left),
      );
    });

    testWidgets(
      'le focus descend ligne par ligne et la ligne se cale en haut',
      (tester) async {
        await app.pump(tester, location: AppRoutes.movies);

        Finder focusedPoster() {
          final focused = focusedLeaf()!.context!;
          return find.ancestor(
            of: find.byElementPredicate((e) => e == focused),
            matching: find.byType(VPoster),
          );
        }

        // Chips, filtres, Reprendre, puis la première ligne d'affiches.
        var presses = 0;
        while (focusedPoster().evaluate().isEmpty && presses++ < 6) {
          await press(tester, LogicalKeyboardKey.arrowDown);
        }
        final viewportTop = tester.getTopLeft(find.byType(CustomScrollView)).dy;
        final first = tester.getTopLeft(focusedPoster()).dy;
        // Calée sous la marge sûre (54 px de la surface, 27 dp à l'écran).
        expect(first - viewportTop, closeTo(54 / 2, 1));

        await press(tester, LogicalKeyboardKey.arrowDown);
        expect(focusedPoster(), findsOneWidget);
        expect(
          tester.getTopLeft(focusedPoster()).dy - viewportTop,
          closeTo(54 / 2, 1),
        );
      },
    );

    testWidgets('Retour de la fiche rend le focus à l\'affiche quittée', (
      tester,
    ) async {
      await app.pump(tester, location: AppRoutes.movies);
      String? focusedPoster() => focusedLeaf()?.context
          ?.findAncestorWidgetOfExactType<VPoster>()
          ?.title;
      while (focusedPoster() == null) {
        await press(tester, LogicalKeyboardKey.arrowDown);
      }
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.arrowRight);
      final left = focusedPoster();
      expect(left, isNotNull);

      await press(tester, LogicalKeyboardKey.select);
      expect(app.location, startsWith('/movies/'));
      await pressBack(tester);
      expect(app.location, AppRoutes.movies);
      expect(focusedPoster(), left);
    });
  });

  testWidgets('Séries (TV-08) : chips et affiches 220', (tester) async {
    app.bed.series.series = [_km];
    await app.pump(tester, location: AppRoutes.series);

    expect(find.byType(VChips), findsWidgets);
    expect(tester.getSize(find.byType(VPoster).first).width, 220);
  });

  testWidgets('fiche film (TV-09) : Reprendre, Depuis le début, crédits', (
    tester,
  ) async {
    app.bed.vod.movies = [_phare];
    app.bed.progress.positions[_phare.key] = _at(42, 104);
    app.bed.vodDetails.byId[1] = MovieDetails(
      synopsis: 'Le dernier gardien de phare.',
      cast: 'Paul Rivière, Inès Morvan',
      director: 'Maëlle Kerjean',
      updatedAt: testNow,
    );
    await app.pump(tester, location: AppRoutes.movie(1));

    expect(find.byType(MainTopBar), findsNothing);
    expect(find.textContaining('Reprendre à'), findsOneWidget);
    expect(find.text('Depuis le début'), findsOneWidget);
    expect(find.textContaining('Maëlle Kerjean'), findsOneWidget);
    expect(find.textContaining('Paul Rivière'), findsOneWidget);
    expect(
      focusedLeaf()!.context!.findAncestorWidgetOfExactType<VButton>()?.label,
      startsWith('Reprendre à'),
    );
  });

  testWidgets('fiche série (TV-10) : saisons en chips, épisodes en dessous', (
    tester,
  ) async {
    app.bed.series.series = [_km];
    app.bed.series.episodes = {1: _episodes};
    await app.pump(tester, location: AppRoutes.seriesDetail(1));

    expect(find.byType(MainTopBar), findsNothing);
    expect(find.byType(VChips), findsOneWidget);
    expect(find.byType(VEpisode), findsNWidgets(2));

    // Sous Reprendre, à la marge de gauche (96 px, surface ÷ 2 à l'écran),
    // les saisons dans le bas de l'écran.
    final play = tester.getRect(find.byType(VButton).first);
    final chips = tester.getRect(find.byType(VChips));
    final episode = tester.getRect(find.byType(VEpisode).first);
    expect(chips.top, greaterThan(play.bottom));
    expect(chips.top, lessThan(540));
    expect(episode.top, greaterThan(chips.bottom));
    expect(episode.left, moreOrLessEquals(96 / 2, epsilon: 1));

    // Focus sur Reprendre ; ↓ : les saisons, calées en haut, puis le
    // premier épisode.
    T? focusedIn<T extends Widget>() =>
        focusedLeaf()?.context?.findAncestorWidgetOfExactType<T>();
    expect(focusedIn<VButton>(), isNotNull);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(focusedIn<VChips>(), isNotNull);
    expect(
      tester.getTopLeft(find.byType(VChips)).dy,
      moreOrLessEquals(VerreMetrics.tvSafeVertical / 2, epsilon: 1),
    );
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(focusedIn<VEpisode>()?.title, '1. Le départ');

    await tester.tap(find.text('Saison 2'));
    await tester.pumpAndSettle();
    expect(find.byType(VEpisode), findsOneWidget);
  });
}
