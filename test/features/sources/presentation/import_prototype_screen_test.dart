import 'dart:async';

import 'package:dastv/app/app.dart';
import 'package:dastv/app/dev_tools_screen.dart';
import 'package:dastv/app/router.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:dastv/features/sources/presentation/import_prototype_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_harness.dart';
import '../../../core/design/verre_harness.dart';

/// Nombre au format français de l'app (séparateur de milliers de `intl`).
String _n(int value) => NumberFormat.decimalPattern('fr').format(value);

void main() {
  group('Route /dev/import (T07)', () {
    test('existe avec les routes de développement', () {
      final router = buildRouter();
      addTearDown(router.dispose);
      expect(
        router.configuration
            .findMatch(Uri.parse(AppRoutes.importPrototype))
            .isNotEmpty,
        isTrue,
      );
    });

    test('n\'existe pas sans les routes de développement (release)', () {
      final router = buildRouter(enableDevRoutes: false);
      addTearDown(router.dispose);
      expect(
        router.configuration
            .findMatch(Uri.parse(AppRoutes.importPrototype))
            .isEmpty,
        isTrue,
      );
    });

    testWidgets('s\'ouvre depuis les outils de développement en debug', (
      tester,
    ) async {
      setSurface(tester, const Size(1280, 800));
      final router = buildRouter();
      addTearDown(router.dispose);
      await tester.pumpWidget(
        withProviders(DastvApp(locale: const Locale('fr'), router: router)),
      );
      await tester.pumpAndSettle();
      // Sans source : écran Bienvenue, puis les outils de développement.
      await tester.tap(find.bySemanticsLabel('Outils de développement'));
      await tester.pumpAndSettle();
      expect(find.byType(DevToolsScreen), findsOneWidget);
      await tester.tap(find.text('Prototype d\'import'));
      await tester.pumpAndSettle();
      expect(find.byType(ImportPrototypeScreen), findsOneWidget);
    });
  });

  group('Prototype d\'import (T07)', () {
    late Completer<ImportReport> result;
    late void Function(int inserted, int total) progress;
    late int requested;

    Future<void> pumpScreen(WidgetTester tester) async {
      setSurface(tester, const Size(1280, 800));
      result = Completer<ImportReport>();
      await tester.pumpWidget(
        verreHarness(
          ImportPrototypeScreen(
            runImport: (count, onProgress) {
              requested = count;
              progress = onProgress;
              return result.future;
            },
          ),
          center: false,
        ),
      );
    }

    testWidgets('lance 10 000 entrées, suit les lots et affiche les durées', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tester.tap(find.text('Importer ${_n(10000)} entrées'));
      await tester.pump();
      expect(requested, 10000);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      progress(500, 10000);
      await tester.pump();
      expect(
        find.text('500 chaînes insérées sur ${_n(10000)}'),
        findsOneWidget,
      );
      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, 0.05);

      result.complete(
        const ImportReport(
          sourceId: 1,
          channelCount: 10000,
          parseDuration: Duration(milliseconds: 1200),
          insertDuration: Duration(milliseconds: 2300),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('${_n(10000)} chaînes importées'), findsOneWidget);
      expect(
        find.text('Parsing dans un isolate : ${_n(1200)} ms'),
        findsOneWidget,
      );
      expect(
        find.text('Insertion par lots de 500 : ${_n(2300)} ms'),
        findsOneWidget,
      );
      expect(find.text('Total : ${_n(3500)} ms'), findsOneWidget);
    });

    testWidgets('affiche un message sans détail en cas d\'échec', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tester.tap(find.text('Importer ${_n(10000)} entrées'));
      await tester.pump();
      result.completeError(
        const PlaylistImportException(PlaylistImportFailure.storage),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(
          'L\'import a échoué. Le détail est dans le journal de l\'app.',
        ),
        findsOneWidget,
      );
    });
  });
}
