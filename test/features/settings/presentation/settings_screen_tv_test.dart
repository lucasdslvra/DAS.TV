import 'package:dastv/app/router.dart';
import 'package:dastv/core/design/widgets/v_settings_group.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../app/tv_app_harness.dart';
import '../../../core/design/verre_harness.dart';

/// Ligne de réglage focalisée.
String? _focusedRow() => focusedLeaf()?.context
    ?.findAncestorWidgetOfExactType<VSettingsRow>()
    ?.label;

/// Ligne de catégorie [label] (volet de gauche).
VSettingsRow _navRow(WidgetTester tester, String label) => tester
    .widgetList<VSettingsRow>(find.byType(VSettingsRow))
    .firstWhere((row) => row.label == label && row.icon != null);

void main() {
  setUpAll(loadInter);

  late TvAppHarness app;
  setUp(() => app = TvAppHarness());

  testWidgets('deux volets : catégories à gauche, détail de la catégorie '
      'focalisée à droite (TV-14)', (tester) async {
    await app.pump(tester, location: AppRoutes.settings);

    expect(find.text('Réglages'), findsOneWidget);
    for (final label in [
      'Sources',
      'Contenu',
      'Lecture',
      'Langue',
      'Stockage',
      'Confidentialité',
      'À propos',
    ]) {
      expect(_navRow(tester, label), isNotNull, reason: label);
    }
    // Ni barre ni thème : la TV est toujours sombre.
    expect(find.text('Thème'), findsNothing);
    expect(find.text('DAStv ne fournit aucun contenu.'), findsOneWidget);

    // Lecture au départ, focalisée et marquée.
    expect(_focusedRow(), 'Lecture');
    expect(_navRow(tester, 'Lecture').current, isTrue);
    expect(find.text('Mémoire tampon'), findsOneWidget);

    // Le détail suit le focus.
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(_focusedRow(), 'Stockage');
    expect(find.text('Mémoire tampon'), findsNothing);
    expect(find.text('Vider le cache'), findsOneWidget);
    expect(_navRow(tester, 'Stockage').current, isTrue);
    expect(_navRow(tester, 'Lecture').current, isFalse);

    // → entre dans le détail, ← revient à sa catégorie.
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(_focusedRow(), isNot('Stockage'));
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(_focusedRow(), 'Vider le cache');
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(_focusedRow(), 'Stockage');
  });

  testWidgets('OK sur Sources ouvre l\'écran Sources (TV-03)', (tester) async {
    await app.pump(tester, location: AppRoutes.settings);
    while (_focusedRow() != 'Sources') {
      await press(tester, LogicalKeyboardKey.arrowUp);
    }
    // Sources n'a pas de détail : celui de la catégorie précédente reste.
    expect(find.text('Gestion du guide'), findsNothing);
    await press(tester, LogicalKeyboardKey.select);
    expect(app.location, AppRoutes.sources);
  });
}
