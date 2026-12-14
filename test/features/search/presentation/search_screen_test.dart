import 'dart:async';

import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/widgets/v_channel_row.dart';
import 'package:dastv/core/design/widgets/v_chips.dart';
import 'package:dastv/core/design/widgets/v_empty_state.dart';
import 'package:dastv/core/design/widgets/v_media_card.dart';
import 'package:dastv/core/design/widgets/v_poster.dart';
import 'package:dastv/core/design/widgets/v_search_field.dart';
import 'package:dastv/core/design/widgets/v_tab_bar.dart';
import 'package:dastv/core/design/widgets/v_tv_keyboard.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/channels/presentation/channels_providers.dart';
import 'package:dastv/features/player/presentation/live_player_controller.dart';
import 'package:dastv/features/search/presentation/search_screen.dart';
import 'package:dastv/features/sources/presentation/sources_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import '../../channels/presentation/channels_harness.dart';
import '../../epg/epg_fakes.dart';
import '../../player/presentation/live_player_fakes.dart';
import '../../sources/presentation/sources_fakes.dart';
import '../../vod/vod_fakes.dart';

Channel _channel(
  int source,
  int position,
  String name,
  String sourceName, {
  int? guideId,
}) => Channel(
  sourceId: source,
  streamUrl: 'http://stream.example.test/$source/$position.ts',
  name: name,
  position: position,
  group: 'Info',
  sourceName: sourceName,
  guideId: guideId,
);

/// Deux sources fictives : « Canal Nord » est dans les deux (RG2).
final _maison = [
  _channel(1, 0, 'Canal Nord HD', 'Maison'),
  _channel(1, 1, 'Atlas Info', 'Maison'),
  _channel(1, 2, 'Découverte HD', 'Maison'),
];
final _bureau = [
  _channel(2, 0, 'Canal Nord HD', 'Bureau'),
  _channel(2, 1, 'Horizon Sport', 'Bureau'),
  _channel(2, 2, 'Canal Été', 'Bureau'),
];

/// Écran Recherche monté avec ses doublures.
final class _Harness {
  final bed = ScreenTestBed();
  int cancelRequests = 0;
  int guideRequests = 0;

  /// Fiches de films ouvertes (US06).
  final List<int> openedMovies = [];

  /// Ouvertures du lecteur plein écran ; le compléter le ferme.
  final List<Completer<void>> playerRoutes = [];

  Future<void> pump(
    WidgetTester tester, {
    List<Channel>? channels,
    List<String> sources = const ['Maison', 'Bureau'],
    FormFactor formFactor = FormFactor.mobile,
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
            FakeChannels(channels ?? [..._maison, ..._bureau], bed.favorites),
          ),
          sourceRepositoryProvider.overrideWithValue(
            FakeSourceRepository(sources),
          ),
        ],
        child: verreHarness(
          SearchScreen(
            onCancel: () => cancelRequests++,
            onOpenGuide: () => guideRequests++,
            onOpenMovie: openedMovies.add,
            onOpenSeries: (_) {},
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
    await tester.pump();
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(SearchScreen)));

  LivePlayerState player(WidgetTester tester) =>
      container(tester).read(livePlayerProvider);
}

List<VChannelRow> _rows(WidgetTester tester) =>
    tester.widgetList<VChannelRow>(find.byType(VChannelRow)).toList();

void main() {
  setUpAll(loadInter);

  late _Harness h;
  setUp(() => h = _Harness());

  group('Recherche globale (US16)', () {
    for (final formFactor in [FormFactor.mobile, FormFactor.desktop]) {
      testWidgets('toutes les sources actives, chaque résultat indique sa '
          'source (${formFactor.name})', (tester) async {
        await h.pump(tester, formFactor: formFactor);
        await typeSearch(tester, 'canal');
        expect(
          [for (final row in _rows(tester)) (row.name, row.trailing)],
          [
            ('Canal Nord HD', 'Maison'),
            ('Canal Nord HD', 'Bureau'),
            ('Canal Été', 'Bureau'),
          ],
        );
        expect(find.text('Maison'), findsOneWidget);
        expect(find.text('Bureau'), findsNWidgets(2));
      });
    }

    testWidgets('une seule source active : pas de source affichée', (
      tester,
    ) async {
      await h.pump(tester, channels: _maison, sources: const ['Maison']);
      await typeSearch(tester, 'canal');
      expect(_rows(tester).map((row) => row.name), ['Canal Nord HD']);
      expect(_rows(tester).single.trailing, isNull);
      expect(find.text('Maison'), findsNothing);
    });

    testWidgets('dès le 2e caractère, casse et accents ignorés', (
      tester,
    ) async {
      await h.pump(tester);
      await typeSearch(tester, 'c');
      expect(find.byType(VChannelRow), findsNothing);
      expect(find.byType(VEmptyState), findsNothing);

      await typeSearch(tester, 'DECOU');
      expect(_rows(tester).map((row) => row.name), ['Découverte HD']);

      await typeSearch(tester, 'ete');
      expect(_rows(tester).map((row) => row.name), ['Canal Été']);
    });

    testWidgets('la partie trouvée est mise en évidence', (tester) async {
      await h.pump(tester);
      await typeSearch(tester, 'decou');
      final row = _rows(tester).single;
      expect(row.highlight!.textInside(row.name), 'Décou');
    });

    testWidgets('un résultat lance la chaîne, le zapping parcourt les '
        'résultats', (tester) async {
      await h.pump(tester);
      await typeSearch(tester, 'canal');
      await tester.tap(find.text('Canal Été'));
      await tester.pump();
      await tester.pump();

      expect(h.playerRoutes, hasLength(1));
      final queue = h.player(tester).queue!;
      expect(queue.current.name, 'Canal Été');
      expect(
        [for (final channel in queue.channels) channel.key],
        [_maison[0].key, _bureau[0].key, _bureau[2].key],
      );

      final controller = h.container(tester).read(livePlayerProvider.notifier);
      await controller.next();
      expect(h.player(tester).channel?.key, _maison[0].key);
      await controller.next();
      expect(h.player(tester).channel?.key, _bureau[0].key);

      // Fermer le lecteur l'arrête ; les résultats restent.
      h.playerRoutes.single.complete();
      await tester.pump();
      await tester.pump();
      expect(h.player(tester).channel, isNull);
      expect(_rows(tester), hasLength(3));
    });

    for (final formFactor in [FormFactor.mobile, FormFactor.desktop]) {
      testWidgets('aucun résultat : état vide explicite (${formFactor.name})', (
        tester,
      ) async {
        await h.pump(tester, formFactor: formFactor);
        await typeSearch(tester, 'zzz');
        expect(find.byType(VChannelRow), findsNothing);
        expect(find.byType(VEmptyState), findsOneWidget);
        expect(find.text('Aucun résultat'), findsOneWidget);
        expect(
          find.text('Aucune chaîne ne correspond à « zzz ».'),
          findsOneWidget,
        );
      });

      testWidgets(
        'sans guide : chaînes seulement, sans onglets (${formFactor.name})',
        (tester) async {
          await h.pump(tester, formFactor: formFactor);
          await typeSearch(tester, 'canal');
          expect(find.byType(VChips), findsNothing);
          for (final tab in ['Tout', 'Programmes', 'Films', 'Séries']) {
            expect(find.text(tab), findsNothing);
          }
          expect(find.text('Chaînes'), findsOneWidget);
        },
      );

      testWidgets('texte à 200 % sans débordement (${formFactor.name})', (
        tester,
      ) async {
        await h.pump(tester, formFactor: formFactor, textScale: 2);
        await typeSearch(tester, 'canal');
        expect(find.byType(VChannelRow), findsWidgets);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('PC : grand champ ; mobile : champ compact et Annuler', (
      tester,
    ) async {
      await h.pump(tester, formFactor: FormFactor.desktop);
      expect(
        tester.widget<VSearchField>(find.byType(VSearchField)).size,
        VSearchFieldSize.large,
      );
      expect(find.text('Annuler'), findsNothing);

      await h.pump(tester);
      expect(
        tester.widget<VSearchField>(find.byType(VSearchField)).size,
        VSearchFieldSize.compact,
      );
      expect(find.byType(VTabBar), findsNothing);
      await tester.tap(find.text('Annuler'));
      expect(h.cancelRequests, 1);
    });

    testWidgets('le champ prend le focus à l\'ouverture', (tester) async {
      await h.pump(tester);
      final field = tester.widget<EditableText>(find.byType(EditableText));
      expect(field.focusNode.hasFocus, isTrue);
    });
  });

  group('Programmes (US04)', () {
    /// Canal Nord (Maison) et Découverte ont un guide.
    final guided = [
      _channel(1, 0, 'Canal Nord HD', 'Maison', guideId: 1),
      _channel(1, 1, 'Atlas Info', 'Maison'),
      _channel(1, 2, 'Découverte HD', 'Maison', guideId: 3),
      ..._bureau,
    ];

    void seedGuide() {
      h.bed.epg
        ..channels = guided
        ..programmes[1] = [
          testProgramme('Le Journal du Nord', DateTime(2026, 11, 27, 19, 30)),
          testProgramme(
            'Sommeil, le grand mystère',
            DateTime(2026, 11, 28, 14, 5),
            category: 'Magazine',
          ),
        ]
        ..programmes[3] = [
          testProgramme(
            'Les Sommets du monde',
            DateTime(2026, 11, 27, 19, 30),
            minutes: 64,
          ),
        ];
    }

    Future<void> pump(
      WidgetTester tester, {
      FormFactor formFactor = FormFactor.mobile,
      double textScale = 1,
    }) async {
      seedGuide();
      await h.pump(
        tester,
        channels: guided,
        formFactor: formFactor,
        textScale: textScale,
      );
      await settleGuide(tester);
    }

    Future<void> search(WidgetTester tester, String text) async {
      await typeSearch(tester, text);
      await settleGuide(tester);
    }

    VChannelRow row(WidgetTester tester, String name) =>
        _rows(tester).firstWhere((row) => row.name == name);

    Finder chip(String label) =>
        find.descendant(of: find.byType(VChips), matching: find.text(label));

    testWidgets('TV (TV-13) : clavier à l\'écran, saisie affichée, '
        'résultats en cartes et affiches', (tester) async {
      h.bed.vod.movies = [testMovie(1, 'Sommets', year: 2024)];
      await pump(tester, formFactor: FormFactor.tv);

      // Ni champ éditable ni chips : la saisie passe par le clavier.
      expect(find.byType(VSearchField), findsNothing);
      expect(find.byType(EditableText), findsNothing);
      expect(find.byType(VChips), findsNothing);
      final keyboard = tester.widget<VTvKeyboard>(find.byType(VTvKeyboard));
      expect(keyboard.layout, VTvKeyboardLayout.search);
      expect(
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<VTvKeyboard>(),
        isNotNull,
      );

      Finder key(String label) => find.descendant(
        of: find.byType(VTvKeyboard),
        matching: find.text(label),
      );
      for (final letter in ['s', 'o', 'm']) {
        await tester.tap(key(letter));
        await tester.pump();
      }
      await tester.pump(const Duration(milliseconds: 200));
      await settleGuide(tester);

      expect(find.text('som'), findsOneWidget);
      // ignore: avoid_print
      final cards = tester
          .widgetList<VMediaCard>(find.byType(VMediaCard))
          .map((c) => c.title)
          .toList();
      expect(cards, contains('Les Sommets du monde'));
      expect(cards, contains('Sommeil, le grand mystère'));
      final live = tester
          .widgetList<VMediaCard>(find.byType(VMediaCard))
          .firstWhere((c) => c.title == 'Les Sommets du monde');
      expect(live.badge, isNotNull);
      expect(live.width, VerreMetrics.tvSearchCardWidth);
      expect(find.widgetWithText(VPoster, 'Sommets'), findsWidgets);

      // Effacer vide la saisie et les résultats.
      await tester.tap(key('Effacer'));
      await tester.pump();
      await settleGuide(tester);
      expect(find.text('som'), findsNothing);
      expect(find.byType(VMediaCard), findsNothing);
    });

    for (final formFactor in [FormFactor.mobile, FormFactor.desktop]) {
      testWidgets('chips Tout, Chaînes, Programmes avec un guide '
          '(${formFactor.name})', (tester) async {
        await pump(tester, formFactor: formFactor);
        final chips = tester.widget<VChips>(find.byType(VChips));
        expect(chips.labels, ['Tout', 'Chaînes', 'Programmes']);
        expect(chips.selectedIndex, 0);
        for (final tab in ['Films', 'Séries']) {
          expect(find.text(tab), findsNothing);
        }
      });

      testWidgets('programmes en cours (DIRECT) et à venir, partie trouvée '
          'en évidence (${formFactor.name})', (tester) async {
        await pump(tester, formFactor: formFactor);
        await search(tester, 'som');
        final desktop = formFactor == FormFactor.desktop;

        expect(_rows(tester).map((row) => row.name), [
          'Les Sommets du monde',
          'Sommeil, le grand mystère',
        ]);
        final live = row(tester, 'Les Sommets du monde');
        expect(live.badge, isNotNull);
        expect(find.text('DIRECT'), findsOneWidget);
        expect(live.highlight!.textInside(live.name), 'Som');
        expect(
          live.subtitle,
          desktop
              ? 'Découverte HD · 19:30 – 20:34'
              : 'Découverte HD · jusqu\'à 20:34',
        );
        expect(live.progress, desktop ? closeTo(30 / 64, 0.001) : isNull);

        final upcoming = row(tester, 'Sommeil, le grand mystère');
        expect(upcoming.badge, isNull);
        expect(upcoming.trailing, desktop ? 'Demain 14:05' : 'Demain');
        expect(
          upcoming.subtitle,
          desktop ? 'Canal Nord HD · Magazine' : 'Canal Nord HD · 14:05',
        );
        expect(upcoming.progress, isNull);
      });

      testWidgets('texte à 200 % sans débordement, avec programmes '
          '(${formFactor.name})', (tester) async {
        await pump(tester, formFactor: formFactor, textScale: 2);
        await search(tester, 'nord');
        expect(tester.takeException(), isNull);
        expect(find.byType(VChannelRow), findsWidgets);
      });
    }

    testWidgets('chaînes trouvées avec leur programme en cours', (
      tester,
    ) async {
      await pump(tester, formFactor: FormFactor.desktop);
      await search(tester, 'canal');
      final canal = _rows(tester).firstWhere(
        (row) => row.name == 'Canal Nord HD' && row.trailing == 'Maison',
      );
      expect(canal.subtitle, 'Le Journal du Nord');
      expect(canal.progress, closeTo(0.5, 0.001));
      final ete = row(tester, 'Canal Été');
      expect(ete.subtitle, isNull);
      expect(ete.progress, isNull);
    });

    testWidgets('chips : Tout, puis Chaînes seules, puis Programmes seuls', (
      tester,
    ) async {
      await pump(tester, formFactor: FormFactor.desktop);
      await search(tester, 'nord');
      expect(_rows(tester).map((row) => row.name).toSet(), {
        'Le Journal du Nord',
        'Canal Nord HD',
      });

      await tester.tap(chip('Chaînes'));
      await settleGuide(tester);
      expect(_rows(tester).map((row) => row.name), [
        'Canal Nord HD',
        'Canal Nord HD',
      ]);

      await tester.tap(chip('Programmes'));
      await settleGuide(tester);
      expect(_rows(tester).map((row) => row.name), ['Le Journal du Nord']);
    });

    testWidgets('un programme en cours lance sa chaîne ; un programme à '
        'venir ouvre le guide', (tester) async {
      await pump(tester);
      await search(tester, 'som');
      await tester.tap(
        find.text('Sommeil, le grand mystère', findRichText: true),
      );
      await tester.pump();
      expect(h.guideRequests, 1);
      expect(h.playerRoutes, isEmpty);

      await tester.tap(find.text('Les Sommets du monde', findRichText: true));
      await tester.pump();
      await tester.pump();
      expect(h.playerRoutes, hasLength(1));
      expect(h.player(tester).channel?.name, 'Découverte HD');
    });
  });

  group('Films (US06)', () {
    Finder chip(String label) =>
        find.descendant(of: find.byType(VChips), matching: find.text(label));

    void withMovies() => h.bed.vod.movies = [
      testMovie(1, 'Le Dernier Phare', year: 2024),
      testMovie(2, "L'Été du canal", year: 2019),
      testMovie(3, 'Basse saison', year: 2022),
    ];

    for (final formFactor in [FormFactor.mobile, FormFactor.desktop]) {
      testWidgets('chip Films et section Films sous les chaînes '
          '(${formFactor.name})', (tester) async {
        withMovies();
        await h.pump(tester, formFactor: formFactor);
        await tester.pump();
        final chips = tester.widget<VChips>(find.byType(VChips));
        expect(chips.labels, ['Tout', 'Chaînes', 'Films']);

        await typeSearch(tester, 'CANAL');
        await tester.pump();
        expect(_rows(tester).map((row) => row.name), contains('Canal Été'));
        final posters = tester
            .widgetList<VPoster>(find.byType(VPoster))
            .where((p) => p.title.isNotEmpty);
        expect(posters.map((p) => p.title).toSet(), {"L'Été du canal"});
        if (formFactor == FormFactor.desktop) {
          expect(posters.first.subtitle, 'Film · 2019');
        }
      });
    }

    testWidgets('chip Films : les films seuls ; une affiche ouvre la fiche', (
      tester,
    ) async {
      withMovies();
      await h.pump(tester, formFactor: FormFactor.desktop);
      await tester.pump();
      await tester.tap(chip('Films'));
      await typeSearch(tester, 'phare');
      await tester.pump();
      expect(find.byType(VChannelRow), findsNothing);
      await tester.tap(find.text('Le Dernier Phare').first);
      expect(h.openedMovies, [1]);
    });

    testWidgets('sans film : ni chip ni section Films', (tester) async {
      await h.pump(tester);
      await tester.pump();
      expect(find.byType(VChips), findsNothing);
      await typeSearch(tester, 'canal');
      expect(find.byType(VPoster), findsNothing);
    });
  });
}
