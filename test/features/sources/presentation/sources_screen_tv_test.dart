import 'package:dastv/app/router.dart';
import 'package:dastv/core/design/widgets/v_icon_button.dart';
import 'package:dastv/core/design/widgets/v_settings_group.dart';
import 'package:dastv/core/design/widgets/v_source_card.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/tv_app_harness.dart';
import '../../../core/design/verre_harness.dart';
import 'sources_fakes.dart';

/// Source dont la ligne a le focus.
String? _focusedSource() =>
    focusedLeaf()?.context?.findAncestorWidgetOfExactType<VSourceCard>()?.title;

/// Ligne de réglage focalisée (panneau de détail).
String? _focusedRow() => focusedLeaf()?.context
    ?.findAncestorWidgetOfExactType<VSettingsRow>()
    ?.label;

/// Titre du panneau de détail.
Finder _panelTitle(String name) => find.byWidgetPredicate(
  (w) => w is Text && w.data == name && w.style?.fontSize != null,
);

void main() {
  setUpAll(loadInter);

  late TvAppHarness app;
  late FakeSourceRepository sources;
  setUp(() {
    app = TvAppHarness();
    sources = FakeSourceRepository(['Maison', 'Bureau']);
  });

  testWidgets('liste et panneau de détail de la source focalisée (TV-03)', (
    tester,
  ) async {
    await app.pump(
      tester,
      location: AppRoutes.sources,
      sourceRepository: sources,
    );

    // Retour rond à gauche du titre.
    final back = tester.widget<VIconButton>(find.byType(VIconButton).first);
    expect(back.semanticLabel, 'Retour');
    expect(back.variant, VIconButtonVariant.solid);

    expect(find.byType(VSourceCard), findsNWidgets(2));
    expect(_focusedSource(), 'Maison');
    for (final label in [
      'Rafraîchir maintenant',
      'Source active',
      'Modifier la source',
      'Supprimer la source',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(_panelTitle('Maison'), findsWidgets);

    // Le panneau suit le focus.
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(_focusedSource(), 'Bureau');
    final cards = tester.widgetList<VSourceCard>(find.byType(VSourceCard));
    expect(cards.firstWhere((c) => c.title == 'Bureau').selected, isTrue);
    expect(cards.firstWhere((c) => c.title == 'Maison').selected, isFalse);

    // → entre dans le panneau, ← revient à la source.
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(_focusedRow(), 'Rafraîchir maintenant');
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(_focusedRow(), 'Source active');
    await press(tester, LogicalKeyboardKey.select);
    expect(sources.calls, contains('active 2 false'));
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(_focusedSource(), 'Bureau');

    // Retour revient aux Réglages.
    await pressBack(tester);
    expect(app.location, isNot(AppRoutes.sources));
  });
}
