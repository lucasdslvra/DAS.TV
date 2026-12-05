import 'package:dastv/app/app.dart';
import 'package:dastv/app/router.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/channels/domain/channel_repository.dart';
import 'package:dastv/features/channels/presentation/channels_providers.dart';
import 'package:dastv/features/channels/presentation/channels_screen.dart';
import 'package:dastv/features/sources/presentation/add_source_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../features/sources/presentation/sources_fakes.dart';
import 'app_harness.dart';

final class _NoChannels implements ChannelRepository {
  @override
  Stream<List<String?>> watchGroups() => Stream.value(const []);

  @override
  Stream<List<Channel>> watchChannels(ChannelFilter filter) =>
      Stream.value(const []);

  @override
  Stream<int> watchCount() => Stream.value(0);
}

void main() {
  Future<void> pumpApp(WidgetTester tester, {required bool hasSources}) async {
    final router = buildRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      withProviders(
        DastvApp(locale: const Locale('fr'), router: router),
        sources: FakeSourceRepository(hasSources ? ['Maison'] : const []),
        overrides: [
          channelRepositoryProvider.overrideWithValue(_NoChannels()),
          channelLogoImageProvider.overrideWithValue((_) => null),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  group('Écran provisoire et routes (US01)', () {
    testWidgets('sans source : « Ajouter une source » ouvre le formulaire', (
      tester,
    ) async {
      await pumpApp(tester, hasSources: false);
      expect(find.text('Voir les chaînes'), findsNothing);
      await tester.tap(find.text('Ajouter une source'));
      await tester.pumpAndSettle();
      expect(find.byType(AddSourceScreen), findsOneWidget);
    });

    testWidgets('avec une source : « Voir les chaînes » ouvre Direct', (
      tester,
    ) async {
      await pumpApp(tester, hasSources: true);
      await tester.tap(find.text('Voir les chaînes'));
      await tester.pumpAndSettle();
      expect(find.byType(ChannelsScreen), findsOneWidget);
    });

    test('routes d\'ajout et de liste', () {
      expect(AppRoutes.addSource, '/sources/add');
      expect(AppRoutes.live, '/live');
    });
  });
}
