import 'package:dastv/app/app.dart';
import 'package:dastv/app/router.dart';
import 'package:dastv/core/design/widgets/v_chips.dart';
import 'package:dastv/core/design/widgets/v_icon_button.dart';
import 'package:dastv/core/design/widgets/v_nav_pill.dart';
import 'package:dastv/core/design/widgets/v_search_field.dart';
import 'package:dastv/core/design/widgets/v_tab_bar.dart';
import 'package:dastv/features/channels/presentation/channels_providers.dart';
import 'package:dastv/features/channels/presentation/channels_screen.dart';
import 'package:dastv/features/home/presentation/home_screen.dart';
import 'package:dastv/features/onboarding/presentation/welcome_screen.dart';
import 'package:dastv/features/player/presentation/live_player_screen.dart';
import 'package:dastv/features/search/presentation/search_screen.dart';
import 'package:dastv/features/settings/presentation/settings_screen.dart';
import 'package:dastv/features/sources/presentation/edit_source_screen.dart';
import 'package:dastv/features/sources/presentation/sources_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design/verre_harness.dart';
import '../features/channels/presentation/channels_harness.dart';
import '../features/player/presentation/live_player_fakes.dart';
import '../features/settings/presentation/settings_fakes.dart';
import '../features/sources/presentation/sources_fakes.dart';
import 'app_harness.dart';

void main() {
  setUpAll(loadInter);

  late ScreenTestBed bed;
  late SettingsTestBed settings;

  setUp(() {
    bed = ScreenTestBed();
    settings = SettingsTestBed();
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    required Size size,
    List<String> sources = const ['Maison'],
  }) async {
    setSurface(tester, size);
    final router = buildRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      withProviders(
        DastvApp(locale: const Locale('fr'), router: router),
        sources: FakeSourceRepository(sources),
        overrides: [
          ...bed.overrides,
          ...settings.overrides,
          channelRepositoryProvider.overrideWithValue(
            FakeChannels(testPlaylist, bed.favorites),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  const desktop = Size(1440, 900);
  const phone = Size(390, 844);

  group('Navigation principale (US14)', () {
    testWidgets('avec une source, l\'app s\'ouvre sur l\'Accueil', (
      tester,
    ) async {
      await pumpApp(tester, size: desktop);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('PC : la pilule affiche Accueil, Direct et Guide (US04)', (
      tester,
    ) async {
      await pumpApp(tester, size: desktop);
      final pill = tester.widget<VNavPill>(find.byType(VNavPill));
      expect(pill.items, ['Accueil', 'Direct', 'Guide']);
      expect(pill.selectedIndex, 0);
      for (final hidden in ['Films', 'Séries', 'Vidéothèque']) {
        expect(find.text(hidden), findsNothing);
      }
      expect(find.byType(VTabBar), findsNothing);
      expect(find.bySemanticsLabel('Rechercher'), findsOneWidget);
      expect(find.bySemanticsLabel('Réglages'), findsOneWidget);
      expect(find.bySemanticsLabel('Sources'), findsNothing);
    });

    testWidgets('PC : la pilule passe de l\'Accueil à Direct et retour', (
      tester,
    ) async {
      await pumpApp(tester, size: desktop);
      await tester.tap(
        find.descendant(
          of: find.byType(VNavPill),
          matching: find.text('Direct'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ChannelsScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
      final pill = tester.widget<VNavPill>(find.byType(VNavPill));
      expect(pill.selectedIndex, 1);

      await tester.tap(
        find.descendant(
          of: find.byType(VNavPill),
          matching: find.text('Accueil'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('mobile : la barre d\'onglets affiche Accueil, Direct et '
        'Guide (US04)', (tester) async {
      await pumpApp(tester, size: phone);
      final bar = tester.widget<VTabBar>(find.byType(VTabBar));
      expect(bar.items.map((item) => item.label), [
        'Accueil',
        'Direct',
        'Guide',
      ]);
      expect(bar.selectedIndex, 0);
      expect(find.byType(VNavPill), findsNothing);
      for (final hidden in ['Vidéothèque']) {
        expect(find.text(hidden), findsNothing);
      }
      expect(find.bySemanticsLabel('Rechercher'), findsOneWidget);
      expect(find.bySemanticsLabel('Réglages'), findsOneWidget);
      // Libellés stylés : pas le texte souligné de secours de Flutter.
      for (final label in tester.widgetList<RichText>(
        find.descendant(
          of: find.byType(VTabBar),
          matching: find.byType(RichText),
        ),
      )) {
        expect(label.text.style?.decoration, isNot(TextDecoration.underline));
      }

      await tester.tap(
        find.descendant(
          of: find.byType(VTabBar),
          matching: find.text('Direct'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ChannelsScreen), findsOneWidget);
      expect(tester.widget<VTabBar>(find.byType(VTabBar)).selectedIndex, 1);
    });

    testWidgets('mobile : retour depuis Direct revient à l\'Accueil', (
      tester,
    ) async {
      await pumpApp(tester, size: phone);
      await tester.tap(
        find.descendant(
          of: find.byType(VTabBar),
          matching: find.text('Direct'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('mobile : « Tout voir » ouvre Direct sur l\'onglet Favoris', (
      tester,
    ) async {
      await bed.favorites.add(testPlaylist[1].key, at: DateTime.utc(2026));
      await pumpApp(tester, size: phone);
      await tester.ensureVisible(find.text('Tout voir'));
      await tester.tap(find.text('Tout voir'));
      await tester.pumpAndSettle();
      expect(find.byType(ChannelsScreen), findsOneWidget);
      final chips = tester.widget<VChips>(find.byType(VChips));
      expect(chips.labels[chips.selectedIndex], 'Favoris');
    });

    testWidgets('PC : « Tout voir » ouvre les chaînes favorites, « Retour » '
        'revient à l\'Accueil', (tester) async {
      await bed.favorites.add(testPlaylist[1].key, at: DateTime.utc(2026));
      await pumpApp(tester, size: desktop);
      await tester.tap(find.text('Tout voir'));
      await tester.pumpAndSettle();
      expect(find.byType(VChips), findsNothing);
      expect(
        find.descendant(
          of: find.byType(ChannelsScreen),
          matching: find.text('Favoris'),
        ),
        findsOneWidget,
      );
      expect(find.text(testPlaylist[1].name), findsWidgets);

      await tester.tap(find.bySemanticsLabel('Retour'));
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('le lecteur s\'ouvre sans barre d\'onglets', (tester) async {
      bed.history.lastWatched = testPlaylist[0];
      // Téléphone en paysage : le lecteur mobile force ce sens.
      await pumpApp(tester, size: const Size(844, 390));
      expect(find.byType(VTabBar), findsOneWidget);
      await tester.tap(find.text('Canal Nord HD').first);
      // Le lecteur s'ouvre (indicateur de chargement animé : pas de
      // pumpAndSettle).
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(LivePlayerScreen), findsOneWidget);
      expect(find.byType(VTabBar), findsNothing);
    });

    testWidgets('PC : Direct comme sur TV, les catégories puis les chaînes '
        'de la catégorie, « Retour » revient aux catégories', (tester) async {
      await pumpApp(tester, size: desktop);
      await tester.tap(
        find.descendant(
          of: find.byType(VNavPill),
          matching: find.text('Direct'),
        ),
      );
      await tester.pumpAndSettle();
      // Niveau 1 : les catégories, sans liste ni chips.
      for (final label in [
        'Favoris',
        'Toutes les chaînes',
        'Généralistes',
        'Info',
        'Sport',
        'Sans groupe',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.byType(VChips), findsNothing);
      expect(find.text('Atlas Info'), findsNothing);

      // Niveau 2 : les chaînes de la catégorie, sans chips ni recherche.
      await tester.tap(find.text('Info'));
      await tester.pumpAndSettle();
      expect(find.text('Atlas Info'), findsWidgets);
      expect(find.text('Atlas Info Régions'), findsWidgets);
      expect(find.text('Canal Nord HD'), findsNothing);
      expect(find.byType(VChips), findsNothing);
      expect(find.byType(VSearchField), findsNothing);

      await tester.tap(find.bySemanticsLabel('Retour'));
      await tester.pumpAndSettle();
      expect(find.text('Toutes les chaînes'), findsOneWidget);
      expect(find.text('Atlas Info'), findsNothing);
    });

    test('routes de la navigation', () {
      expect(AppRoutes.home, '/home');
      expect(AppRoutes.liveFavorites, '/live?tab=favorites');
    });
  });

  group('Ouverture de la Recherche (US16)', () {
    testWidgets('PC : le bouton Rechercher ouvre l\'écran Recherche, la '
        'pilule ramène à l\'Accueil', (tester) async {
      await pumpApp(tester, size: desktop);
      await tester.tap(find.bySemanticsLabel('Rechercher'));
      await tester.pumpAndSettle();
      expect(find.byType(SearchScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
      // Aucune section choisie, Rechercher en blanc inversé (PC-13).
      expect(
        tester.widget<VNavPill>(find.byType(VNavPill)).selectedIndex,
        isNull,
      );

      await tester.tap(
        find.descendant(
          of: find.byType(VNavPill),
          matching: find.text('Accueil'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(SearchScreen), findsNothing);
    });

    testWidgets('mobile : depuis l\'Accueil, sans barre d\'onglets ; Annuler '
        'revient à l\'Accueil', (tester) async {
      await pumpApp(tester, size: phone);
      await tester.tap(find.bySemanticsLabel('Rechercher'));
      await tester.pumpAndSettle();
      expect(find.byType(SearchScreen), findsOneWidget);
      expect(find.byType(VTabBar), findsNothing);

      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(VTabBar), findsOneWidget);
    });

    testWidgets('mobile : retour (Android) ferme la Recherche', (tester) async {
      await pumpApp(tester, size: phone);
      await tester.tap(find.bySemanticsLabel('Rechercher'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('mobile : Direct garde son propre champ, sans bouton '
        'Rechercher (MO-05)', (tester) async {
      await pumpApp(tester, size: phone);
      await tester.tap(
        find.descendant(
          of: find.byType(VTabBar),
          matching: find.text('Direct'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ChannelsScreen), findsOneWidget);
      expect(find.bySemanticsLabel('Rechercher'), findsNothing);
    });

    testWidgets('sans source : pas de bouton Rechercher sur l\'écran '
        'Bienvenue', (tester) async {
      await pumpApp(tester, size: desktop, sources: const []);
      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(find.bySemanticsLabel('Rechercher'), findsNothing);
    });

    test('route de la Recherche', () {
      expect(AppRoutes.search, '/search');
    });
  });

  group('Réglages et Sources (US15, US11)', () {
    VIconButton settingsButton(WidgetTester tester) => tester.widget(
      find.ancestor(
        of: find.bySemanticsLabel('Réglages'),
        matching: find.byType(VIconButton),
      ),
    );

    Future<void> openSources(WidgetTester tester) async {
      await tester.tap(find.bySemanticsLabel('Réglages'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sources'));
      await tester.pumpAndSettle();
    }

    testWidgets('PC : Réglages, puis Sources ; « Retour » revient aux '
        'Réglages, la pilule à l\'Accueil', (tester) async {
      await pumpApp(tester, size: desktop);
      await tester.tap(find.bySemanticsLabel('Réglages'));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(
        tester.widget<VNavPill>(find.byType(VNavPill)).selectedIndex,
        isNull,
      );
      expect(settingsButton(tester).variant, VIconButtonVariant.primary);
      expect(find.text('1 active'), findsOneWidget);

      await tester.tap(find.text('Sources'));
      await tester.pumpAndSettle();
      expect(find.byType(SourcesScreen), findsOneWidget);
      expect(find.text('Maison'), findsOneWidget);
      // Bouton Réglages toujours en blanc inversé (PC-03).
      expect(settingsButton(tester).variant, VIconButtonVariant.primary);

      await tester.tap(find.bySemanticsLabel('Retour'));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(VNavPill),
          matching: find.text('Accueil'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('mobile : depuis l\'Accueil et Direct ; deux boutons ronds '
        '« Retour » reviennent', (tester) async {
      await pumpApp(tester, size: phone);
      await openSources(tester);
      expect(find.byType(SourcesScreen), findsOneWidget);
      expect(find.byType(VTabBar), findsNothing);
      await tester.tap(find.bySemanticsLabel('Retour'));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Retour'));
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(VTabBar),
          matching: find.text('Direct'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Réglages'));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);
    });

    testWidgets('« Modifier » ouvre le formulaire, Retour revient aux '
        'sources', (tester) async {
      await pumpApp(tester, size: desktop);
      await openSources(tester);
      await tester.tap(find.bySemanticsLabel('Options de Maison'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Modifier'));
      await tester.pumpAndSettle();
      expect(find.byType(EditSourceScreen), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Retour'));
      await tester.pumpAndSettle();
      expect(find.byType(SourcesScreen), findsOneWidget);
    });

    testWidgets('supprimer la dernière source ramène à l\'écran Bienvenue', (
      tester,
    ) async {
      await pumpApp(tester, size: desktop);
      await openSources(tester);
      await tester.tap(find.bySemanticsLabel('Options de Maison'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Supprimer la source'));
      await tester.pumpAndSettle();
      expect(find.byType(WelcomeScreen), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('sans source : Réglages depuis l\'écran Bienvenue (PC-01), '
        'sans le groupe Contenu', (tester) async {
      await pumpApp(tester, size: desktop, sources: const []);
      expect(find.byType(WelcomeScreen), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Réglages'));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(find.text('CONTENU'), findsNothing);
      expect(find.text('Sources'), findsNothing);
    });

    test('routes des Réglages', () {
      expect(AppRoutes.settings, '/settings');
      expect(AppRoutes.crashReports, '/settings/crash-reports');
    });
  });
}
