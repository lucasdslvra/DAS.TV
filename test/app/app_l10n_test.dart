import 'package:dastv/app/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'app_harness.dart';

void main() {
  group('Traductions fr et en (T01)', () {
    testWidgets('affiche le texte français quand la langue est fr', (
      tester,
    ) async {
      await tester.pumpWidget(
        withProviders(const DastvApp(locale: Locale('fr'))),
      );
      await tester.pumpAndSettle();

      expect(
        find.text("L'application est en cours de construction."),
        findsOneWidget,
      );
    });

    testWidgets('affiche le texte anglais quand la langue est en', (
      tester,
    ) async {
      await tester.pumpWidget(
        withProviders(const DastvApp(locale: Locale('en'))),
      );
      await tester.pumpAndSettle();

      expect(find.text('The app is under construction.'), findsOneWidget);
    });

    testWidgets('suit la langue du système quand elle est prise en charge', (
      tester,
    ) async {
      tester.platformDispatcher.localesTestValue = const [Locale('en', 'US')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      await tester.pumpWidget(withProviders(const DastvApp()));
      await tester.pumpAndSettle();

      expect(find.text('The app is under construction.'), findsOneWidget);
    });

    testWidgets('revient au français pour une langue système non prise en '
        'charge', (tester) async {
      tester.platformDispatcher.localesTestValue = const [Locale('de', 'DE')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      await tester.pumpWidget(withProviders(const DastvApp()));
      await tester.pumpAndSettle();

      expect(
        find.text("L'application est en cours de construction."),
        findsOneWidget,
      );
    });

    testWidgets('fournit les traductions Material de la langue active', (
      tester,
    ) async {
      await tester.pumpWidget(
        withProviders(const DastvApp(locale: Locale('fr'))),
      );
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(Scaffold));
      expect(MaterialLocalizations.of(context).okButtonLabel, 'OK');
      expect(
        MaterialLocalizations.of(context).cancelButtonLabel.toLowerCase(),
        'annuler',
      );
    });
  });
}
