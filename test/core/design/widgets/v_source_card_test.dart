import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/v_badge.dart';
import 'package:dastv/core/design/widgets/v_focusable.dart';
import 'package:dastv/core/design/widgets/v_icon.dart';
import 'package:dastv/core/design/widgets/v_progress.dart';
import 'package:dastv/core/design/widgets/v_source_card.dart';
import 'package:dastv/core/design/widgets/v_toggle.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';
import 'tv_test_helpers.dart';

void main() {
  setUpAll(loadInter);

  Widget card({VoidCallback? onPressed}) => SizedBox(
    width: 300,
    child: VSourceCard.choice(
      icon: VIcons.link,
      title: 'Playlist M3U',
      description: 'Collez l\'URL de votre playlist .m3u ou .m3u8.',
      onPressed: onPressed ?? () {},
    ),
  );

  group('VSourceCard.choice (US13, fiche Carte source)', () {
    testWidgets('surface-1, rayon lg, icône 48 px sur surface-2', (
      tester,
    ) async {
      await tester.pumpWidget(verreHarness(card()));
      final theme = VerreTheme.dark;
      final boxes = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(VSourceCard),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => box.decoration as BoxDecoration);
      expect(
        boxes.any(
          (d) =>
              d.color == theme.colors.surface1 &&
              d.borderRadius == BorderRadius.circular(theme.radius.lg),
        ),
        isTrue,
      );
      final iconBox = tester.getSize(
        find.ancestor(of: find.byType(VIcon), matching: find.byType(Container)),
      );
      expect(iconBox, const Size(48, 48));

      // 24 px de marge intérieure, 14 px entre icône, titre et texte.
      final rect = tester.getRect(find.byType(VSourceCard));
      final icon = tester.getRect(
        find.ancestor(of: find.byType(VIcon), matching: find.byType(Container)),
      );
      final title = tester.getRect(find.text('Playlist M3U'));
      expect(icon.topLeft - rect.topLeft, const Offset(24, 24));
      expect(title.top - icon.bottom, 14);
    });

    testWidgets('toute la carte est un bouton, au clavier aussi', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var pressed = 0;
      await tester.pumpWidget(verreHarness(card(onPressed: () => pressed++)));
      expect(
        semanticsOf(tester, find.byType(VSourceCard)).label,
        startsWith('Playlist M3U'),
      );
      await tester.tap(find.byType(VSourceCard));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(pressed, 2);
      handle.dispose();
    });

    testWidgets('focus Verre visible (PC)', (tester) async {
      await tester.pumpWidget(
        verreHarness(card(), formFactor: FormFactor.desktop),
      );
      expect(find.byType(VFocusable), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final focusable = find.byType(VFocusable);
      expect(focusScaleOf(tester, focusable), closeTo(1.05, 0.001));
      expect(focusShadowsOf(tester, focusable), isNotEmpty);
    });

    testWidgets('texte agrandi à 200 % : la carte s\'allonge sans déborder', (
      tester,
    ) async {
      await tester.pumpWidget(verreHarness(card(), textScale: 2));
      expect(tester.takeException(), isNull);
    });
  });

  group('VSourceCard.row (US11, PC-03 et MO-03)', () {
    Widget row({
      double width = 880,
      bool active = true,
      double? progress,
      ValueChanged<bool>? onActiveChanged,
      VoidCallback? onMore,
      Widget? trailing,
    }) => SizedBox(
      width: width,
      child: VSourceCard.row(
        icon: VIcons.link,
        title: 'Maison',
        meta: const ['M3U · 24 chaînes', 'Mise à jour il y a 3 h'],
        status: const VBadge(label: 'À jour', tone: VBadgeTone.success),
        trailing: trailing,
        active: active,
        onActiveChanged: onActiveChanged ?? (_) {},
        activeLabel: 'Source Maison active',
        onMore: onMore ?? () {},
        moreLabel: 'Options de Maison',
        progress: progress,
        progressLabel: 'Mise à jour…',
        progressValueLabel: progress == null ? null : '72 %',
      ),
    );

    testWidgets('PC : 18 px de marge, icône 48 px, nom, méta et état, puis '
        'interrupteur et « Plus »', (tester) async {
      await tester.pumpWidget(
        verreHarness(row(), formFactor: FormFactor.desktop),
      );
      final card = tester.getRect(find.byType(VSourceCard));
      final icon = tester.getRect(
        find
            .ancestor(of: find.byType(VIcon), matching: find.byType(Container))
            .first,
      );
      expect(icon.size, const Size(48, 48));
      expect(icon.topLeft.dx - card.left, 18);
      expect(find.text('Maison'), findsOneWidget);
      expect(find.text('M3U · 24 chaînes'), findsOneWidget);
      expect(find.text('À JOUR'), findsOneWidget);
      expect(find.byType(VToggle), findsOneWidget);
      expect(find.bySemanticsLabel('Options de Maison'), findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(VToggle)).dx,
        lessThan(
          tester.getTopLeft(find.bySemanticsLabel('Options de Maison')).dx,
        ),
      );
      expect(find.byType(VProgress), findsNothing);
    });

    testWidgets('mobile : marge de 14 px, icône de 40 px', (tester) async {
      await tester.pumpWidget(
        verreHarness(row(), formFactor: FormFactor.mobile),
      );
      final card = tester.getRect(find.byType(VSourceCard));
      final icon = tester.getRect(
        find
            .ancestor(of: find.byType(VIcon), matching: find.byType(Container))
            .first,
      );
      expect(icon.size, const Size(40, 40));
      expect(icon.topLeft.dx - card.left, 14);
    });

    testWidgets('désactivée : ligne à 55 %, interrupteur décoché', (
      tester,
    ) async {
      await tester.pumpWidget(verreHarness(row(active: false)));
      final opacity = tester.widget<Opacity>(
        find
            .descendant(
              of: find.byType(VSourceCard),
              matching: find.byType(Opacity),
            )
            .first,
      );
      expect(opacity.opacity, 0.55);
      expect(tester.widget<VToggle>(find.byType(VToggle)).value, isFalse);
    });

    testWidgets('mise à jour en cours : barre accent sous le texte', (
      tester,
    ) async {
      await tester.pumpWidget(
        verreHarness(row(progress: 0.72), formFactor: FormFactor.desktop),
      );
      final progress = tester.widget<VProgress>(find.byType(VProgress));
      expect(progress.value, 0.72);
      expect(progress.tone, VProgressTone.accent);
      expect(progress.size, VProgressSize.large);
      expect(find.text('Mise à jour…'), findsOneWidget);
      expect(find.text('72 %'), findsOneWidget);
      // Alignée sur le nom, pas sur l'icône.
      expect(
        tester.getTopLeft(find.byType(VProgress)).dx,
        tester.getTopLeft(find.text('Maison')).dx,
      );
    });

    testWidgets('interrupteur, « Plus » et action à droite répondent', (
      tester,
    ) async {
      final calls = <String>[];
      await tester.pumpWidget(
        verreHarness(
          row(
            onActiveChanged: (value) => calls.add('active $value'),
            onMore: () => calls.add('plus'),
            trailing: TextButton(
              onPressed: () => calls.add('réessayer'),
              child: const Text('Réessayer'),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(VToggle));
      await tester.tap(find.bySemanticsLabel('Options de Maison'));
      await tester.tap(find.text('Réessayer'));
      expect(calls, ['active false', 'plus', 'réessayer']);
    });

    for (final formFactor in [FormFactor.desktop, FormFactor.mobile]) {
      testWidgets('texte à 200 % : commandes sous le nom, sans débordement '
          '(${formFactor.name})', (tester) async {
        setSurface(tester, const Size(390, 844));
        await tester.pumpWidget(
          verreHarness(
            row(width: 350, progress: 0.5),
            formFactor: formFactor,
            textScale: 2,
          ),
        );
        expect(tester.takeException(), isNull);
        expect(
          tester.getTopLeft(find.byType(VToggle)).dy,
          greaterThan(tester.getBottomLeft(find.text('Maison')).dy),
        );
      });
    }
  });

  group('VSourceCard sur TV (T09, .v-tv .v-source)', () {
    testWidgets('choix focalisé : surface-2, 1.03, liseré blanc', (
      tester,
    ) async {
      await pumpTv(tester, SizedBox(width: 600, child: card()));
      expect(hasTvFocusRing(tester, find.byType(VSourceCard)), isFalse);
      expect(
        tester.widget<Text>(find.text('Playlist M3U')).style!.fontSize,
        VerreMetrics.sourceNameFontSizeTv,
      );

      await pumpTv(tester, SizedBox(width: 600, child: card()), focused: true);
      expect(hasTvFocusRing(tester, find.byType(VSourceCard)), isTrue);
      expect(
        backgroundsOf(tester, find.byType(VSourceCard)),
        contains(VerreTheme.dark.colors.surface2),
      );
      expect(
        focusScaleOf(tester, find.byType(VSourceCard)),
        closeTo(VerreMetrics.sourceFocusScaleTv, 1e-9),
      );
    });

    testWidgets(
      'ligne : icône de 64 px ; liseré quand une commande a le focus',
      (tester) async {
        await pumpTv(
          tester,
          SizedBox(
            width: 1400,
            child: VSourceCard.row(
              icon: VIcons.link,
              title: 'Maison',
              meta: const ['M3U', '1 200 chaînes'],
              active: true,
              onActiveChanged: (_) {},
            ),
          ),
        );
        final iconBox = find.descendant(
          of: find.byType(VSourceCard),
          matching: find.byWidgetPredicate(
            (w) =>
                w is Container &&
                w.constraints?.maxWidth == VerreMetrics.sourceIconSizeTv,
          ),
        );
        expect(iconBox, findsOneWidget);
        expect(hasTvFocusRing(tester, find.byType(VSourceCard)), isFalse);

        // Tab : le focus va sur l'interrupteur, seule commande de la ligne.
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(hasTvFocusRing(tester, find.byType(VSourceCard)), isTrue);
      },
    );
  });
}
