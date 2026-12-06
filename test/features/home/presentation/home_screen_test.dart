import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_empty_state.dart';
import 'package:dastv/core/design/widgets/v_hero.dart';
import 'package:dastv/core/design/widgets/v_rail.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import 'home_harness.dart';

void main() {
  setUpAll(loadInter);

  late HomeScreenHarness h;

  setUp(() => h = HomeScreenHarness());

  final at = DateTime.utc(2026, 12, 6, 20);

  Future<void> addFavorites(List<int> positions) async {
    for (final position in positions) {
      await h.favorites.add(testPlaylist[position].key, at: at);
    }
  }

  group('Rangée « Chaînes favorites » (US14)', () {
    for (final formFactor in [FormFactor.desktop, FormFactor.mobile]) {
      testWidgets('favoris dans l\'ordre d\'ajout (${formFactor.name})', (
        tester,
      ) async {
        await addFavorites([3, 0, 2]);
        await h.pump(tester, testPlaylist, formFactor: formFactor);
        expect(find.text('Chaînes favorites'), findsOneWidget);
        expect(tileNames(tester), [
          'Découverte HD',
          'Canal Nord HD',
          'Horizon Sport',
        ]);
      });

      testWidgets('« Tout voir » ouvre Direct sur les favoris '
          '(${formFactor.name})', (tester) async {
        await addFavorites([1]);
        await h.pump(tester, testPlaylist, formFactor: formFactor);
        await tester.tap(find.text('Tout voir'));
        await tester.pump();
        expect(h.favoritesRequests, 1);
      });
    }

    testWidgets('une tuile lance sa chaîne et zappe dans les favoris', (
      tester,
    ) async {
      await addFavorites([3, 0, 2]);
      await h.pump(tester, testPlaylist);
      await tester.tap(find.text('Horizon Sport').last);
      await tester.pump();
      await tester.pump();
      expect(h.playerRoutes, hasLength(1));
      final queue = h.player(tester).queue!;
      expect(queue.current.name, 'Horizon Sport');
      expect(queue.channels.map((c) => c.name), [
        'Découverte HD',
        'Canal Nord HD',
        'Horizon Sport',
      ]);
    });

    testWidgets('suit les ajouts de favoris', (tester) async {
      h.history.lastWatched = testPlaylist[1];
      await h.pump(tester, testPlaylist);
      expect(find.byType(VRail), findsNothing);
      await addFavorites([4]);
      await tester.pump();
      await tester.pump();
      expect(tileNames(tester), ['Méridien']);
    });

    testWidgets('PC : flèches au survol quand la rangée déborde', (
      tester,
    ) async {
      await addFavorites([0, 1, 2, 3, 4, 5]);
      // Douze favoris de plus : la rangée dépasse la fenêtre.
      final many = [
        for (var i = 0; i < 12; i++) testChannel(10 + i, 'Canal $i', 'Info'),
      ];
      for (final channel in many) {
        await h.favorites.add(channel.key, at: at);
      }
      await h.pump(tester, [...testPlaylist, ...many]);
      expect(find.bySemanticsLabel('Voir les suivants'), findsNothing);
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(gesture.removePointer);
      await gesture.addPointer(location: Offset.zero);
      await gesture.moveTo(tester.getCenter(find.text('Canal Nord HD').last));
      await tester.pump();
      expect(find.bySemanticsLabel('Voir les suivants'), findsOneWidget);
      expect(find.bySemanticsLabel('Voir les précédents'), findsNothing);
      await tester.tap(find.bySemanticsLabel('Voir les suivants'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Voir les précédents'), findsOneWidget);
    });
  });

  group('Rangée vide masquée (US14)', () {
    testWidgets('sans favori : pas de rangée, le hero reste', (tester) async {
      h.history.lastWatched = testPlaylist[0];
      await h.pump(tester, testPlaylist);
      expect(find.byType(VRail), findsNothing);
      expect(find.text('Chaînes favorites'), findsNothing);
      expect(find.byType(VHero), findsOneWidget);
    });

    testWidgets('favori dont la chaîne a disparu : rangée masquée', (
      tester,
    ) async {
      await h.favorites.add(testChannel(99, 'Disparue', null).key, at: at);
      await h.pump(tester, testPlaylist);
      expect(find.byType(VRail), findsNothing);
    });

    for (final formFactor in [FormFactor.desktop, FormFactor.mobile]) {
      testWidgets('ni hero ni rangée : état vide vers Direct '
          '(${formFactor.name})', (tester) async {
        await h.pump(tester, testPlaylist, formFactor: formFactor);
        expect(find.byType(VEmptyState), findsOneWidget);
        expect(find.text('Votre accueil est encore vide'), findsOneWidget);
        await tester.tap(find.text('Voir les chaînes'));
        await tester.pump();
        expect(h.channelsRequests, 1);
      });
    }
  });

  group('Rangée « Récemment regardées » (US12)', () {
    for (final formFactor in [FormFactor.desktop, FormFactor.mobile]) {
      testWidgets('sous les favoris, la plus récente d\'abord '
          '(${formFactor.name})', (tester) async {
        h.history
          ..lastWatched = testPlaylist[2]
          ..recent = [testPlaylist[2], testPlaylist[4], testPlaylist[1]];
        await addFavorites([0]);
        await h.pump(tester, testPlaylist, formFactor: formFactor);
        expect(railTileNames(tester, 'Récemment regardées'), [
          'Horizon Sport',
          'Méridien',
          'Atlas Info',
        ]);
        final rails = tester
            .widgetList<VRail>(find.byType(VRail))
            .map((rail) => rail.title);
        expect(rails, ['Chaînes favorites', 'Récemment regardées']);
        expect(
          tester.getTopLeft(find.text('Récemment regardées')).dy,
          greaterThan(tester.getTopLeft(find.text('Chaînes favorites')).dy),
        );
      });
    }

    testWidgets('pas de lien « Tout voir »', (tester) async {
      h.history
        ..lastWatched = testPlaylist[1]
        ..recent = [testPlaylist[1]];
      await h.pump(tester, testPlaylist);
      expect(find.text('Récemment regardées'), findsOneWidget);
      expect(find.text('Tout voir'), findsNothing);
    });

    testWidgets('une tuile lance sa chaîne et zappe dans toutes les chaînes, '
        'comme Direct', (tester) async {
      h.history
        ..lastWatched = testPlaylist[3]
        ..recent = [testPlaylist[3], testPlaylist[0], testPlaylist[5]];
      await h.pump(tester, testPlaylist);
      await tester.tap(find.text('Canal Nord HD').last);
      await tester.pump();
      await tester.pump();
      expect(h.playerRoutes, hasLength(1));
      final queue = h.player(tester).queue!;
      expect(queue.current.name, 'Canal Nord HD');
      expect(queue.channels.map((c) => c.name), [
        for (final channel in testPlaylist) channel.name,
      ]);
    });

    for (final formFactor in [FormFactor.desktop, FormFactor.mobile]) {
      testWidgets('sans historique : rangée masquée (${formFactor.name})', (
        tester,
      ) async {
        await addFavorites([0]);
        await h.pump(tester, testPlaylist, formFactor: formFactor);
        expect(find.text('Récemment regardées'), findsNothing);
        expect(find.byType(VRail), findsOneWidget);
      });
    }
  });

  group('Texte agrandi à 200 % (US14, US12)', () {
    for (final formFactor in [FormFactor.desktop, FormFactor.mobile]) {
      for (final brightness in Brightness.values) {
        testWidgets('sans débordement (${formFactor.name}, '
            '${brightness.name})', (tester) async {
          h.history
            ..lastWatched = testPlaylist[3]
            ..recent = [testPlaylist[3], testPlaylist[4], testPlaylist[5]];
          await addFavorites([0, 1, 2]);
          await h.pump(
            tester,
            testPlaylist,
            formFactor: formFactor,
            textScale: 2,
            brightness: brightness,
          );
          expect(tester.takeException(), isNull);
          expect(find.text('Découverte HD'), findsWidgets);
        });
      }
    }
  });
}
