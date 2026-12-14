import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_chips.dart';
import 'package:dastv/features/vod/domain/series.dart';
import 'package:dastv/features/vod/presentation/series_detail_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import '../../player/presentation/live_player_fakes.dart';
import '../vod_fakes.dart';

final _km = testSeries(
  1,
  'Kilomètre 0',
  year: 2025,
  seasonCount: 2,
  episodeCount: 3,
  synopsis: 'Une route, des vies.',
  genre: 'Drame',
);

final _episodes = [
  testEpisode(
    11,
    seriesId: 1,
    number: 1,
    title: 'Le départ',
    duration: const Duration(minutes: 45),
    thumbnail: 'http://img.example.test/e11.jpg',
  ),
  testEpisode(12, seriesId: 1, number: 2, title: 'Le col'),
  testEpisode(21, seriesId: 1, season: 2, number: 1, title: 'Le retour'),
];

final class _Harness {
  final bed = ScreenTestBed();
  final List<int> played = [];

  /// Position de départ de chaque lancement (`null` : le début, US08).
  final List<Duration?> starts = [];
  int closes = 0;

  Future<void> pump(
    WidgetTester tester, {
    FormFactor formFactor = FormFactor.desktop,
    double textScale = 1,
    Set<int> seen = const {},
  }) async {
    bed.series.series = [_km];
    bed.series.seenKeys.addAll([
      for (final e in _episodes)
        if (seen.contains(e.id)) e.key,
    ]);
    bed.series.episodes = {1: _episodes};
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
          SeriesDetailScreen(
            seriesId: 1,
            onPlayEpisode: (id, {start}) {
              played.add(id);
              starts.add(start);
            },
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
  group('Fiche série (US07)', () {
    for (final formFactor in [FormFactor.desktop, FormFactor.mobile]) {
      testWidgets(
        'saisons, épisodes dans l\'ordre, « Vu » (${formFactor.name})',
        (tester) async {
          final h = _Harness();
          await h.pump(tester, formFactor: formFactor, seen: {11});
          expect(find.text('Kilomètre 0'), findsWidgets);
          if (formFactor == FormFactor.mobile) {
            expect(find.text('2025 · 2 saisons · Drame'), findsOneWidget);
          } else {
            expect(find.text('2025'), findsOneWidget);
            expect(find.text('2 saisons'), findsOneWidget);
          }
          expect(find.textContaining('Une route, des vies.'), findsWidgets);
          expect(find.text('Saison 1'), findsWidgets);
          expect(find.text('Saison 2'), findsOneWidget);

          final first = tester.getTopLeft(find.text('1. Le départ')).dy;
          final second = tester.getTopLeft(find.text('2. Le col')).dy;
          expect(first, lessThan(second));
          expect(find.text('Vu'), findsOneWidget);
          expect(find.text('45 min'), findsOneWidget);
          expect(find.text('1. Le retour'), findsNothing);
          // Détails demandés une fois à l'ouverture (RG10).
          expect(h.bed.seriesDetails.requests, [1]);
        },
      );
    }

    testWidgets('miniatures des épisodes demandées en priorité (T10)', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      expect(
        h.bed.priorityPosterRequests,
        contains('http://img.example.test/e11.jpg'),
      );
    });

    testWidgets('Lecture du premier épisode pas encore vu', (tester) async {
      final h = _Harness();
      await h.pump(tester, seen: {11});
      expect(find.text('Lecture S1 · É2'), findsOneWidget);
      await tester.tap(find.text('Lecture S1 · É2'));
      await tester.pump();
      expect(h.played, [12]);
    });

    testWidgets('saison 1 entièrement vue : saison 2 affichée', (tester) async {
      final h = _Harness();
      await h.pump(tester, seen: {11, 12});
      expect(find.text('Lecture S2 · É1'), findsOneWidget);
      expect(find.text('1. Le retour'), findsOneWidget);
    });

    testWidgets('changer de saison, puis lancer un épisode', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      expect(find.text('Lecture S1 · É1'), findsOneWidget);
      await tester.tap(find.text('Saison 2'));
      await tester.pump();
      expect(find.text('1. Le départ'), findsNothing);
      await tester.tap(find.text('1. Le retour'));
      await tester.pump();
      expect(h.played, [21]);
    });

    testWidgets('épisode vu dans le lecteur : « Vu » apparaît', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      expect(find.text('Vu'), findsNothing);
      h.bed.series.seenKeys.add(_episodes.first.key);
      h.bed.series.changed();
      await tester.pump();
      await tester.pump();
      expect(find.text('Vu'), findsOneWidget);
      expect(find.text('Lecture S1 · É2'), findsOneWidget);
    });

    testWidgets('série disparue : la fiche se ferme', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      h.bed.series.series = const <TvSeries>[];
      await tester.pump();
      await tester.pump();
      expect(h.closes, 1);
    });

    testWidgets('PC, plus de 4 saisons : chips au lieu du segmenté', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      h.bed.series.episodes = {
        1: [
          for (var season = 1; season <= 6; season++)
            testEpisode(season * 10, seriesId: 1, season: season, number: 1),
        ],
      };
      await tester.pump();
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byType(VSegmented), findsNothing);
      expect(find.byType(VChips), findsOneWidget);
      expect(find.text('Saison 6'), findsOneWidget);
    });

    testWidgets('une seule saison : pas de sélecteur', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      h.bed.series.episodes = {1: _episodes.take(2).toList()};
      await tester.pump();
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byType(VSegmented), findsNothing);
      expect(find.byType(VChips), findsNothing);
    });

    testWidgets('texte agrandi à 200 % sans débordement', (tester) async {
      final h = _Harness();
      await h.pump(tester, formFactor: FormFactor.mobile, textScale: 2);
      expect(tester.takeException(), isNull);
    });
  });
}
