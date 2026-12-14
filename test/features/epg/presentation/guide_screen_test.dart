import 'dart:async';

import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_chips.dart';
import 'package:dastv/core/design/widgets/v_empty_state.dart';
import 'package:dastv/core/design/widgets/v_epg_grid.dart';
import 'package:dastv/features/channels/presentation/channels_providers.dart';
import 'package:dastv/features/epg/presentation/guide_screen.dart';
import 'package:dastv/features/player/presentation/live_player_controller.dart';
import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import '../../channels/presentation/channels_harness.dart' show FakeChannels;
import '../../player/presentation/live_player_fakes.dart';
import '../epg_fakes.dart';

/// Canal Nord et Découverte ont un guide ; Atlas Info n'a pas de
/// correspondance (RG3).
final _channels = [
  testChannel(0, 'Canal Nord', group: 'Généralistes', guideId: 1),
  testChannel(1, 'Atlas Info'),
  testChannel(2, 'Découverte', group: 'Généralistes', guideId: 3),
];

/// Écran Guide monté avec ses doublures.
final class _Harness {
  final bed = ScreenTestBed();
  int sourcesRequests = 0;
  final List<Completer<void>> playerRoutes = [];

  void seedGuide() {
    bed.epg
      ..channels = _channels
      ..programmes[1] = [
        testProgramme('Le Journal du soir', DateTime(2026, 11, 27, 19, 30)),
        testProgramme(
          'Le grand débat',
          DateTime(2026, 11, 27, 20, 30),
          minutes: 90,
          category: 'Débat',
          description: 'Quatre invités, une question.',
        ),
        testProgramme('Film de demain', DateTime(2026, 11, 28, 20)),
      ]
      ..programmes[3] = [
        testProgramme('Les Sommets du monde', DateTime(2026, 11, 27, 19)),
      ];
  }

  Future<void> pump(
    WidgetTester tester, {
    FormFactor formFactor = FormFactor.desktop,
    double textScale = 1,
  }) async {
    setSurface(
      tester,
      formFactor == FormFactor.mobile
          ? const Size(390, 844)
          : const Size(1440, 900),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...bed.overrides,
          channelRepositoryProvider.overrideWithValue(
            FakeChannels(_channels, bed.favorites),
          ),
        ],
        child: verreHarness(
          GuideScreen(
            onManageSources: () => sourcesRequests++,
            onOpenPlayer: () {
              final route = Completer<void>();
              playerRoutes.add(route);
              return route.future;
            },
          ),
          formFactor: formFactor,
          textScale: textScale,
          center: false,
        ),
      ),
    );
    await settleGuide(tester);
  }

  LivePlayerState player(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(GuideScreen)))
          .read(livePlayerProvider);
}

void main() {
  setUpAll(loadInter);

  late _Harness h;
  setUp(() => h = _Harness());

  group('Guide PC (PC-06)', () {
    testWidgets('jours de la veille à J+2, ouverture sur aujourd\'hui', (
      tester,
    ) async {
      h.seedGuide();
      await h.pump(tester);
      final days = tester.widget<VSegmented>(find.byType(VSegmented));
      expect(days.labels, ['Hier', 'Aujourd\'hui', 'Demain', 'Dim. 29']);
      expect(days.selectedIndex, 1);
      expect(find.text('Le Journal du soir'), findsOneWidget);
      expect(find.text('Le grand débat'), findsOneWidget);
      expect(find.text('Les Sommets du monde'), findsOneWidget);
      expect(find.text('Film de demain'), findsNothing);
    });

    testWidgets('programme passé, en cours, à venir ; chaîne sans guide '
        'signalée', (tester) async {
      h.seedGuide();
      await h.pump(tester);
      final cells = {
        for (final row in tester.widgetList<VEpgRow>(find.byType(VEpgRow)))
          for (final cell in row.cells) cell.title: cell.state,
      };
      expect(cells, {
        'Le Journal du soir': VEpgCellState.now,
        'Le grand débat': VEpgCellState.upcoming,
        'Les Sommets du monde': VEpgCellState.past,
      });
      expect(find.text('Aucune information de programme'), findsOneWidget);
    });

    testWidgets('« Demain » puis « Maintenant » ramène sur aujourd\'hui', (
      tester,
    ) async {
      h.seedGuide();
      await h.pump(tester);
      await tester.tap(find.text('Demain'));
      await settleGuide(tester);
      expect(find.text('Film de demain'), findsOneWidget);
      expect(find.text('Le Journal du soir'), findsNothing);

      await tester.tap(find.text('Maintenant'));
      await settleGuide(tester);
      expect(
        tester.widget<VSegmented>(find.byType(VSegmented)).selectedIndex,
        1,
      );
      expect(find.text('Le Journal du soir'), findsOneWidget);
    });

    testWidgets('un clic montre le programme, « Regarder » lance la '
        'chaîne', (tester) async {
      h.seedGuide();
      await h.pump(tester);
      await tester.tap(find.text('Le grand débat'));
      await tester.pump(kDoubleTapTimeout);
      await settleGuide(tester);
      expect(find.byType(VEpgDetails), findsOneWidget);
      expect(find.text('Canal Nord · 20:30 – 22:00 · Débat'), findsOneWidget);
      expect(find.text('Quatre invités, une question.'), findsOneWidget);
      expect(h.playerRoutes, isEmpty);

      await tester.tap(find.text('Regarder'));
      await tester.pump();
      expect(h.playerRoutes, hasLength(1));
      expect(h.player(tester).channel?.name, 'Canal Nord');
    });

    testWidgets('chips de groupe : la grille suit le filtre', (tester) async {
      h.seedGuide();
      await h.pump(tester);
      await tester.tap(find.text('Info'));
      await settleGuide(tester);
      expect(find.byType(VEpgRow), findsOneWidget);
      expect(find.text('Aucune information de programme'), findsOneWidget);
    });
  });

  group('Guide mobile (MO-06)', () {
    testWidgets('jours en chips, un tap lance la chaîne', (tester) async {
      h.seedGuide();
      await h.pump(tester, formFactor: FormFactor.mobile);
      final days = tester.widget<VChips>(find.byType(VChips));
      expect(days.labels, ['Hier', 'Aujourd\'hui', 'Demain', 'Dim. 29']);
      expect(days.selectedIndex, 1);
      expect(find.text('Maintenant'), findsOneWidget);

      await tester.tap(find.text('Le Journal du soir'));
      await tester.pump(kDoubleTapTimeout);
      await tester.pump();
      expect(h.playerRoutes, hasLength(1));
      expect(h.player(tester).channel?.name, 'Canal Nord');
    });
  });

  for (final formFactor in [FormFactor.mobile, FormFactor.desktop]) {
    testWidgets('aucun guide : écran vide qui renvoie vers Sources '
        '(${formFactor.name})', (tester) async {
      h.bed.epg.channels = _channels;
      await h.pump(tester, formFactor: formFactor);
      expect(find.byType(VEmptyState), findsOneWidget);
      expect(find.text('Aucun guide des programmes'), findsOneWidget);
      expect(find.byType(VEpgGrid), findsNothing);
      expect(find.text('Maintenant'), findsNothing);
      await tester.tap(find.text('Gérer les sources'));
      expect(h.sourcesRequests, 1);
    });

    testWidgets('aucun guide : « Activer le guide par défaut » (ADR 0026), '
        'puis son état en note (${formFactor.name})', (tester) async {
      h.bed.epg.channels = _channels;
      await h.pump(tester, formFactor: formFactor, textScale: 2);
      expect(tester.takeException(), isNull);
      // À 200 %, le bouton peut être sous le pli de l'écran vide.
      await tester.ensureVisible(find.text('Activer le guide par défaut'));
      await tester.pump();
      await tester.tap(find.text('Activer le guide par défaut'));
      await tester.pump();
      await tester.pump();
      expect(h.bed.defaultGuide.status.enabled, isTrue);
      expect(h.bed.epgImporter.defaults, hasLength(1));
      expect(find.text('Activer le guide par défaut'), findsNothing);
      expect(find.textContaining('Mise à jour…'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('texte à 200 % sans débordement (${formFactor.name})', (
      tester,
    ) async {
      h.seedGuide();
      await h.pump(tester, formFactor: formFactor, textScale: 2);
      expect(tester.takeException(), isNull);
      expect(find.byType(VEpgGrid), findsOneWidget);
    });
  }
}
