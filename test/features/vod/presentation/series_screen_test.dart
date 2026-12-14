import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_chips.dart';
import 'package:dastv/core/design/widgets/v_poster.dart';
import 'package:dastv/core/design/widgets/v_search_field.dart';
import 'package:dastv/features/vod/domain/playback_progress.dart';
import 'package:dastv/features/vod/presentation/series_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import '../../player/presentation/live_player_fakes.dart';
import '../vod_fakes.dart';

final _series = [
  testSeries(
    1,
    'Kilomètre 0',
    category: 'Fiction',
    seasonCount: 2,
    episodeCount: 12,
    addedAt: DateTime.utc(2026, 12),
  ),
  testSeries(
    2,
    'Les Veilleurs',
    category: 'Fiction',
    seasonCount: 1,
    episodeCount: 8,
  ),
  testSeries(3, 'Atlas', category: 'Documentaire', year: 2025),
];

final class _Harness {
  final bed = ScreenTestBed();
  final List<int> opened = [];
  final List<ResumeEntry> resumed = [];

  Future<void> pump(
    WidgetTester tester, {
    FormFactor formFactor = FormFactor.desktop,
    double textScale = 1,
  }) async {
    bed.series.series = _series;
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
          SeriesScreen(onOpenSeries: opened.add, onResume: resumed.add),
          formFactor: formFactor,
          textScale: textScale,
          center: false,
        ),
      ),
    );
    await settle(tester);
  }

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
  group('Écran Séries (US07)', () {
    testWidgets('chips comme les Films, légende saisons et épisodes', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      final chips = tester.widget<VChips>(find.byType(VChips));
      expect(chips.labels, [
        'Ajoutés récemment',
        'Toutes',
        'Favoris',
        'Fiction',
        'Documentaire',
      ]);
      expect(h.posters(tester), ['Kilomètre 0']);

      await tester.tap(find.text('Toutes'));
      await h.settle(tester);
      expect(h.posters(tester), ['Kilomètre 0', 'Les Veilleurs', 'Atlas']);
      expect(find.text('3 séries'), findsOneWidget);
      expect(find.text('2 saisons'), findsOneWidget);
      expect(find.text('1 saison · 8 épisodes'), findsOneWidget);
      expect(find.text('2025'), findsOneWidget);

      await tester.tap(find.text('Documentaire'));
      await h.settle(tester);
      expect(h.posters(tester), ['Atlas']);
    });

    testWidgets('recherche, puis ouverture de la fiche', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await tester.enterText(find.byType(VSearchField), 'veill');
      await tester.pump(const Duration(milliseconds: 200));
      await h.settle(tester);
      expect(h.posters(tester), ['Les Veilleurs']);
      await tester.tap(find.byType(VPoster));
      await tester.pump();
      expect(h.opened, [2]);
    });

    testWidgets('« Vues récemment » : chip après Favoris, dès qu\'une '
        'série a été regardée', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      expect(find.text('Vues récemment'), findsNothing);

      h.bed.series.watchedIds = [3, 1];
      h.bed.series.changed();
      await h.settle(tester);
      final chips = tester.widget<VChips>(find.byType(VChips));
      expect(chips.labels.take(4), [
        'Ajoutés récemment',
        'Toutes',
        'Favoris',
        'Vues récemment',
      ]);
      await tester.tap(find.text('Vues récemment'));
      await h.settle(tester);
      expect(h.posters(tester), ['Atlas', 'Kilomètre 0']);
    });

    testWidgets('favoris vides : message dédié', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await tester.tap(find.text('Favoris'));
      await h.settle(tester);
      expect(find.text('Aucune série favorite'), findsOneWidget);
    });

    testWidgets('mobile : un peu d\'air sous les chips (demande du '
        '14/12/2026)', (tester) async {
      final h = _Harness();
      await h.pump(tester, formFactor: FormFactor.mobile);
      expect(
        tester.getTopLeft(find.byType(CustomScrollView)).dy -
            tester.getBottomLeft(find.byType(VChips)).dy,
        greaterThanOrEqualTo(12),
      );
    });

    testWidgets('mobile, texte à 200 % : pas de débordement', (tester) async {
      final h = _Harness();
      await h.pump(tester, formFactor: FormFactor.mobile, textScale: 2);
      expect(tester.takeException(), isNull);
    });
  });
}
