import 'dart:async';

import 'package:dastv/app/router.dart';
import 'package:dastv/core/design/widgets/v_channel_row.dart';
import 'package:dastv/core/design/widgets/v_chips.dart';
import 'package:dastv/core/design/widgets/v_search_field.dart';
import 'package:dastv/core/design/widgets/v_settings_group.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/player/presentation/live_player_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../app/tv_app_harness.dart';
import '../../../core/design/verre_harness.dart';
import 'channels_harness.dart';

/// Catégories affichées, dans l'ordre, avec leur nombre de chaînes.
List<(String, String?)> categories(WidgetTester tester) => [
  for (final row in tester.widgetList<VSettingsRow>(find.byType(VSettingsRow)))
    (row.label, row.value),
];

void main() {
  setUpAll(loadInter);

  late TvAppHarness app;

  setUp(() => app = TvAppHarness());

  Future<void> openLive(WidgetTester tester) async {
    await app.pump(tester);
    app.router.go(AppRoutes.live);
    await tester.pumpAndSettle();
  }

  group('Direct TV, niveau 1 : catégories (T10)', () {
    testWidgets('Favoris, Toutes les chaînes, groupes et Sans groupe, '
        'avec leur nombre de chaînes', (tester) async {
      app.bed.favorites.keys.add(testPlaylist[2].key);
      await openLive(tester);

      expect(categories(tester), [
        ('Favoris', '1'),
        ('Toutes les chaînes', '6'),
        ('Généralistes', '2'),
        ('Info', '2'),
        ('Sport', '1'),
        ('Sans groupe', '1'),
      ]);
      expect(find.text('6 chaînes'), findsOneWidget);
      // Pas de liste de chaînes ni de chips à ce niveau.
      expect(find.byType(VChannelRow), findsNothing);
      expect(find.byType(VChips), findsNothing);
    });

    testWidgets('la première catégorie a le focus ; ← → changent de '
        'colonne, ↑ ↓ de ligne', (tester) async {
      await openLive(tester);
      expect(focusedLabel(), 'Favoris, 0');

      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(focusedLabel(), 'Toutes les chaînes, 6');
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(focusedLabel(), 'Info, 2');
      await press(tester, LogicalKeyboardKey.arrowLeft);
      expect(focusedLabel(), 'Généralistes, 2');
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(focusedLabel(), 'Sport, 1');
      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(focusedLabel(), 'Généralistes, 2');
    });

    testWidgets('la grille défile jusqu\'à la dernière catégorie', (
      tester,
    ) async {
      app = TvAppHarness(
        channels: [
          for (var i = 0; i < 40; i++) testChannel(i, 'Canal $i', 'Groupe $i'),
        ],
      );
      await openLive(tester);
      // 42 catégories sur deux colonnes : 21 lignes.
      for (var i = 0; i < 20; i++) {
        await press(tester, LogicalKeyboardKey.arrowDown);
      }
      expect(focusedLabel(), 'Groupe 38, 1');
      expect(find.text('Groupe 38'), findsOneWidget);
    });
  });

  group('Direct TV, niveau 2 : chaînes d\'une catégorie (T10)', () {
    testWidgets('OK ouvre les chaînes de la catégorie, comme sur PC, sans '
        'chips ni recherche ; la première a le focus', (tester) async {
      await openLive(tester);
      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(focusedLabel(), 'Info, 2');
      await press(tester, LogicalKeyboardKey.select);

      expect(app.location, startsWith(AppRoutes.liveChannelsPath));
      expect(rowNames(tester), ['Atlas Info', 'Atlas Info Régions']);
      expect(find.text('Info'), findsOneWidget);
      expect(find.text('2 chaînes'), findsOneWidget);
      expect(find.byType(VChips), findsNothing);
      expect(find.byType(VSearchField), findsNothing);
      expect(find.bySemanticsLabel('Retour'), findsOneWidget);
      expect(focusedLabel(), 'Atlas Info');
      // Aperçu vide tant que rien ne joue.
      expect(find.textContaining('Choisissez une chaîne'), findsOneWidget);
    });

    testWidgets('OK lance la chaîne dans l\'aperçu ; OK sur la chaîne en '
        'cours ouvre le plein écran', (tester) async {
      await openLive(tester);
      unawaited(
        app.router.push(AppRoutes.liveChannels(const GroupChannels('Info'))),
      );
      await tester.pumpAndSettle();

      // Lecture en cours : l'indicateur de chargement tourne sans fin.
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        app.bed.service.opens.last.url.toString(),
        testPlaylist[1].streamUrl,
      );
      expect(find.byType(LivePlayerScreen), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(LivePlayerScreen), findsOneWidget);
      expect(app.bed.service.opens, hasLength(1));
    });

    testWidgets('Retour revient aux catégories, sur la catégorie quittée', (
      tester,
    ) async {
      await openLive(tester);
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(focusedLabel(), 'Sport, 1');
      await press(tester, LogicalKeyboardKey.select);
      expect(rowNames(tester), ['Horizon Sport']);

      await pressBack(tester);
      expect(app.location, AppRoutes.live);
      expect(find.byType(VChannelRow), findsNothing);
      expect(focusedLabel(), 'Sport, 1');
    });

    testWidgets('le bouton rond « < » revient aussi aux catégories', (
      tester,
    ) async {
      await openLive(tester);
      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.select);
      expect(rowNames(tester), hasLength(6));

      await tester.tap(find.bySemanticsLabel('Retour'));
      await tester.pumpAndSettle();
      expect(app.location, AppRoutes.live);
      expect(focusedLabel(), 'Toutes les chaînes, 6');
    });
  });
}
