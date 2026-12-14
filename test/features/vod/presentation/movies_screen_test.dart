import 'package:dastv/app/main_shell.dart';
import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_chips.dart';
import 'package:dastv/core/design/widgets/v_empty_state.dart';
import 'package:dastv/core/design/widgets/v_poster.dart';
import 'package:dastv/core/design/widgets/v_search_field.dart';
import 'package:dastv/features/vod/domain/playback_progress.dart';
import 'package:dastv/features/vod/domain/vod_repository.dart';
import 'package:dastv/features/vod/presentation/movies_screen.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import '../../player/presentation/live_player_fakes.dart';
import '../vod_fakes.dart';

/// Catalogue fictif : deux catégories et un film sans catégorie.
final _movies = [
  testMovie(
    1,
    'Le Dernier Phare',
    category: 'Drame',
    year: 2024,
    duration: const Duration(minutes: 104),
    genres: {MovieGenre.drama},
    releasedAt: DateTime.utc(2026, 11, 25),
    addedAt: DateTime.utc(2026, 12),
  ),
  testMovie(
    2,
    "L'Été indien",
    category: 'Drame',
    year: 2019,
    genres: {MovieGenre.drama, MovieGenre.romance},
    addedAt: DateTime.utc(2026, 11),
  ),
  testMovie(
    3,
    'Basse saison',
    category: 'Comédie',
    year: 2022,
    genres: {MovieGenre.comedy},
    addedAt: DateTime.utc(2026, 10),
  ),
  testMovie(4, 'Quai Ouest', year: 2022, addedAt: DateTime.utc(2026, 9)),
];

final class _Harness {
  final bed = ScreenTestBed();
  final List<int> opened = [];
  final List<ResumeEntry> resumed = [];

  Future<void> pump(
    WidgetTester tester, {
    List<Movie>? movies,
    FormFactor formFactor = FormFactor.desktop,
    double textScale = 1,
  }) async {
    bed.vod.movies = movies ?? _movies;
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
          MoviesScreen(onOpenMovie: opened.add, onResume: resumed.add),
          formFactor: formFactor,
          textScale: textScale,
          center: false,
        ),
      ),
    );
    await settle(tester);
  }

  /// Flux du dépôt, pages lues après la construction.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump();
    }
  }

  List<String> posters(WidgetTester tester) => [
    for (final poster in tester.widgetList<VPoster>(find.byType(VPoster)))
      poster.title,
  ];
}

void main() {
  group('Écran Films (US06)', () {
    testWidgets('catégories en chips, affiches de la catégorie choisie', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      final chips = tester.widget<VChips>(find.byType(VChips));
      expect(chips.labels, [
        'Ajoutés récemment',
        'Tous',
        'Favoris',
        'Drame',
        'Comédie',
        'Sans catégorie',
      ]);
      // Ajoutés récemment, choisi d'abord : le dernier mois, les plus
      // récents d'abord.
      expect(chips.selectedIndex, 0);
      expect(h.posters(tester), ['Le Dernier Phare', "L'Été indien"]);
      expect(find.text('2 titres'), findsOneWidget);

      await tester.tap(find.text('Tous'));
      await h.settle(tester);
      expect(h.posters(tester), [
        'Le Dernier Phare',
        "L'Été indien",
        'Basse saison',
        'Quai Ouest',
      ]);
      expect(find.text('4 titres'), findsOneWidget);

      await tester.tap(find.text('Drame'));
      await h.settle(tester);
      expect(h.posters(tester), ['Le Dernier Phare', "L'Été indien"]);
      expect(find.text('2 titres'), findsOneWidget);

      await tester.tap(find.text('Sans catégorie'));
      await h.settle(tester);
      expect(h.posters(tester), ['Quai Ouest']);
      expect(find.text('1 titre'), findsOneWidget);
    });

    testWidgets('affiches chargées à l\'affichage, légende année · durée', (
      tester,
    ) async {
      final h = _Harness();
      final movies = [
        for (var i = 0; i < 400; i++)
          testMovie(100 + i, 'Film $i', category: 'Drame', year: 2020),
      ];
      await h.pump(tester, movies: movies);
      // Une seule page lue, et seulement les affiches visibles.
      expect(h.bed.vod.pageRequests, hasLength(1));
      expect(h.bed.posterRequests.length, lessThan(100));
      expect(find.text('400 titres'), findsOneWidget);

      await h.pump(tester);
      final phare = tester
          .widgetList<VPoster>(find.byType(VPoster))
          .firstWhere((poster) => poster.title == 'Le Dernier Phare');
      expect(phare.subtitle, '2024 · 1 h 44');
    });

    testWidgets('grille : un écran d\'avance construit, affiches comprises', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      final scroll = tester.widget<CustomScrollView>(
        find.byType(CustomScrollView),
      );
      expect(scroll.scrollCacheExtent?.style, CacheExtentStyle.viewport);
      expect(scroll.scrollCacheExtent?.value, 1);
    });

    testWidgets('badge Nouveau : sorti il y a un mois au plus', (tester) async {
      final h = _Harness();
      h.bed.now = DateTime.utc(2026, 12, 8);
      await tester.runAsync(() async {});
      await h.pump(tester);
      await tester.tap(find.text('Tous'));
      await h.settle(tester);
      final badges = {
        for (final poster in tester.widgetList<VPoster>(find.byType(VPoster)))
          poster.title: poster.badge,
      };
      expect(badges['Le Dernier Phare'], isNotNull);
      expect(badges['Basse saison'], isNull);
    });

    testWidgets('filtres Genre et Année, compteur à jour', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await tester.tap(find.text('Tous'));
      await h.settle(tester);
      await tester.tap(find.text('Genre : Tous'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Romance').last);
      await tester.pumpAndSettle();
      await h.settle(tester);
      expect(find.text('Genre : Romance'), findsOneWidget);
      expect(h.posters(tester), ["L'Été indien"]);
      expect(find.text('1 titre'), findsOneWidget);

      await tester.tap(find.text('Genre : Romance'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tous').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Année : Toutes'));
      await tester.pumpAndSettle();
      // Le dialogue est au-dessus des légendes « 2022 ».
      await tester.tap(find.text('2022').last);
      await tester.pumpAndSettle();
      await h.settle(tester);
      expect(h.posters(tester), ['Basse saison', 'Quai Ouest']);
      expect(find.text('2 titres'), findsOneWidget);
    });

    testWidgets('chip Favoris : vide, puis le film ajouté', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await tester.tap(find.text('Favoris'));
      await h.settle(tester);
      expect(find.byType(VEmptyState), findsOneWidget);
      expect(find.text('Aucun film favori'), findsOneWidget);

      await h.bed.favorites.add(_movies[2].key, at: DateTime.utc(2026));
      h.bed.vod.favoritesChanged();
      await h.settle(tester);
      expect(h.posters(tester), ['Basse saison']);
      expect(find.text('1 titre'), findsOneWidget);
    });

    testWidgets('recherche dans le titre, sans accents ni casse', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      await tester.enterText(find.byType(VSearchField), 'ETE');
      await tester.pump(const Duration(milliseconds: 200));
      await h.settle(tester);
      expect(h.posters(tester), ["L'Été indien"]);

      await tester.enterText(find.byType(VSearchField), 'zzz');
      await tester.pump(const Duration(milliseconds: 200));
      await h.settle(tester);
      expect(find.text('Aucun film trouvé'), findsOneWidget);
    });

    testWidgets('une affiche ouvre la fiche', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await tester.tap(find.text("L'Été indien").first);
      expect(h.opened, [2]);
    });

    testWidgets('rien d\'ajouté depuis un mois : pas de chip Ajoutés '
        'récemment, Tous choisi', (tester) async {
      final h = _Harness();
      await h.pump(
        tester,
        movies: [
          testMovie(1, 'Bleu nuit', category: 'Drame'),
          testMovie(2, 'Aube', addedAt: DateTime.utc(2026, 9)),
        ],
      );
      final chips = tester.widget<VChips>(find.byType(VChips));
      expect(chips.labels.take(2), ['Tous', 'Favoris']);
      expect(chips.selectedIndex, 0);
      expect(h.posters(tester), ['Bleu nuit', 'Aube']);
    });

    for (final formFactor in [FormFactor.mobile, FormFactor.desktop]) {
      testWidgets('texte à 200 % sans débordement (${formFactor.name})', (
        tester,
      ) async {
        final h = _Harness();
        await h.pump(tester, formFactor: formFactor, textScale: 2);
        expect(tester.takeException(), isNull);
        expect(h.posters(tester), isNotEmpty);
      });
    }

    testWidgets('mobile : Vidéothèque, grille de 3 colonnes', (tester) async {
      final h = _Harness();
      await h.pump(tester, formFactor: FormFactor.mobile);
      expect(find.text('Vidéothèque'), findsOneWidget);
      // Un peu d'air sous les chips (demande du 14/12/2026).
      expect(
        tester.getTopLeft(find.byType(CustomScrollView)).dy -
            tester.getBottomLeft(find.byType(VChips)).dy,
        greaterThanOrEqualTo(12),
      );
      await tester.tap(find.text('Tous'));
      await h.settle(tester);
      final first = tester.getTopLeft(find.byType(VPoster).at(0));
      final third = tester.getTopLeft(find.byType(VPoster).at(2));
      final fourth = tester.getTopLeft(find.byType(VPoster).at(3));
      expect(third.dy, first.dy);
      expect(fourth.dy, greaterThan(first.dy));
    });
  });

  testWidgets('navigation : Films seulement avec des films', (tester) async {
    final bed = ScreenTestBed();
    setSurface(tester, const Size(1440, 900));
    await tester.pumpWidget(
      ProviderScope(
        overrides: bed.overrides,
        child: verreHarness(
          const MainTopBar(current: MainSection.home),
          formFactor: FormFactor.desktop,
          center: false,
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('Films'), findsNothing);
    expect(find.text('Guide'), findsOneWidget);
    bed.vod.movies = _movies;
    await tester.pump();
    await tester.pump();
    expect(find.text('Films'), findsOneWidget);
  });
}
