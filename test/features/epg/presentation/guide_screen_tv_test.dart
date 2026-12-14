import 'package:dastv/app/main_shell.dart';
import 'package:dastv/app/router.dart';
import 'package:dastv/core/design/widgets/v_chips.dart';
import 'package:dastv/core/design/widgets/v_epg_grid.dart';
import 'package:dastv/core/design/widgets/v_focusable.dart';
import 'package:dastv/core/design/widgets/v_settings_group.dart';
import 'package:dastv/features/player/presentation/live_player_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/tv_app_harness.dart';
import '../../../core/design/verre_harness.dart';
import '../../player/presentation/live_player_fakes.dart';
import '../epg_fakes.dart';

/// Huit chaînes avec un guide : la grille n'en montre que six à la fois.
final _channels = [
  for (var i = 0; i < 8; i++)
    testChannel(i, 'Canal Nord $i', group: 'Généralistes', guideId: i + 1),
];

void main() {
  setUpAll(loadInter);

  late TvAppHarness app;

  setUp(() {
    app = TvAppHarness(channels: _channels);
    app.bed.epg.channels = _channels;
    for (var i = 0; i < _channels.length; i++) {
      app.bed.epg.programmes[i + 1] = [
        testProgramme('Journal $i', DateTime(2026, 11, 27, 19, 30)),
        testProgramme(
          'Le grand débat $i',
          DateTime(2026, 11, 27, 20, 30),
          minutes: 90,
          category: 'Débat',
          description: 'Quatre invités, une question.',
        ),
      ];
    }
  });

  Future<void> openGuide(WidgetTester tester) async {
    await app.pump(tester);
    app.router.go(AppRoutes.guide);
    await settleGuide(tester);
    await tester.pumpAndSettle();
  }

  /// Cadre d'une cellule du guide, à l'échelle de la surface TV.
  Rect cellRect(WidgetTester tester, String title) => tester.getRect(
    find.ancestor(of: find.text(title), matching: find.byType(VFocusable)),
  );

  group('Guide TV (TV-06, T10)', () {
    testWidgets('sans barre du haut ; jours en chips et filtre des chaînes', (
      tester,
    ) async {
      await openGuide(tester);
      expect(find.byType(MainTopBar), findsNothing);
      final days = tester.widget<VChips>(find.byType(VChips));
      expect(days.labels, ['Hier', 'Aujourd\'hui', 'Demain', 'Dim. 29']);
      expect(days.selectedIndex, 1);
      expect(find.text('Toutes les chaînes · 8 chaînes'), findsOneWidget);
    });

    testWidgets('Retour (Échap au clavier) ramène à l\'Accueil', (
      tester,
    ) async {
      await openGuide(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(app.location, AppRoutes.home);
    });

    testWidgets('bouton rond « < » à gauche des jours : retour à l\'Accueil', (
      tester,
    ) async {
      await openGuide(tester);
      final back = find.bySemanticsLabel('Retour');
      expect(back, findsOneWidget);
      expect(
        tester.getCenter(back).dx,
        lessThan(tester.getTopLeft(find.byType(VChips)).dx),
      );
      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(app.location, AppRoutes.home);
    });

    testWidgets('grille de 2 h et 6 chaînes à la fois', (tester) async {
      await openGuide(tester);
      final grid = tester.getRect(find.byType(VEpgGrid));
      final screen = tester.getRect(find.byType(LayoutBuilder).first);
      // Surface de 1920 px affichée sur 960 px.
      final scale = screen.width / 1920;

      // Une heure de programme couvre la moitié de la largeur des cellules
      // (moins l'écart de 6 px entre deux cellules).
      final hour = cellRect(tester, 'Journal 0');
      final programmesWidth = grid.width - 320 * scale;
      expect(
        hour.width,
        moreOrLessEquals(programmesWidth / 2 - 6 * scale, epsilon: 2),
      );

      // Six lignes entièrement visibles, pas de septième.
      final visible = [
        for (final element in find.byType(VEpgChannel).evaluate())
          if (tester.getRect(find.byWidget(element.widget)).bottom <=
              grid.bottom + 1)
            element,
      ];
      expect(visible, hasLength(6));
      expect(grid.bottom, lessThanOrEqualTo(screen.bottom));
    });

    testWidgets('le focus part du programme en cours de la première chaîne ; '
        'l\'aperçu suit le focus', (tester) async {
      await openGuide(tester);
      expect(focusedLabel(), contains('Journal 0'));
      // Aperçu : titre en grand, chaîne et horaires, aide.
      expect(find.text('Journal 0'), findsNWidgets(2));
      expect(find.text('OK pour regarder'), findsOneWidget);
      expect(find.textContaining('Canal Nord 0 · 19:30'), findsOneWidget);

      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(focusedLabel(), contains('Le grand débat 0'));
      expect(find.text('Le grand débat 0'), findsNWidgets(2));
      expect(find.text('Quatre invités, une question.'), findsOneWidget);
      expect(find.textContaining('· Débat'), findsOneWidget);

      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(focusedLabel(), contains('Canal Nord 1'));
    });

    testWidgets('OK lance la chaîne du programme focalisé', (tester) async {
      await openGuide(tester);
      await press(tester, LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(LivePlayerScreen), findsOneWidget);
      expect(app.bed.service.opens.last.url.toString(), _channels[1].streamUrl);
    });

    testWidgets('le filtre des chaînes se choisit dans un dialogue', (
      tester,
    ) async {
      app.bed.favorites.keys.add(_channels[3].key);
      await openGuide(tester);
      await tester.tap(find.text('Toutes les chaînes · 8 chaînes'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(VSettingsRow, 'Favoris').hitTestable(),
      );
      await settleGuide(tester);
      await tester.pumpAndSettle();
      expect(find.text('Favoris · 1 chaîne'), findsOneWidget);
      expect(find.byType(VEpgChannel), findsOneWidget);
    });
  });
}
