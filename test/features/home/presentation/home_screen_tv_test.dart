import 'package:dastv/app/main_shell.dart';
import 'package:dastv/app/router.dart';
import 'package:dastv/core/design/widgets/v_button.dart';
import 'package:dastv/core/design/widgets/v_hero.dart';
import 'package:dastv/core/design/widgets/v_media_card.dart';
import 'package:dastv/core/design/widgets/v_rail.dart';
import 'package:dastv/features/vod/domain/playback_progress.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../app/tv_app_harness.dart';
import '../../../core/design/verre_harness.dart';
import '../../channels/presentation/channels_harness.dart';
import '../../epg/epg_fakes.dart' show testNow;
import '../../vod/vod_fakes.dart';

PlaybackPosition _at(int minutes, int duration) => PlaybackPosition(
  position: Duration(minutes: minutes),
  duration: Duration(minutes: duration),
  updatedAt: testNow,
);

final _resume = [
  ResumeMovie(testMovie(1, 'Le Dernier Phare'), _at(42, 104)),
  ResumeMovie(testMovie(2, 'Basse saison'), _at(10, 90)),
];

Finder _rail(String title) =>
    find.byWidgetPredicate((w) => w is VRail && w.title == title);

void main() {
  setUpAll(loadInter);

  late TvAppHarness app;

  setUp(() {
    app = TvAppHarness();
    app.bed.history.recent = [testPlaylist[0], testPlaylist[1]];
    app.bed.favorites.keys.add(testPlaylist[3].key);
    app.bed.progress.resume = _resume;
  });

  /// Surface TV de 1920 × 1080 affichée sur 960 × 540 : un pixel de
  /// maquette vaut un demi-pixel de test.
  const scale = 0.5;
  const screenHeight = 540.0;

  group('Accueil TV (TV-04, T10)', () {
    testWidgets('hero sur toute la hauteur, barre posée dessus ; le focus '
        'part de « Regarder »', (tester) async {
      await app.pump(tester);
      final hero = tester.getRect(find.byType(VHero));
      expect(hero.top, 0);
      expect(hero.height, screenHeight);
      expect(
        find.descendant(
          of: find.byType(VHero),
          matching: find.byType(MainTopBar),
        ),
        findsOneWidget,
      );
      expect(
        focusedLeaf()!.context!.findAncestorWidgetOfExactType<VButton>()?.label,
        'Regarder',
      );
    });

    testWidgets('une seule rangée dépasse en bas : « Reprendre », en cartes '
        'de 420 px', (tester) async {
      await app.pump(tester);
      final rails = tester.widgetList<VRail>(find.byType(VRail)).toList();
      expect(rails.map((r) => r.title), [
        'Reprendre',
        'Chaînes favorites',
        'Récemment regardées',
      ]);

      final first = tester.getRect(_rail('Reprendre'));
      expect(first.top, lessThan(screenHeight));
      // TV-04 : la rangée dépasse de 60 px sous le bas de l'écran.
      expect(first.bottom, moreOrLessEquals(screenHeight + 60 * scale));
      expect(
        tester.getRect(_rail('Chaînes favorites')).top,
        greaterThan(screenHeight),
      );

      final card = tester.getRect(find.byType(VMediaCard).first);
      expect(card.width, moreOrLessEquals(420 * scale));
    });

    testWidgets('chaque rangée se cale sur le focus ; la barre n\'est '
        'visible qu\'en haut et revient en remontant', (tester) async {
      await app.pump(tester);
      Rect bar() => tester.getRect(find.byType(MainTopBar));
      expect(bar().top, greaterThanOrEqualTo(0));

      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(focusedLabel(), contains('Le Dernier Phare'));
      // Rangée calée à la marge de sécurité (54 px), barre sortie de
      // l'écran.
      expect(
        tester.getRect(_rail('Reprendre')).top,
        moreOrLessEquals(54 * scale, epsilon: 1),
      );
      expect(bar().bottom, lessThanOrEqualTo(0));

      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(
        tester.getRect(_rail('Chaînes favorites')).top,
        moreOrLessEquals(54 * scale, epsilon: 1),
      );

      await press(tester, LogicalKeyboardKey.arrowUp);
      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(
        focusedLeaf()!.context!.findAncestorWidgetOfExactType<VButton>(),
        isNotNull,
      );
      expect(bar().top, moreOrLessEquals(0));
    });

    testWidgets('« Films ajoutés récemment » : ↓ jusqu\'à la rangée, → '
        'jusqu\'à « Voir plus », OK ouvre Films (demande du 14/12/2026)', (
      tester,
    ) async {
      app.bed.vod.movies = [
        for (var i = 0; i < 3; i++)
          testMovie(
            i + 10,
            'Film $i',
            addedAt: testNow.subtract(Duration(days: i)),
          ),
      ];
      app.bed.series.series = [testSeries(1, 'Série 0', addedAt: testNow)];
      await app.pump(tester);
      // Reprendre, favoris, récemment regardées, puis les films.
      for (var i = 0; i < 4; i++) {
        await press(tester, LogicalKeyboardKey.arrowDown);
      }
      expect(focusedLabel(), startsWith('Film 0'));
      // ← au début : on reste dans la rangée.
      await press(tester, LogicalKeyboardKey.arrowLeft);
      expect(focusedLabel(), startsWith('Film 0'));
      for (var i = 0; i < 3; i++) {
        await press(tester, LogicalKeyboardKey.arrowRight);
      }
      expect(focusedLabel(), 'Voir plus');
      // → au bout : pas de saut dans « Séries ajoutées récemment ».
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(focusedLabel(), 'Voir plus');
      // ↓ y mène (la carte juste en dessous) ; → au bout des séries ne
      // remonte pas dans les films, ← au début non plus.
      String? rail() =>
          focusedLeaf()!.context!.findAncestorWidgetOfExactType<VRail>()?.title;
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(rail(), 'Séries ajoutées récemment');
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(rail(), 'Séries ajoutées récemment');
      await press(tester, LogicalKeyboardKey.arrowLeft);
      expect(focusedLabel(), startsWith('Série 0'));
      await press(tester, LogicalKeyboardKey.arrowLeft);
      expect(focusedLabel(), startsWith('Série 0'));
      // ↑ revient aux films ; OK sur « Voir plus » ouvre Films.
      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(rail(), 'Films ajoutés récemment');
      for (var i = 0; i < 3; i++) {
        await press(tester, LogicalKeyboardKey.arrowRight);
      }
      expect(focusedLabel(), 'Voir plus');
      await press(tester, LogicalKeyboardKey.select);
      expect(app.location, AppRoutes.movies);
    });
  });
}
