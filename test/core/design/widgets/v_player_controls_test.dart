import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_badge.dart';
import 'package:dastv/core/design/widgets/v_icon.dart';
import 'package:dastv/core/design/widgets/v_icon_button.dart';
import 'package:dastv/core/design/widgets/v_player_controls.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

void main() {
  setUpAll(loadInter);

  late List<String> pressed;
  setUp(() => pressed = []);

  Widget controls({bool visible = true, Widget? notice, Widget? center}) =>
      VPlayerControls(
        visible: visible,
        title: 'Découverte HD',
        kicker: 'Documentaires',
        leading: VIconButton(
          icon: VIcons.down,
          semanticLabel: 'Fermer le lecteur',
          onPressed: () => pressed.add('fermer'),
        ),
        primaryAction: VIconButton(
          icon: VIcons.pause,
          semanticLabel: 'Pause',
          variant: VIconButtonVariant.primary,
          onPressed: () => pressed.add('pause'),
        ),
        status: const Row(
          children: [VBadge(label: 'Direct', tone: VBadgeTone.live)],
        ),
        previous: VZapTarget(
          label: 'Chaîne précédente',
          name: 'Atlas Info',
          onPressed: () => pressed.add('précédente'),
        ),
        next: VZapTarget(
          label: 'Chaîne suivante',
          name: 'Horizon Sport',
          onPressed: () => pressed.add('suivante'),
        ),
        notice: notice,
        center: center,
      );

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    FormFactor formFactor = FormFactor.mobile,
    double textScale = 1,
  }) async {
    setSurface(tester, switch (formFactor) {
      FormFactor.mobile => const Size(844, 390),
      FormFactor.desktop => const Size(1440, 810),
      FormFactor.tv => const Size(1920, 1080),
    });
    await tester.pumpWidget(
      verreHarness(
        child,
        formFactor: formFactor,
        textScale: textScale,
        center: false,
      ),
    );
  }

  group('VPlayerControls (US02, fiche Commandes du lecteur)', () {
    testWidgets('transport, zapping et boutons répondent', (tester) async {
      await pump(tester, controls());
      expect(find.text('Découverte HD'), findsOneWidget);
      expect(find.text('Documentaires'), findsOneWidget);
      await tester.tap(find.text('Atlas Info'));
      await tester.tap(find.text('Horizon Sport'));
      await tester.tap(find.bySemanticsLabel('Pause'));
      await tester.tap(find.bySemanticsLabel('Fermer le lecteur'));
      expect(pressed, ['précédente', 'suivante', 'pause', 'fermer']);
    });

    testWidgets('zapping lu avec la chaîne visée', (tester) async {
      await pump(tester, controls());
      expect(
        find.bySemanticsLabel('Chaîne suivante, Horizon Sport'),
        findsOneWidget,
      );
    });

    testWidgets('masquées : transparentes et sans gestes, message gardé', (
      tester,
    ) async {
      await pump(
        tester,
        controls(visible: false, notice: const Text('Reconnexion')),
      );
      await tester.pumpAndSettle();
      final opacities = tester
          .widgetList<AnimatedOpacity>(find.byType(AnimatedOpacity))
          .map((o) => o.opacity);
      expect(opacities, everyElement(0));
      await tester.tap(find.text('Atlas Info'), warnIfMissed: false);
      expect(pressed, isEmpty);
      expect(find.text('Reconnexion'), findsOneWidget);
    });

    testWidgets('marges PC-11 (48 px) et MO-11 (56 px)', (tester) async {
      await pump(tester, controls(), formFactor: FormFactor.desktop);
      expect(
        tester.getTopLeft(find.bySemanticsLabel('Fermer le lecteur')).dx,
        48,
      );
      await pump(tester, controls());
      expect(
        tester.getTopLeft(find.bySemanticsLabel('Fermer le lecteur')).dx,
        56,
      );
    });

    testWidgets('TV : marges de sécurité 96 × 54 px, titre de 36 px (T09)', (
      tester,
    ) async {
      await pump(tester, controls(), formFactor: FormFactor.tv);
      final close = find.bySemanticsLabel('Fermer le lecteur');
      expect(tester.getTopLeft(close), const Offset(96, 54));
      expect(
        tester.widget<Text>(find.text('Découverte HD')).style?.fontSize,
        36,
      );
      expect(
        tester.widget<Text>(find.text('Documentaires')).style?.fontSize,
        22,
      );
    });

    testWidgets('TV : barres de temps de 8 px, curseur de 22 px (T09)', (
      tester,
    ) async {
      await pump(
        tester,
        const Column(
          children: [
            VLiveScrubber(start: '20:50', end: '21:45', progress: 0.4),
            VVodScrubber(
              position: Duration(minutes: 10),
              duration: Duration(minutes: 100),
              elapsedLabel: '10:00',
              remainingLabel: '-1:30:00',
            ),
          ],
        ),
        formFactor: FormFactor.tv,
      );
      final heights = tester
          .widgetList<SizedBox>(
            find.descendant(
              of: find.byType(VLiveScrubber),
              matching: find.byType(SizedBox),
            ),
          )
          .map((box) => box.height);
      expect(heights, contains(8));
      final knob = find.descendant(
        of: find.byType(VVodScrubber),
        matching: find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration! as BoxDecoration).shape == BoxShape.circle,
        ),
      );
      expect(tester.getSize(knob), const Size(22, 22));
    });

    testWidgets('notice centrale toujours visible', (tester) async {
      await pump(
        tester,
        controls(
          visible: false,
          center: const VPlayerNotice(message: 'Connexion perdue.'),
        ),
      );
      expect(find.text('Connexion perdue.'), findsOneWidget);
    });

    for (final formFactor in [FormFactor.mobile, FormFactor.desktop]) {
      testWidgets('texte à 200 % sans débordement (${formFactor.name})', (
        tester,
      ) async {
        await pump(tester, controls(), formFactor: formFactor, textScale: 2);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
