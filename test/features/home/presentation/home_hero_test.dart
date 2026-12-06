import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_feature_card.dart';
import 'package:dastv/core/design/widgets/v_hero.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../core/design/verre_harness.dart';
import 'home_harness.dart';

void main() {
  setUpAll(loadInter);

  late HomeScreenHarness h;

  setUp(() => h = HomeScreenHarness());

  final at = DateTime.utc(2026, 12, 6, 20);

  String? heroTitle(WidgetTester tester) {
    final heroes = tester.widgetList<VHero>(find.byType(VHero));
    return heroes.isEmpty ? null : heroes.single.title;
  }

  group('Hero « En direct » (US14)', () {
    testWidgets('présente la dernière chaîne regardée', (tester) async {
      h.history.lastWatched = testPlaylist[2];
      await h.favorites.add(testPlaylist[0].key, at: at);
      await h.pump(tester, testPlaylist);
      expect(heroTitle(tester), 'Horizon Sport');
      expect(find.text('EN DIRECT'), findsOneWidget);
      // Sur-titre : le groupe de la chaîne, en capitales.
      expect(find.text('SPORT'), findsOneWidget);
    });

    testWidgets('à défaut, le premier favori (le plus ancien)', (tester) async {
      await h.favorites.add(testPlaylist[3].key, at: at);
      await h.favorites.add(testPlaylist[1].key, at: at);
      await h.pump(tester, testPlaylist);
      expect(heroTitle(tester), 'Découverte HD');
    });

    testWidgets('sans l\'un ni l\'autre, il est masqué', (tester) async {
      await h.pump(tester, testPlaylist);
      expect(find.byType(VHero), findsNothing);
    });

    testWidgets('un favori retiré laisse la place au suivant', (tester) async {
      await h.favorites.add(testPlaylist[3].key, at: at);
      await h.favorites.add(testPlaylist[1].key, at: at);
      await h.pump(tester, testPlaylist);
      await h.favorites.remove(testPlaylist[3].key);
      await tester.pump();
      await tester.pump();
      expect(heroTitle(tester), 'Atlas Info');
    });

    testWidgets('« Regarder » lance la chaîne et ouvre le lecteur', (
      tester,
    ) async {
      h.history.lastWatched = testPlaylist[4];
      await h.pump(tester, testPlaylist);
      await tester.tap(find.text('Regarder'));
      await tester.pump();
      await tester.pump();
      expect(h.playerRoutes, hasLength(1));
      final queue = h.player(tester).queue!;
      expect(queue.current.key, testPlaylist[4].key);
      // Chaîne non favorite : on zappe dans toutes les chaînes.
      expect(queue.channels.map((c) => c.name), [
        for (final channel in testPlaylist) channel.name,
      ]);
      expect(h.bed.service.opens, hasLength(1));

      // Fermer le lecteur arrête la lecture.
      h.playerRoutes.single.complete();
      await tester.pump();
      await tester.pump();
      expect(h.player(tester).queue, isNull);
      expect(h.bed.service.stops, greaterThan(0));
    });

    testWidgets('chaîne favorite : « Regarder » zappe dans les favoris', (
      tester,
    ) async {
      await h.favorites.add(testPlaylist[3].key, at: at);
      await h.favorites.add(testPlaylist[1].key, at: at);
      await h.pump(tester, testPlaylist);
      await tester.tap(find.text('Regarder'));
      await tester.pump();
      await tester.pump();
      final queue = h.player(tester).queue!;
      expect(queue.channels.map((c) => c.name), [
        'Découverte HD',
        'Atlas Info',
      ]);
      expect(queue.index, 0);
    });

    testWidgets('cœur du hero : ajoute la chaîne aux favoris', (tester) async {
      h.history.lastWatched = testPlaylist[2];
      await h.pump(tester, testPlaylist);
      await tester.tap(find.bySemanticsLabel('Ajouter aux favoris'));
      await tester.pump();
      await tester.pump();
      expect(h.favorites.keys, [testPlaylist[2].key]);
    });

    testWidgets('mobile : carte vedette, un tap lance la chaîne', (
      tester,
    ) async {
      h.history.lastWatched = testPlaylist[1];
      await h.pump(tester, testPlaylist, formFactor: FormFactor.mobile);
      expect(find.byType(VHero), findsNothing);
      final card = tester.widget<VFeatureCard>(find.byType(VFeatureCard));
      expect(card.title, 'Atlas Info');
      expect(
        find.bySemanticsLabel(RegExp('^Regarder Atlas Info')),
        findsOneWidget,
      );
      await tester.tap(find.byType(VFeatureCard));
      await tester.pump();
      await tester.pump();
      expect(h.playerRoutes, hasLength(1));
      expect(h.player(tester).channel?.key, testPlaylist[1].key);
    });

    testWidgets('mobile : sans chaîne, pas de carte vedette', (tester) async {
      await h.pump(tester, testPlaylist, formFactor: FormFactor.mobile);
      expect(find.byType(VFeatureCard), findsNothing);
    });
  });
}
