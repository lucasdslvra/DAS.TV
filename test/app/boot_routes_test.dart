import 'package:dastv/app/app.dart';
import 'package:dastv/app/dev_tools_screen.dart';
import 'package:dastv/app/router.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/channels/domain/channel_repository.dart';
import 'package:dastv/features/channels/presentation/channels_providers.dart';
import 'package:dastv/features/channels/presentation/channels_screen.dart';
import 'package:dastv/features/home/presentation/home_screen.dart';
import 'package:dastv/features/sources/presentation/sources_providers.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../features/player/presentation/live_player_fakes.dart';
import '../features/sources/presentation/sources_fakes.dart';
import 'app_harness.dart';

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
  Future<void> pumpApp(
    WidgetTester tester, {
    required bool hasSources,
    FakeSourceRepository? sources,
    List<Override> overrides = const [],
  }) async {
    final router = buildRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      withProviders(
        DastvApp(locale: const Locale('fr'), router: router),
        sources:
            sources ?? FakeSourceRepository(hasSources ? ['Maison'] : const []),
        overrides: [
          ...overrides,
          channelRepositoryProvider.overrideWithValue(_NoChannels()),
          channelLogoImageProvider.overrideWithValue((_) => null),
          historyRepositoryProvider.overrideWithValue(FakeHistory()),
          favoritesRepositoryProvider.overrideWithValue(FakeFavorites()),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  group('Démarrage et routes (US01, US14)', () {
    testWidgets('avec une source : l\'app s\'ouvre sur l\'Accueil (US14)', (
      tester,
    ) async {
      await pumpApp(tester, hasSources: true);
      expect(find.byType(HomeScreen), findsOneWidget);
      // Accueil sans chaîne récente ni favori : « Voir les chaînes ».
      await tester.tap(find.text('Voir les chaînes'));
      await tester.pumpAndSettle();
      expect(find.byType(ChannelsScreen), findsOneWidget);
    });

    for (final hasSources in [true, false]) {
      testWidgets('outils de développement, '
          '${hasSources ? 'avec' : 'sans'} source : pas de redirection', (
        tester,
      ) async {
        await pumpApp(tester, hasSources: hasSources);
        await tester.tap(find.bySemanticsLabel('Outils de développement'));
        await tester.pumpAndSettle();
        expect(find.byType(DevToolsScreen), findsOneWidget);
        expect(find.text('Galerie de composants'), findsOneWidget);
        await tester.tap(find.bySemanticsLabel('Retour'));
        await tester.pumpAndSettle();
        expect(find.byType(DevToolsScreen), findsNothing);
      });
    }

    testWidgets('au lancement, une source de plus de 24 h se rafraîchit en '
        'arrière-plan, sans bloquer l\'Accueil (US11, RG4)', (tester) async {
      final loader = FakeLoader();
      final old = DateTime.now().toUtc().subtract(const Duration(days: 2));
      await pumpApp(
        tester,
        hasSources: true,
        sources: FakeSourceRepository.withSources([
          fakeSource(1, 'Maison', updatedAt: old),
          fakeSource(2, 'Bureau'),
        ]),
        overrides: [
          playlistLoaderProvider.overrideWithValue(loader),
          playlistImporterProvider.overrideWithValue(FakeImporter()),
        ],
      );
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(loader.requests.map((r) => r.$1.path), ['/1.m3u']);
      // Téléchargement encore en cours : l'Accueil reste utilisable.
      await tester.tap(find.text('Voir les chaînes'));
      await tester.pumpAndSettle();
      expect(find.byType(ChannelsScreen), findsOneWidget);
    });

    test('routes d\'ajout et de liste', () {
      expect(AppRoutes.addSource, '/sources/add');
      expect(AppRoutes.live, '/live');
      expect(AppRoutes.sources, '/sources');
      expect(AppRoutes.editSource(3), '/sources/3/edit');
    });
  });
}
