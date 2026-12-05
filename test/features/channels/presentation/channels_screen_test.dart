import 'dart:async';

import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_channel_row.dart';
import 'package:dastv/core/design/widgets/v_chips.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/channels/domain/channel_repository.dart';
import 'package:dastv/features/channels/presentation/channels_providers.dart';
import 'package:dastv/features/channels/presentation/channels_screen.dart';
import 'package:dastv/features/player/domain/player_service.dart';
import 'package:dastv/features/player/presentation/live_player_controller.dart';
import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import '../../player/presentation/live_player_fakes.dart';

/// Chaînes en mémoire, dans l'ordre de la playlist.
final class _FakeChannels implements ChannelRepository {
  _FakeChannels(this.channels);

  final List<Channel> channels;

  @override
  Stream<List<String?>> watchGroups() {
    final groups = <String?>[];
    for (final channel in channels) {
      if (channel.group != null && !groups.contains(channel.group)) {
        groups.add(channel.group);
      }
    }
    if (channels.any((c) => c.group == null)) groups.add(null);
    return Stream.value(groups);
  }

  @override
  Stream<List<Channel>> watchChannels(ChannelFilter filter) => Stream.value([
    for (final channel in channels)
      if (filter is AllChannels ||
          (filter is GroupChannels && filter.group == channel.group))
        channel,
  ]);

  @override
  Stream<int> watchCount() => Stream.value(channels.length);
}

Channel _channel(int position, String name, String? group) => Channel(
  sourceId: 1,
  streamUrl: 'http://stream.example.test/$position.ts',
  name: name,
  position: position,
  group: group,
);

final _playlist = [
  _channel(0, 'Canal Nord HD', 'Généralistes'),
  _channel(1, 'Atlas Info', 'Info'),
  _channel(2, 'Horizon Sport', 'Sport'),
  _channel(3, 'Découverte HD', 'Généralistes'),
  _channel(4, 'Méridien', null),
  _channel(5, 'Atlas Info Régions', 'Info'),
];

String _n(int value) => NumberFormat.decimalPattern('fr').format(value);

void main() {
  setUpAll(loadInter);

  late int addRequests;
  late ScreenTestBed bed;

  /// Ouvertures du lecteur plein écran ; le compléter le ferme.
  late List<Completer<void>> playerRoutes;

  setUp(() {
    addRequests = 0;
    bed = ScreenTestBed();
    playerRoutes = [];
  });

  Future<void> pumpScreen(
    WidgetTester tester,
    List<Channel> channels, {
    FormFactor formFactor = FormFactor.mobile,
    double textScale = 1,
    Size? size,
  }) async {
    setSurface(
      tester,
      size ??
          (formFactor == FormFactor.mobile
              ? const Size(390, 844)
              : const Size(1280, 900)),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...bed.overrides,
          channelRepositoryProvider.overrideWithValue(_FakeChannels(channels)),
        ],
        child: verreHarness(
          ChannelsScreen(
            onAddSource: () => addRequests++,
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
    await tester.pump();
  }

  List<String> chipLabels(WidgetTester tester) =>
      tester.widget<VChips>(find.byType(VChips)).labels;

  List<String> rowNames(WidgetTester tester) => [
    for (final row in tester.widgetList<VChannelRow>(find.byType(VChannelRow)))
      row.name,
  ];

  group('Chaînes groupées par group-title (US01)', () {
    testWidgets('« Toutes » puis les groupes, « Sans groupe » en dernier', (
      tester,
    ) async {
      await pumpScreen(tester, _playlist);
      expect(chipLabels(tester), [
        'Toutes',
        'Généralistes',
        'Info',
        'Sport',
        'Sans groupe',
      ]);
      expect(rowNames(tester), [for (final c in _playlist) c.name]);
    });

    testWidgets('un chip affiche les chaînes de son groupe', (tester) async {
      await pumpScreen(tester, _playlist);
      await tester.tap(find.text('Info'));
      await tester.pump();
      await tester.pump();
      expect(rowNames(tester), ['Atlas Info', 'Atlas Info Régions']);

      await tester.ensureVisible(find.text('Sans groupe'));
      await tester.tap(find.text('Sans groupe'));
      await tester.pump();
      await tester.pump();
      expect(rowNames(tester), ['Méridien']);

      await tester.ensureVisible(find.text('Toutes'));
      await tester.tap(find.text('Toutes'));
      await tester.pump();
      await tester.pump();
      expect(rowNames(tester), hasLength(6));
    });

    testWidgets('10 000 chaînes : rendu paresseux', (tester) async {
      await pumpScreen(tester, [
        for (var i = 0; i < 10000; i++)
          _channel(i, 'Canal Nord $i', 'Groupe ${i % 8}'),
      ]);
      final rendered = find.byType(VChannelRow).evaluate().length;
      expect(rendered, lessThan(40));
      await tester.fling(find.byType(ListView), const Offset(0, -20000), 5000);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(VChannelRow).evaluate().length, lessThan(40));
    });
  });

  group('Mise en page (maquettes PC-05 et MO-05)', () {
    testWidgets('mobile : grand titre, ajout de source', (tester) async {
      await pumpScreen(tester, _playlist);
      expect(find.text('Direct'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Ajouter une source'));
      expect(addRequests, 1);
      expect(
        tester.widget<VChannelRow>(find.byType(VChannelRow).first).card,
        isFalse,
      );
    });

    testWidgets('PC : nombre de chaînes, lignes en carte', (tester) async {
      await pumpScreen(tester, [
        for (var i = 0; i < 1284; i++) _channel(i, 'Canal Nord $i', 'Info'),
      ], formFactor: FormFactor.desktop);
      expect(find.text('${_n(1284)} chaînes'), findsOneWidget);
      expect(
        tester.widget<VChannelRow>(find.byType(VChannelRow).first).card,
        isTrue,
      );
    });

    testWidgets('aucune chaîne : message et ajout de source', (tester) async {
      await pumpScreen(tester, const []);
      expect(find.text('Aucune chaîne pour l\'instant.'), findsOneWidget);
      await tester.tap(find.text('Ajouter une source'));
      expect(addRequests, 1);
    });

    for (final formFactor in [FormFactor.mobile, FormFactor.desktop]) {
      testWidgets('texte à 200 % sans débordement (${formFactor.name})', (
        tester,
      ) async {
        await pumpScreen(
          tester,
          _playlist,
          formFactor: formFactor,
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Lancer une chaîne (US02)', () {
    LivePlayerState player(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.byType(ChannelsScreen)))
            .read(livePlayerProvider);

    Future<void> closePlayer(WidgetTester tester) async {
      playerRoutes.last.complete();
      await tester.pump();
      await tester.pump();
    }

    testWidgets('mobile : un tap ouvre le lecteur sur la chaîne', (
      tester,
    ) async {
      await pumpScreen(tester, _playlist);
      await tester.tap(find.text('Horizon Sport'));
      await tester.pump();
      expect(playerRoutes, hasLength(1));
      expect(player(tester).channel!.name, 'Horizon Sport');
      expect(bed.service.opens.single.url.toString(), _playlist[2].streamUrl);
    });

    testWidgets('mobile : zapping dans la liste affichée (groupe)', (
      tester,
    ) async {
      await pumpScreen(tester, _playlist);
      await tester.tap(find.text('Info'));
      await tester.pump();
      await tester.pump();
      await tester.tap(find.text('Atlas Info'));
      await tester.pump();
      expect(player(tester).queue!.channels.map((c) => c.name), [
        'Atlas Info',
        'Atlas Info Régions',
      ]);
    });

    testWidgets('mobile : fermer le lecteur arrête la lecture', (tester) async {
      await pumpScreen(tester, _playlist);
      await tester.tap(find.text('Canal Nord HD'));
      await tester.pump();
      await closePlayer(tester);
      expect(player(tester).channel, isNull);
      expect(bed.service.stops, 1);
    });

    testWidgets('la chaîne en lecture est mise en avant', (tester) async {
      await pumpScreen(tester, _playlist);
      await tester.tap(find.text('Découverte HD'));
      await tester.pump();
      final playing = [
        for (final row in tester.widgetList<VChannelRow>(
          find.byType(VChannelRow),
        ))
          if (row.playing) row.name,
      ];
      expect(playing, ['Découverte HD']);
    });

    testWidgets('PC : un clic lance la chaîne dans l\'aperçu', (tester) async {
      await pumpScreen(tester, _playlist, formFactor: FormFactor.desktop);
      expect(
        find.text('Choisissez une chaîne pour la regarder ici.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Atlas Info'));
      await tester.pump(kDoubleTapTimeout);
      await tester.pump();
      expect(playerRoutes, isEmpty);
      expect(player(tester).channel!.name, 'Atlas Info');
      // Aperçu : badge EN DIRECT, nom, bouton « Plein écran ».
      expect(find.text('EN DIRECT'), findsOneWidget);
      expect(find.text('Atlas Info'), findsNWidgets(2));
      expect(find.text('Plein écran'), findsOneWidget);
    });

    testWidgets('PC : « Plein écran » ouvre le lecteur, la lecture continue '
        'au retour', (tester) async {
      await pumpScreen(tester, _playlist, formFactor: FormFactor.desktop);
      await tester.tap(find.text('Atlas Info'));
      await tester.pump(kDoubleTapTimeout);
      await tester.tap(find.text('Plein écran'));
      await tester.pump();
      expect(playerRoutes, hasLength(1));
      await closePlayer(tester);
      expect(player(tester).channel!.name, 'Atlas Info');
      expect(bed.service.stops, 0);
      expect(bed.service.opens, hasLength(1));
    });

    testWidgets('PC : double-clic sur une ligne = plein écran', (tester) async {
      await pumpScreen(tester, _playlist, formFactor: FormFactor.desktop);
      await tester.tap(find.text('Horizon Sport'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.text('Horizon Sport'));
      await tester.pump();
      expect(playerRoutes, hasLength(1));
      expect(player(tester).channel!.name, 'Horizon Sport');
      await tester.pump(kDoubleTapTimeout);
    });

    testWidgets('PC : Entrée sur une ligne = plein écran, Espace = aperçu', (
      tester,
    ) async {
      await pumpScreen(tester, _playlist, formFactor: FormFactor.desktop);
      // Focus clavier sur la première ligne.
      for (var i = 0; i < 20; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        final focused = FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<VChannelRow>();
        if (focused?.name == 'Canal Nord HD') break;
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(player(tester).channel!.name, 'Canal Nord HD');
      expect(playerRoutes, isEmpty);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(playerRoutes, hasLength(1));
    });

    testWidgets('PC étroit, sans aperçu : un clic ouvre le plein écran, '
        'fermer arrête', (tester) async {
      await pumpScreen(
        tester,
        _playlist,
        formFactor: FormFactor.desktop,
        size: const Size(960, 800),
      );
      expect(
        find.text('Choisissez une chaîne pour la regarder ici.'),
        findsNothing,
      );
      await tester.tap(find.text('Atlas Info'));
      await tester.pump();
      expect(playerRoutes, hasLength(1));
      await closePlayer(tester);
      expect(player(tester).channel, isNull);
    });

    testWidgets('PC : échec affiché dans l\'aperçu avec « Réessayer »', (
      tester,
    ) async {
      await pumpScreen(tester, _playlist, formFactor: FormFactor.desktop);
      await tester.tap(find.text('Atlas Info'));
      await tester.pump(kDoubleTapTimeout);
      bed.service.emit(
        const PlaybackState(
          status: PlaybackStatus.failed,
          failure: PlayerFailure(PlayerFailureKind.network),
        ),
      );
      await tester.pump();
      expect(
        find.text('Connexion perdue. Vérifiez votre réseau ou réessayez.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Réessayer'));
      await tester.pump();
      expect(bed.service.opens, hasLength(2));
    });

    testWidgets('PC : aperçu à 200 % sans débordement', (tester) async {
      await pumpScreen(
        tester,
        _playlist,
        formFactor: FormFactor.desktop,
        textScale: 2,
      );
      await tester.tap(find.text('Atlas Info').first);
      await tester.pump(kDoubleTapTimeout);
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });
}
