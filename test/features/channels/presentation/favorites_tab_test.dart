import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_icon.dart';
import 'package:dastv/core/design/widgets/v_icon_button.dart';
import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter_test/flutter_test.dart';

import '../../../core/design/verre_harness.dart';
import 'channels_harness.dart';

void main() {
  setUpAll(loadInter);

  late ChannelsScreenHarness h;

  setUp(() => h = ChannelsScreenHarness());

  final at = DateTime.utc(2026, 12, 6, 20);

  Future<void> openFavorites(WidgetTester tester) async {
    await tester.tap(find.text('Favoris'));
    await tester.pump();
    await tester.pump();
  }

  group('Onglet Favoris (US03)', () {
    testWidgets('chip « Favoris » en premier, « Toutes » choisi par défaut', (
      tester,
    ) async {
      await h.pump(tester, testPlaylist);
      expect(chipLabels(tester).take(2), ['Favoris', 'Toutes']);
      expect(selectedChip(tester), 1);
    });

    testWidgets('affiche les favoris, dans l\'ordre d\'ajout', (tester) async {
      await h.favorites.add(testPlaylist[3].key, at: at);
      await h.favorites.add(testPlaylist[1].key, at: at);
      await h.pump(tester, testPlaylist);
      await openFavorites(tester);
      expect(selectedChip(tester), 0);
      expect(rowNames(tester), ['Découverte HD', 'Atlas Info']);
    });

    testWidgets('suit les ajouts et retraits', (tester) async {
      await h.pump(tester, testPlaylist);
      await openFavorites(tester);
      expect(rowNames(tester), isEmpty);
      await h.favorites.add(testPlaylist[2].key, at: at);
      await tester.pump();
      await tester.pump();
      expect(rowNames(tester), ['Horizon Sport']);
      await h.favorites.remove(testPlaylist[2].key);
      await tester.pump();
      await tester.pump();
      expect(rowNames(tester), isEmpty);
    });

    testWidgets('vide : état dédié', (tester) async {
      await h.pump(tester, testPlaylist);
      await openFavorites(tester);
      expect(find.text('Pas encore de favoris'), findsOneWidget);
      expect(
        find.text(
          'Touchez le cœur pendant la lecture d\'une chaîne : '
          'elle apparaîtra ici.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('PC : cœur de l\'aperçu, ajouter puis retirer', (tester) async {
      await h.pump(tester, testPlaylist, formFactor: FormFactor.desktop);
      await tester.tap(find.text('Horizon Sport'));
      await tester.pump(kDoubleTapTimeout);
      await tester.pump();

      final add = find.bySemanticsLabel('Ajouter aux favoris');
      expect(add, findsOneWidget);
      await tester.tap(add);
      await tester.pump();
      await tester.pump();
      expect(h.favorites.keys, [testPlaylist[2].key]);

      // Cœur plein, libellé inversé.
      final remove = find.bySemanticsLabel('Retirer des favoris');
      expect(remove, findsOneWidget);
      expect(
        tester
            .widget<VIconButton>(
              find.ancestor(of: remove, matching: find.byType(VIconButton)),
            )
            .icon,
        VIcons.heartFill,
      );

      await openFavorites(tester);
      expect(rowNames(tester), ['Horizon Sport']);

      await tester.tap(remove);
      await tester.pump();
      await tester.pump();
      expect(h.favorites.keys, isEmpty);
      expect(rowNames(tester), isEmpty);
    });

    for (final formFactor in [FormFactor.mobile, FormFactor.desktop]) {
      testWidgets('texte à 200 % sans débordement, favoris vides '
          '(${formFactor.name})', (tester) async {
        await h.pump(
          tester,
          testPlaylist,
          formFactor: formFactor,
          textScale: 2,
        );
        await openFavorites(tester);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
