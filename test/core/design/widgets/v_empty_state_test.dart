import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/v_button.dart';
import 'package:dastv/core/design/widgets/v_empty_state.dart';
import 'package:dastv/core/design/widgets/v_icon.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

void main() {
  group('VEmptyState TV (T09, .v-tv .v-empty__icon)', () {
    testWidgets('tuile de 128 px', (tester) async {
      await tester.pumpWidget(
        verreHarness(
          formFactor: FormFactor.tv,
          const VEmptyState(icon: VIcons.live, title: 'Aucune chaîne'),
        ),
      );
      final tile = find.descendant(
        of: find.byType(VEmptyState),
        matching: find.byType(Container),
      );
      expect(
        tester.getSize(tile.first),
        const Size.square(VerreMetrics.emptyIconBoxTv),
      );
    });
  });

  const colors = VerreTheme.dark;

  Widget empty({List<Widget> actions = const []}) => VEmptyState(
    icon: VIcons.heart,
    title: 'Pas encore de favoris',
    text: 'Touchez le cœur pendant la lecture.',
    actions: actions,
    note: 'Cette application ne fournit aucun contenu.',
  );

  group('VEmptyState (US03, fiche État vide)', () {
    testWidgets('icône dans une tuile de 88 px, titre, texte, note', (
      tester,
    ) async {
      await tester.pumpWidget(verreHarness(empty(), center: false));
      final tile = find.ancestor(
        of: find.byType(VIcon),
        matching: find.byType(Container),
      );
      expect(tester.getSize(tile.first), const Size.square(88));
      expect(tester.getSize(find.byType(VIcon)), const Size.square(40));
      expect(
        (tester.widget<Container>(tile.first).decoration! as BoxDecoration)
            .color,
        colors.colors.surface1,
      );
      expect(find.text('Pas encore de favoris'), findsOneWidget);
      expect(find.text('Touchez le cœur pendant la lecture.'), findsOneWidget);
      expect(
        find.text('Cette application ne fournit aucun contenu.'),
        findsOneWidget,
      );
    });

    testWidgets('titre annoncé comme en-tête', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(verreHarness(empty(), center: false));
      expect(
        tester.getSemantics(find.text('Pas encore de favoris')),
        matchesSemantics(label: 'Pas encore de favoris', isHeader: true),
      );
      handle.dispose();
    });

    testWidgets('actions empilées, 320 px au plus', (tester) async {
      setSurface(tester, const Size(1280, 800));
      await tester.pumpWidget(
        verreHarness(
          empty(
            actions: [
              VButton(
                label: 'Ajouter une source',
                block: true,
                onPressed: () {},
              ),
              VButton(
                label: 'Plus tard',
                variant: VButtonVariant.plain,
                block: true,
                onPressed: () {},
              ),
            ],
          ),
          center: false,
        ),
      );
      final first = tester.getRect(find.byType(VButton).first);
      final second = tester.getRect(find.byType(VButton).last);
      expect(first.width, 320);
      expect(second.top - first.bottom, 10);
    });

    testWidgets('texte à 200 % sur un petit écran : défile sans déborder', (
      tester,
    ) async {
      setSurface(tester, const Size(320, 480));
      await tester.pumpWidget(
        verreHarness(
          empty(
            actions: [
              VButton(
                label: 'Ajouter une source',
                block: true,
                onPressed: () {},
              ),
            ],
          ),
          textScale: 2,
          center: false,
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('TV : aucun texte sous 24 px', (tester) async {
    setSurface(tester, const Size(1920, 1080));
    await tester.pumpWidget(
      verreHarness(
        const VEmptyState(
          icon: VIcons.live,
          title: 'Aucun guide',
          text: 'Rien pour le moment.',
          note: 'Aucun contenu fourni.',
        ),
        formFactor: FormFactor.tv,
      ),
    );
    for (final text in [
      'Aucun guide',
      'Rien pour le moment.',
      'Aucun contenu fourni.',
    ]) {
      expect(
        tester.widget<Text>(find.text(text)).style!.fontSize,
        greaterThanOrEqualTo(24),
        reason: text,
      );
    }
    expect(tester.takeException(), isNull);
  });
}
