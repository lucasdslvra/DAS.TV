import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_poster.dart';
import 'package:dastv/features/settings/presentation/settings_providers.dart';
import 'package:dastv/features/vod/domain/vod_repository.dart';
import 'package:dastv/features/vod/presentation/movie_detail_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import '../../player/presentation/live_player_fakes.dart';
import '../vod_fakes.dart';

final _phare = testMovie(
  1,
  'Le Dernier Phare',
  category: 'Drame',
  year: 2024,
  duration: const Duration(minutes: 104),
  genres: {MovieGenre.drama},
  quality: VideoQuality.uhd,
  rating: 7.4,
  fromXtream: true,
);

final _details = MovieDetails(
  synopsis:
      "Sur une île de la mer d'Iroise, le dernier gardien de phare refuse "
      "l'automatisation.",
  cast: 'Paul Rivière, Inès Morvan',
  director: 'Maëlle Kerjean',
  genre: 'Drame',
  trailer: 'aBcDeF12345',
  updatedAt: DateTime.utc(2026, 12, 8),
);

final class _Harness {
  final bed = ScreenTestBed();
  final List<int> played = [];

  /// Position de départ de chaque lancement (`null` : le début, US08).
  final List<Duration?> starts = [];
  final List<int> opened = [];
  final List<Uri> urls = [];
  bool urlOpens = true;
  int closes = 0;

  Future<void> pump(
    WidgetTester tester, {
    List<Movie>? movies,
    Map<int, MovieDetails>? details,
    FormFactor formFactor = FormFactor.desktop,
    double textScale = 1,
    int movieId = 1,
  }) async {
    bed.vod.movies =
        movies ??
        [
          _phare,
          testMovie(2, "L'Été indien", category: 'Drame', year: 2019),
          testMovie(3, 'Basse saison', category: 'Comédie'),
        ];
    bed.vodDetails.byId.addAll(details ?? {1: _details});
    setSurface(
      tester,
      formFactor == FormFactor.mobile
          ? const Size(390, 844)
          : const Size(1440, 900),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...bed.overrides,
          urlOpenerProvider.overrideWithValue((url) async {
            urls.add(url);
            return urlOpens;
          }),
        ],
        child: verreHarness(
          MovieDetailScreen(
            movieId: movieId,
            onPlay: (id, {start}) {
              played.add(id);
              starts.add(start);
            },
            onOpenMovie: opened.add,
            onClose: () => closes++,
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

void main() {
  group('Fiche film (US06)', () {
    for (final formFactor in [FormFactor.desktop, FormFactor.mobile]) {
      testWidgets('synopsis, durée et année fournis (${formFactor.name})', (
        tester,
      ) async {
        final h = _Harness();
        await h.pump(tester, formFactor: formFactor);
        expect(find.text('Le Dernier Phare'), findsWidgets);
        expect(find.text('2024'), findsOneWidget);
        expect(find.text('1 h 44'), findsOneWidget);
        expect(find.text('Drame'), findsWidgets);
        expect(find.text('4K'), findsOneWidget);
        expect(find.text('Note 7,4'), findsOneWidget);
        expect(find.textContaining('dernier gardien de phare'), findsWidgets);
        expect(find.text('Maëlle Kerjean'), findsOneWidget);
        expect(find.text('Paul Rivière, Inès Morvan'), findsOneWidget);
        expect(h.bed.vodDetails.requests, [1]);
      });
    }

    testWidgets('sans détails (M3U) : ce que la playlist donne, sans '
        'synopsis', (tester) async {
      final h = _Harness();
      await h.pump(
        tester,
        movies: [testMovie(1, 'Quai Ouest', year: 2022)],
        details: const {},
      );
      expect(find.text('Quai Ouest'), findsWidgets);
      expect(find.text('2022'), findsOneWidget);
      expect(find.text('À propos'), findsNothing);
      expect(find.text('Bande-annonce'), findsNothing);
    });

    testWidgets('image : l\'affiche de la grille (en cache) aussitôt, le '
        'fond des détails en grand par-dessus', (tester) async {
      final h = _Harness();
      await h.pump(
        tester,
        movies: [
          testMovie(
            1,
            'Le Dernier Phare',
            poster: 'http://images.example.test/phare.jpg',
            fromXtream: true,
          ),
        ],
        details: {
          1: MovieDetails(
            backdrop: 'http://images.example.test/fond.jpg',
            updatedAt: DateTime.utc(2026, 12, 8),
          ),
        },
      );
      expect(
        h.bed.posterRequests,
        contains('http://images.example.test/phare.jpg'),
      );
      // L'affiche n'est jamais redemandée en grand.
      expect(h.bed.fullPosterRequests.nonNulls, [
        'http://images.example.test/fond.jpg',
      ]);
    });

    testWidgets('Lecture lance le film', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await tester.tap(find.text('Lecture'));
      expect(h.played, [1]);
    });

    testWidgets('bande-annonce YouTube ouverte dans le navigateur', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      await tester.tap(find.text('Bande-annonce'));
      await tester.pump();
      expect(h.urls, [
        Uri.parse('https://www.youtube.com/watch?v=aBcDeF12345'),
      ]);
      h.urlOpens = false;
      await tester.tap(find.text('Bande-annonce'));
      await tester.pump();
      expect(
        find.text("Impossible d'ouvrir la bande-annonce."),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('favori : ajouté puis retiré', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await tester.tap(find.bySemanticsLabel('Ajouter aux favoris'));
      await tester.pump();
      expect(h.bed.favorites.keys, [_phare.key]);
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Retirer des favoris'));
      await tester.pump();
      expect(h.bed.favorites.keys, isEmpty);
    });

    testWidgets('dans la même catégorie : ouvre l\'autre fiche', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      expect(find.text('Dans la même catégorie'), findsOneWidget);
      // Le prototype invisible de la rangée (titre vide) ne compte pas.
      final related = tester
          .widgetList<VPoster>(find.byType(VPoster))
          .where((p) => p.title.isNotEmpty);
      expect(related.map((p) => p.title), ["L'Été indien"]);
      // Sous le hero : on fait défiler jusqu'à la rangée.
      await tester.ensureVisible(find.text("L'Été indien").first);
      await tester.pumpAndSettle();
      await tester.tap(find.text("L'Été indien").first);
      expect(h.opened, [2]);
    });

    testWidgets('film disparu : la fiche se ferme', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      h.bed.vod.movies = const [];
      await tester.pump();
      await tester.pump();
      await tester.pump();
      expect(h.closes, 1);
    });

    for (final formFactor in [FormFactor.mobile, FormFactor.desktop]) {
      testWidgets('texte à 200 % sans débordement (${formFactor.name})', (
        tester,
      ) async {
        final h = _Harness();
        await h.pump(tester, formFactor: formFactor, textScale: 2);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
