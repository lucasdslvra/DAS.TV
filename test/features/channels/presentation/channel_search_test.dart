import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_channel_row.dart';
import 'package:dastv/features/channels/presentation/channels_screen.dart';
import 'package:dastv/features/player/presentation/live_player_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import 'channels_harness.dart';

void main() {
  setUpAll(loadInter);

  late ChannelsScreenHarness h;

  setUp(() => h = ChannelsScreenHarness());

  final everything = [for (final c in testPlaylist) c.name];

  group('Recherche dans l\'écran Direct (US03)', () {
    for (final formFactor in [FormFactor.mobile, FormFactor.desktop]) {
      testWidgets('champ « Rechercher une chaîne » (${formFactor.name})', (
        tester,
      ) async {
        await h.pump(tester, testPlaylist, formFactor: formFactor);
        expect(find.bySemanticsLabel('Rechercher une chaîne'), findsOneWidget);
        expect(find.text('Rechercher une chaîne'), findsOneWidget);
      });
    }

    testWidgets('rien n\'est filtré au 1er caractère', (tester) async {
      await h.pump(tester, testPlaylist);
      await typeSearch(tester, 'a');
      expect(rowNames(tester), everything);
    });

    testWidgets('filtre dès le 2e caractère, sans casse ni accents', (
      tester,
    ) async {
      await h.pump(tester, testPlaylist);
      await typeSearch(tester, 'AT');
      expect(rowNames(tester), ['Atlas Info', 'Atlas Info Régions']);
      await typeSearch(tester, 'regions');
      expect(rowNames(tester), ['Atlas Info Régions']);
      await typeSearch(tester, 'MÉRI');
      expect(rowNames(tester), ['Méridien']);
    });

    testWidgets('partie trouvée mise en évidence, rien hors recherche '
        '(US16)', (tester) async {
      await h.pump(tester, testPlaylist);
      VChannelRow row(String name) => tester
          .widgetList<VChannelRow>(find.byType(VChannelRow))
          .firstWhere((row) => row.name == name);
      expect(row('Méridien').highlight, isNull);
      await typeSearch(tester, 'MERI');
      expect(row('Méridien').highlight!.textInside('Méridien'), 'Méri');
    });

    testWidgets('cherche dans toutes les chaînes, quel que soit le chip', (
      tester,
    ) async {
      await h.pump(tester, testPlaylist);
      await tester.ensureVisible(find.text('Sport'));
      await tester.tap(find.text('Sport'));
      await tester.pump();
      await tester.pump();
      expect(rowNames(tester), ['Horizon Sport']);
      await typeSearch(tester, 'hd');
      expect(rowNames(tester), ['Canal Nord HD', 'Découverte HD']);
    });

    testWidgets('revenir sous 2 caractères rend la liste du chip', (
      tester,
    ) async {
      await h.pump(tester, testPlaylist);
      await typeSearch(tester, 'atlas');
      expect(rowNames(tester), hasLength(2));
      await typeSearch(tester, 'a');
      expect(rowNames(tester), everything);
    });

    testWidgets('effacer : bouton, puis Échap', (tester) async {
      await h.pump(tester, testPlaylist);
      expect(find.bySemanticsLabel('Effacer la recherche'), findsNothing);
      await typeSearch(tester, 'atlas');
      await tester.tap(find.bySemanticsLabel('Effacer la recherche'));
      await tester.pump();
      await tester.pump();
      expect(rowNames(tester), everything);
      expect(find.bySemanticsLabel('Effacer la recherche'), findsNothing);

      await typeSearch(tester, 'nord');
      expect(rowNames(tester), ['Canal Nord HD']);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump();
      expect(rowNames(tester), everything);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
    });

    testWidgets('choisir un chip efface la recherche', (tester) async {
      await h.pump(tester, testPlaylist);
      await typeSearch(tester, 'atlas');
      await tester.ensureVisible(find.text('Sport'));
      await tester.tap(find.text('Sport'));
      await tester.pump();
      await tester.pump();
      expect(rowNames(tester), ['Horizon Sport']);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
    });

    testWidgets('aucun résultat : état vide', (tester) async {
      await h.pump(tester, testPlaylist);
      await typeSearch(tester, 'zz top');
      expect(rowNames(tester), isEmpty);
      expect(find.text('Aucun résultat'), findsOneWidget);
      expect(
        find.text('Aucune chaîne ne correspond à « zz top ».'),
        findsOneWidget,
      );
    });

    testWidgets('nombre de résultats annoncé aux lecteurs d\'écran', (
      tester,
    ) async {
      await h.pump(tester, testPlaylist);
      await typeSearch(tester, 'atlas');
      expect(find.bySemanticsLabel('2 résultats'), findsOneWidget);
    });

    testWidgets('les résultats deviennent la file de zapping', (tester) async {
      await h.pump(tester, testPlaylist);
      await typeSearch(tester, 'hd');
      await tester.tap(find.text('Découverte HD'));
      await tester.pump();
      final player = ProviderScope.containerOf(
        tester.element(find.byType(ChannelsScreen)),
      ).read(livePlayerProvider);
      expect(player.queue!.channels.map((c) => c.name), [
        'Canal Nord HD',
        'Découverte HD',
      ]);
    });

    for (final formFactor in [FormFactor.mobile, FormFactor.desktop]) {
      testWidgets('texte à 200 % sans débordement, sans résultat '
          '(${formFactor.name})', (tester) async {
        await h.pump(
          tester,
          testPlaylist,
          formFactor: formFactor,
          textScale: 2,
        );
        await typeSearch(tester, 'zz top');
        expect(tester.takeException(), isNull);
      });
    }
  });
}
