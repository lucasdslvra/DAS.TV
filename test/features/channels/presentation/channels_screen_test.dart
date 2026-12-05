import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_channel_row.dart';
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
import 'channels_harness.dart';

String _n(int value) => NumberFormat.decimalPattern('fr').format(value);

void main() {
  setUpAll(loadInter);

  late ChannelsScreenHarness h;

  setUp(() => h = ChannelsScreenHarness());

  group('Chaînes groupées par group-title (US01)', () {
    testWidgets('« Toutes » puis les groupes, « Sans groupe » en dernier', (
      tester,
    ) async {
      await h.pump(tester, testPlaylist);
      expect(chipLabels(tester), [
        'Favoris',
        'Toutes',
        'Généralistes',
        'Info',
        'Sport',
        'Sans groupe',
      ]);
      expect(rowNames(tester), [for (final c in testPlaylist) c.name]);
    });

    testWidgets('un chip affiche les chaînes de son groupe', (tester) async {
      await h.pump(tester, testPlaylist);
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
      await h.pump(tester, [
        for (var i = 0; i < 10000; i++)
          testChannel(i, 'Canal Nord $i', 'Groupe ${i % 8}'),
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
      await h.pump(tester, testPlaylist);
      expect(find.text('Direct'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Ajouter une source'));
      expect(h.addRequests, 1);
      expect(
        tester.widget<VChannelRow>(find.byType(VChannelRow).first).card,
        isFalse,
      );
    });

    testWidgets('PC : nombre de chaînes, lignes en carte', (tester) async {
      await h.pump(tester, [
        for (var i = 0; i < 1284; i++) testChannel(i, 'Canal Nord $i', 'Info'),
      ], formFactor: FormFactor.desktop);
      expect(find.text('${_n(1284)} chaînes'), findsOneWidget);
      expect(
        tester.widget<VChannelRow>(find.byType(VChannelRow).first).card,
        isTrue,
      );
    });

    testWidgets('aucune chaîne : message et ajout de source', (tester) async {
      await h.pump(tester, const []);
      expect(find.text('Aucune chaîne pour l\'instant.'), findsOneWidget);
      await tester.tap(find.text('Ajouter une source'));
      expect(h.addRequests, 1);
    });

    for (final formFactor in [FormFactor.mobile, FormFactor.desktop]) {
      testWidgets('texte à 200 % sans débordement (${formFactor.name})', (
        tester,
      ) async {
        await h.pump(
          tester,
          testPlaylist,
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
      h.playerRoutes.last.complete();
      await tester.pump();
      await tester.pump();
    }

    testWidgets('mobile : un tap ouvre le lecteur sur la chaîne', (
      tester,
    ) async {
      await h.pump(tester, testPlaylist);
      await tester.tap(find.text('Horizon Sport'));
      await tester.pump();
      expect(h.playerRoutes, hasLength(1));
      expect(player(tester).channel!.name, 'Horizon Sport');
      expect(
        h.bed.service.opens.single.url.toString(),
        testPlaylist[2].streamUrl,
      );
    });

    testWidgets('mobile : zapping dans la liste affichée (groupe)', (
      tester,
    ) async {
      await h.pump(tester, testPlaylist);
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
      await h.pump(tester, testPlaylist);
      await tester.tap(find.text('Canal Nord HD'));
      await tester.pump();
      await closePlayer(tester);
      expect(player(tester).channel, isNull);
      expect(h.bed.service.stops, 1);
    });

    testWidgets('la chaîne en lecture est mise en avant', (tester) async {
      await h.pump(tester, testPlaylist);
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
      await h.pump(tester, testPlaylist, formFactor: FormFactor.desktop);
      expect(
        find.text('Choisissez une chaîne pour la regarder ici.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Atlas Info'));
      await tester.pump(kDoubleTapTimeout);
      await tester.pump();
      expect(h.playerRoutes, isEmpty);
      expect(player(tester).channel!.name, 'Atlas Info');
      // Aperçu : badge EN DIRECT, nom, bouton « Plein écran ».
      expect(find.text('EN DIRECT'), findsOneWidget);
      expect(find.text('Atlas Info'), findsNWidgets(2));
      expect(find.text('Plein écran'), findsOneWidget);
    });

    testWidgets('PC : « Plein écran » ouvre le lecteur, la lecture continue '
        'au retour', (tester) async {
      await h.pump(tester, testPlaylist, formFactor: FormFactor.desktop);
      await tester.tap(find.text('Atlas Info'));
      await tester.pump(kDoubleTapTimeout);
      await tester.tap(find.text('Plein écran'));
      await tester.pump();
      expect(h.playerRoutes, hasLength(1));
      await closePlayer(tester);
      expect(player(tester).channel!.name, 'Atlas Info');
      expect(h.bed.service.stops, 0);
      expect(h.bed.service.opens, hasLength(1));
    });

    testWidgets('PC : double-clic sur une ligne = plein écran', (tester) async {
      await h.pump(tester, testPlaylist, formFactor: FormFactor.desktop);
      await tester.tap(find.text('Horizon Sport'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.text('Horizon Sport'));
      await tester.pump();
      expect(h.playerRoutes, hasLength(1));
      expect(player(tester).channel!.name, 'Horizon Sport');
      await tester.pump(kDoubleTapTimeout);
    });

    testWidgets('PC : Entrée sur une ligne = plein écran, Espace = aperçu', (
      tester,
    ) async {
      await h.pump(tester, testPlaylist, formFactor: FormFactor.desktop);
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
      expect(h.playerRoutes, isEmpty);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(h.playerRoutes, hasLength(1));
    });

    testWidgets('PC étroit, sans aperçu : un clic ouvre le plein écran, '
        'fermer arrête', (tester) async {
      await h.pump(
        tester,
        testPlaylist,
        formFactor: FormFactor.desktop,
        size: const Size(960, 800),
      );
      expect(
        find.text('Choisissez une chaîne pour la regarder ici.'),
        findsNothing,
      );
      await tester.tap(find.text('Atlas Info'));
      await tester.pump();
      expect(h.playerRoutes, hasLength(1));
      await closePlayer(tester);
      expect(player(tester).channel, isNull);
    });

    testWidgets('PC : échec affiché dans l\'aperçu avec « Réessayer »', (
      tester,
    ) async {
      await h.pump(tester, testPlaylist, formFactor: FormFactor.desktop);
      await tester.tap(find.text('Atlas Info'));
      await tester.pump(kDoubleTapTimeout);
      h.bed.service.emit(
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
      expect(h.bed.service.opens, hasLength(2));
    });

    testWidgets('PC : aperçu à 200 % sans débordement', (tester) async {
      await h.pump(
        tester,
        testPlaylist,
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
