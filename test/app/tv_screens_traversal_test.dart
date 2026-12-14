import 'dart:async';

import 'package:dastv/app/app.dart';
import 'package:dastv/app/router.dart';
import 'package:dastv/core/design/widgets/v_button.dart';
import 'package:dastv/features/channels/presentation/channels_providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design/verre_harness.dart';
import '../features/channels/presentation/channels_harness.dart';
import '../features/player/presentation/live_player_fakes.dart';
import '../features/settings/presentation/settings_fakes.dart';
import '../features/sources/presentation/sources_fakes.dart';
import '../features/vod/vod_fakes.dart';
import 'app_harness.dart';

const _arrows = [
  LogicalKeyboardKey.arrowRight,
  LogicalKeyboardKey.arrowDown,
  LogicalKeyboardKey.arrowLeft,
  LogicalKeyboardKey.arrowUp,
];

FocusNode? _focusedLeaf() {
  final primary = FocusManager.instance.primaryFocus;
  return primary is FocusScopeNode ? null : primary;
}

/// Portée de la route courante (la plus profonde déjà focalisée).
FocusScopeNode _routeScope() {
  var scope = FocusManager.instance.rootScope;
  while (scope.focusedChild is FocusScopeNode) {
    scope = scope.focusedChild! as FocusScopeNode;
  }
  return scope;
}

/// Éléments focalisables de l'écran, tels que la croix peut les viser.
Set<FocusNode> _targets(FocusScopeNode scope) => {
  for (final node in scope.traversalDescendants)
    if (node is! FocusScopeNode && node.context != null) node,
};

String _describe(FocusNode node) {
  final semantics = node.context?.findAncestorWidgetOfExactType<Semantics>();
  return '${node.debugLabel ?? node.runtimeType} '
      '(${semantics?.properties.label ?? node.context?.widget.runtimeType})';
}

void main() {
  setUpAll(loadInter);

  late ScreenTestBed bed;
  late SettingsTestBed settings;
  late GoRouter router;

  setUp(() {
    bed = ScreenTestBed();
    settings = SettingsTestBed();
  });

  Future<void> pumpTv(
    WidgetTester tester,
    String location, {
    List<String> sources = const ['Maison'],
  }) async {
    setSurface(tester, const Size(960, 540));
    router = buildRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      withProviders(
        DastvApp(locale: const Locale('fr'), router: router, isTv: true),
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
    if (location != AppRoutes.home) {
      unawaited(router.push(location));
      await tester.pumpAndSettle();
    }
  }

  /// Parcourt l'écran à la croix depuis l'élément focalisé et renvoie les
  /// éléments jamais atteints.
  Future<List<FocusNode>> unreachable(
    WidgetTester tester, {
    int minTargets = 2,
  }) async {
    final scope = _routeScope();
    expect(
      _targets(scope).length,
      greaterThanOrEqualTo(minTargets),
      reason: 'écran sans éléments focalisables',
    );
    final start = _focusedLeaf();
    expect(start, isNotNull, reason: 'aucun élément focalisé à l\'ouverture');
    final seen = <FocusNode>{start!};
    final queue = [start];
    while (queue.isNotEmpty && seen.length < 400) {
      final node = queue.removeLast();
      for (final arrow in _arrows) {
        if (node.context == null || !node.canRequestFocus) break;
        node.requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(arrow);
        await tester.pump(const Duration(milliseconds: 400));
        final reached = _focusedLeaf();
        if (reached != null && _routeScope() == scope && seen.add(reached)) {
          queue.add(reached);
        }
        // Une touche qui change d'écran : on revient sur celui-ci.
        if (_routeScope() != scope) return [];
      }
    }
    return [
      for (final node in _targets(scope))
        if (!seen.contains(node)) node,
    ];
  }

  group('Chaque écran se parcourt entièrement à la croix (T09)', () {
    for (final (name, location) in [
      ('Accueil', AppRoutes.home),
      ('Direct', AppRoutes.live),
      ('Direct, chaînes d\'une catégorie', '/live/channels?filter=all'),
      ('Guide', AppRoutes.guide),
      ('Recherche', AppRoutes.search),
      ('Réglages', AppRoutes.settings),
      ('Sources', AppRoutes.sources),
      ('Ajouter une source', AppRoutes.addSource),
      ('Rapports de plantage', AppRoutes.crashReports),
      ('Modifier une source', '${AppRoutes.sources}/1/edit'),
      ('Films', AppRoutes.movies),
      ('Fiche film', '${AppRoutes.movies}/1'),
      ('Séries', AppRoutes.series),
      ('Fiche série', '${AppRoutes.series}/1'),
    ]) {
      testWidgets(name, (tester) async {
        bed.vod.movies = [
          testMovie(1, 'Le Dernier Phare', year: 2024, category: 'Drames'),
          testMovie(2, 'Basse saison', year: 2022, category: 'Drames'),
        ];
        bed.series.series = [
          testSeries(1, 'Kilomètre 0', category: 'Drames', seasonCount: 1),
        ];
        // TV-10 : sans barre ni Retour, la fiche n'a de sens qu'avec des
        // épisodes.
        bed.series.episodes = {
          1: [testEpisode(11, seriesId: 1, number: 1, title: 'Le départ')],
        };
        await pumpTv(tester, location);
        final missed = await unreachable(tester);
        expect(missed.map(_describe), isEmpty);
      });
    }

    testWidgets('Bienvenue (sans source)', (tester) async {
      await pumpTv(tester, AppRoutes.home, sources: const []);
      // TV-01 (US09) : « Saisir avec la télécommande » seul, focalisé.
      final missed = await unreachable(tester, minTargets: 1);
      expect(missed.map(_describe), isEmpty);
      expect(
        _focusedLeaf()!.context!
            .findAncestorWidgetOfExactType<VButton>()
            ?.label,
        'Saisir avec la télécommande',
      );
    });

    testWidgets('Ajouter une source : saisie à la télécommande (TV-02)', (
      tester,
    ) async {
      await pumpTv(tester, AppRoutes.addSource);
      await tester.tap(find.text('Saisir avec la télécommande'));
      await tester.pumpAndSettle();
      final missed = await unreachable(tester);
      expect(missed.map(_describe), isEmpty);
    });
  });
}
