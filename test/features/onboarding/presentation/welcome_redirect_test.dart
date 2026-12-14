import 'dart:typed_data';

import 'package:dastv/app/app.dart';
import 'package:dastv/app/router.dart';
import 'package:dastv/core/design/widgets/v_toast.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/channels/domain/channel_repository.dart';
import 'package:dastv/features/channels/presentation/channels_providers.dart';
import 'package:dastv/features/channels/presentation/channels_screen.dart';
import 'package:dastv/features/home/presentation/home_screen.dart';
import 'package:dastv/features/onboarding/presentation/welcome_screen.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:dastv/features/sources/presentation/add_source_controller.dart';
import 'package:dastv/features/sources/presentation/add_source_screen.dart';
import 'package:dastv/features/sources/presentation/sources_providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_harness.dart';
import '../../../core/design/verre_harness.dart';
import '../../player/presentation/live_player_fakes.dart';
import '../../sources/presentation/sources_fakes.dart';

const _url = 'http://playlist.example.test/liste.m3u';

final class _NoChannels implements ChannelRepository {
  @override
  Stream<List<String?>> watchGroups() => Stream.value(const []);

  @override
  Stream<List<ChannelGroupCount>> watchGroupCounts() => Stream.value(const []);

  @override
  Stream<List<Channel>> watchChannels(ChannelFilter filter) =>
      Stream.value(const []);

  @override
  Stream<int> watchCount() => Stream.value(0);
}

void main() {
  setUpAll(loadInter);

  late FakeSourceRepository sources;
  late FakeLoader loader;
  late FakeImporter importer;

  setUp(() {
    loader = FakeLoader();
    importer = FakeImporter();
  });
  tearDown(hideVToast);

  const desktop = Size(1440, 900);
  const phone = Size(390, 844);

  Future<GoRouter> pumpApp(
    WidgetTester tester, {
    List<String> names = const [],
    Size size = desktop,
  }) async {
    setSurface(tester, size);
    sources = FakeSourceRepository(names);
    final router = buildRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      withProviders(
        DastvApp(locale: const Locale('fr'), router: router),
        sources: sources,
        overrides: [
          playlistLoaderProvider.overrideWithValue(loader),
          playlistImporterProvider.overrideWithValue(importer),
          playlistFilePickerProvider.overrideWithValue(() async => null),
          ...ScreenTestBed().overrides,
          channelRepositoryProvider.overrideWithValue(_NoChannels()),
        ],
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  group('Sans source : écran Bienvenue (US13)', () {
    for (final (name, size) in [('PC', desktop), ('mobile', phone)]) {
      testWidgets('au lancement ($name)', (tester) async {
        await pumpApp(tester, size: size);
        expect(find.byType(WelcomeScreen), findsOneWidget);
        expect(find.byType(HomeScreen), findsNothing);
      });
    }

    for (final route in [
      AppRoutes.home,
      AppRoutes.live,
      AppRoutes.liveFavorites,
      AppRoutes.livePlayer,
    ]) {
      testWidgets('$route ramène à l\'écran Bienvenue', (tester) async {
        final router = await pumpApp(tester);
        router.go(route);
        await tester.pumpAndSettle();
        expect(find.byType(WelcomeScreen), findsOneWidget);
      });
    }

    testWidgets('« Fichier local » ouvre le formulaire sur le fichier, '
        '« Annuler » revient à l\'écran Bienvenue', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('Fichier local'));
      await tester.pumpAndSettle();
      final form = tester.widget<AddSourceScreen>(find.byType(AddSourceScreen));
      expect(form.initialMode, AddSourceMode.file);
      expect(find.text('Choisir un fichier'), findsOneWidget);
      expect(find.text('URL de la playlist'), findsNothing);

      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(find.byType(WelcomeScreen), findsOneWidget);
    });

    testWidgets('mobile : « Coller une URL M3U » ouvre le formulaire sur '
        'l\'URL', (tester) async {
      await pumpApp(tester, size: phone);
      await tester.tap(find.text('Coller une URL M3U'));
      await tester.pumpAndSettle();
      final form = tester.widget<AddSourceScreen>(find.byType(AddSourceScreen));
      expect(form.initialMode, AddSourceMode.url);
      expect(find.text('URL de la playlist'), findsOneWidget);
    });
  });

  group('Après import : Accueil (US13)', () {
    testWidgets('la première source ouvre l\'Accueil, l\'écran Bienvenue '
        'ne revient plus', (tester) async {
      final router = await pumpApp(tester);
      await tester.tap(find.text('Playlist M3U'));
      await tester.pumpAndSettle();

      final urlField = find.descendant(
        of: find
            .ancestor(
              of: find.text('URL de la playlist'),
              matching: find.byType(Column),
            )
            .first,
        matching: find.byType(TextField),
      );
      await tester.enterText(urlField, _url);
      await tester.ensureVisible(find.text('Ajouter'));
      await tester.tap(find.text('Ajouter'));
      await tester.pump();
      loader.last!.completer.complete(Uint8List(0));
      await tester.pump();
      await tester.pump();

      // La base voit la source avant la fin de l'import : le formulaire
      // reste affiché jusqu'au bout.
      sources.replaceAll(['playlist.example.test']);
      await tester.pump();
      await tester.pump();
      expect(find.byType(AddSourceScreen), findsOneWidget);

      importer.pending!.complete(
        const ImportReport(
          sourceId: 1,
          channelCount: 3,
          ignoredCount: 0,
          duplicateCount: 0,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(WelcomeScreen), findsNothing);

      for (final route in [AppRoutes.welcome, AppRoutes.boot]) {
        router.go(route);
        await tester.pumpAndSettle();
        expect(find.byType(HomeScreen), findsOneWidget, reason: route);
        expect(find.byType(WelcomeScreen), findsNothing, reason: route);
      }
      // Fin du toast de résumé de l'import.
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('une source apparue pendant que l\'écran Bienvenue est '
        'affiché ouvre l\'Accueil', (tester) async {
      await pumpApp(tester);
      expect(find.byType(WelcomeScreen), findsOneWidget);
      sources.replaceAll(['Maison']);
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    });
  });

  group('Toutes les sources supprimées : écran Bienvenue (US13)', () {
    testWidgets('depuis l\'Accueil', (tester) async {
      await pumpApp(tester, names: ['Maison', 'Bureau']);
      expect(find.byType(HomeScreen), findsOneWidget);

      sources.replaceAll(['Maison']);
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget, reason: 'il en reste');

      sources.replaceAll(const []);
      await tester.pumpAndSettle();
      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
    });

    testWidgets('depuis Direct (mobile)', (tester) async {
      final router = await pumpApp(tester, names: ['Maison'], size: phone);
      router.go(AppRoutes.live);
      await tester.pumpAndSettle();
      expect(find.byType(ChannelsScreen), findsOneWidget);

      sources.replaceAll(const []);
      await tester.pumpAndSettle();
      expect(find.byType(WelcomeScreen), findsOneWidget);
    });
  });

  group('redirectForSources (US13)', () {
    test('en attente de la base : aucune redirection', () {
      for (final path in ['/', '/home', '/welcome', '/live']) {
        expect(redirectForSources(path, hasSources: null), isNull);
      }
    });

    test('sans source : Bienvenue, sauf ajout, Réglages et outils', () {
      for (final path in ['/', '/home', '/live', '/live/play', '/sources']) {
        expect(
          redirectForSources(path, hasSources: false),
          AppRoutes.welcome,
          reason: path,
        );
      }
      for (final path in [
        '/welcome',
        '/welcome/add',
        '/sources/add',
        '/settings',
        '/settings/crash-reports',
        '/dev',
        '/dev/gallery',
      ]) {
        expect(redirectForSources(path, hasSources: false), isNull);
      }
    });

    test('avec une source : / et Bienvenue ouvrent l\'Accueil', () {
      expect(redirectForSources('/', hasSources: true), AppRoutes.home);
      expect(redirectForSources('/welcome', hasSources: true), AppRoutes.home);
      for (final path in ['/home', '/live', '/welcome/add', '/sources/add']) {
        expect(redirectForSources(path, hasSources: true), isNull);
      }
    });
  });
}
