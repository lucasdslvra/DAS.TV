import 'package:dastv/app/app.dart';
import 'package:dastv/app/dev_tools_screen.dart';
import 'package:dastv/app/router.dart';
import 'package:dastv/core/design/gallery/gallery_screen.dart';
import 'package:dastv/core/design/gallery/gallery_sections.dart';
import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_context.dart';
import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/v_button.dart';
import 'package:dastv/core/design/widgets/v_focusable.dart';
import 'package:dastv/core/design/widgets/v_icon.dart';
import 'package:dastv/core/design/widgets/v_icon_button.dart';
import 'package:dastv/core/design/widgets/v_nav_pill.dart';
import 'package:dastv/core/design/widgets/v_tab_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_harness.dart';
import '../verre_harness.dart';

Future<GoRouter> _pumpApp(WidgetTester tester, {required bool dev}) async {
  final router = buildRouter(enableDevRoutes: dev);
  addTearDown(router.dispose);
  await tester.pumpWidget(
    withProviders(DastvApp(locale: const Locale('fr'), router: router)),
  );
  await tester.pumpAndSettle();
  return router;
}

void main() {
  group('Route /dev/gallery (T02)', () {
    testWidgets('existe en debug', (tester) async {
      final router = await _pumpApp(tester, dev: true);
      router.go(AppRoutes.gallery);
      await tester.pumpAndSettle();
      expect(find.byType(GalleryScreen), findsOneWidget);
    });

    testWidgets('n\'existe pas sans les routes de développement (release)', (
      tester,
    ) async {
      final router = await _pumpApp(tester, dev: false);
      router.go(AppRoutes.gallery);
      await tester.pumpAndSettle();
      expect(find.byType(GalleryScreen), findsNothing);
      expect(
        router.configuration.findMatch(Uri.parse(AppRoutes.gallery)).isEmpty,
        isTrue,
      );
    });

    testWidgets('s\'ouvre depuis les outils de développement en debug', (
      tester,
    ) async {
      setSurface(tester, const Size(1280, 800));
      await _pumpApp(tester, dev: true);
      // Sans source : écran Bienvenue, puis les outils de développement.
      await tester.tap(find.bySemanticsLabel('Outils de développement'));
      await tester.pumpAndSettle();
      expect(find.byType(DevToolsScreen), findsOneWidget);
      await tester.tap(find.text('Galerie de composants'));
      await tester.pumpAndSettle();
      expect(find.byType(GalleryScreen), findsOneWidget);
    });
  });

  group('Galerie (T02)', () {
    testWidgets('montre chaque widget dans ses variantes, tailles et états', (
      tester,
    ) async {
      setSurface(tester, const Size(1280, 800));
      await tester.pumpWidget(
        verreHarness(const GalleryScreen(), center: false),
      );
      for (final section in [
        'Couleurs',
        'Typographie',
        'Bouton',
        'Bouton icône',
        'Navigation PC',
        "Barre d'onglets",
        'Recherche',
        'État vide',
        'Badges',
        "Panneau d'options",
        'Commandes du lecteur',
        'Icônes',
      ]) {
        expect(find.text(section), findsOneWidget, reason: section);
      }
      final variants = {
        for (final b in tester.widgetList<VButton>(find.byType(VButton)))
          b.variant,
      };
      expect(variants, VButtonVariant.values.toSet());
      final sizes = {
        for (final b in tester.widgetList<VButton>(find.byType(VButton)))
          b.size,
      };
      expect(sizes, VButtonSize.values.toSet());
      expect(
        tester.widgetList<VButton>(find.byType(VButton)).any((b) => b.block),
        isTrue,
      );
      expect(
        tester
            .widgetList<VButton>(find.byType(VButton))
            .any((b) => b.onPressed == null),
        isTrue,
      );
      final iconButtons = tester.widgetList<VIconButton>(
        find.byType(VIconButton),
      );
      expect({
        for (final b in iconButtons) b.variant,
      }, VIconButtonVariant.values.toSet());
      expect({
        for (final b in iconButtons) b.size,
      }, VIconButtonSize.values.toSet());
      // Navigation PC (2) et section Focus TV (T09).
      expect(find.byType(VNavPill), findsNWidgets(3));
      expect(find.byType(VTopBar), findsOneWidget);
      expect(find.byType(VTabBar), findsOneWidget);
      // « live » est aussi un nom de couleur : findsWidgets.
      for (final icon in VIcons.values) {
        expect(find.text(icon.name), findsWidgets, reason: icon.name);
      }
      final shown = {
        for (final i in tester.widgetList<VIcon>(find.byType(VIcon))) i.icon,
      };
      expect(shown, VIcons.values.toSet());
    });

    testWidgets('section Focus TV : chaque widget en TV, au repos et '
        'focalisé (T09)', (tester) async {
      setSurface(tester, const Size(1280, 800));
      await tester.pumpWidget(
        verreHarness(const GalleryScreen(), center: false),
      );
      final section = find.byType(GalleryTvFocusSamples);
      expect(find.text('Focus TV'), findsOneWidget);
      final context = tester.element(
        find.descendant(of: section, matching: find.byType(VButton)).first,
      );
      expect(FormFactor.of(context), FormFactor.tv);
      expect(Theme.of(context).brightness, Brightness.dark);
      for (final name in [
        'VButton',
        'VIconButton',
        'VChips',
        'VChannelRow',
        'VMediaCard',
        'VPoster',
        'VPosterMore',
        'VEpisode',
        'VSettingsRow',
      ]) {
        expect(
          find.descendant(of: section, matching: find.text(name)),
          findsWidgets,
          reason: name,
        );
      }
      // Chaque exemple deux fois : au repos, puis sous VFocusPreview.
      expect(
        find.descendant(of: section, matching: find.byType(VFocusPreview)),
        findsNWidgets(10),
      );
    });

    testWidgets('bascule entre sombre et clair', (tester) async {
      setSurface(tester, const Size(1280, 800));
      await tester.pumpWidget(
        verreHarness(const GalleryScreen(), center: false),
      );
      VerreTheme current() => tester.element(find.text('Couleurs')).verre;
      expect(current(), same(VerreTheme.dark));

      // Bascule de la barre de la galerie, au-dessus des exemples (le
      // groupe de réglages a aussi « Sombre » et « Clair »).
      await tester.tap(find.text('Clair').first);
      await tester.pumpAndSettle();
      expect(current(), same(VerreTheme.light));

      await tester.tap(find.text('Sombre').first);
      await tester.pumpAndSettle();
      expect(current(), same(VerreTheme.dark));
    });

    testWidgets('bascule le texte à 200 %', (tester) async {
      setSurface(tester, const Size(1280, 800));
      await tester.pumpWidget(
        verreHarness(const GalleryScreen(), center: false),
      );
      await tester.tap(find.text('Texte 200 %'));
      await tester.pumpAndSettle();
      final context = tester.element(find.text('Couleurs'));
      expect(MediaQuery.textScalerOf(context).scale(10), 20);
    });
  });
}
