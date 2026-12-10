import 'package:dastv/core/utils/app_version.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import 'settings_harness.dart';

void main() {
  setUpAll(loadInter);

  late SettingsAppHarness h;

  setUp(() => h = SettingsAppHarness());

  group('À propos (US15)', () {
    testWidgets('PC : version, mention « aucun contenu », licences', (
      tester,
    ) async {
      await h.pump(tester);
      expect(find.text('Version'), findsOneWidget);
      expect(find.text(appVersion), findsOneWidget);
      expect(find.text('DAStv ne fournit aucun contenu.'), findsOneWidget);

      await tester.tap(find.text('Licences open source'));
      await tester.pumpAndSettle();
      expect(find.byType(LicensePage), findsOneWidget);
      expect(find.text('DAStv'), findsWidgets);
    });

    testWidgets('mobile : version dans la mention, licences', (tester) async {
      await h.pump(tester, size: settingsPhone);
      final note = find.text('DAStv $appVersion · ne fournit aucun contenu.');
      await tester.scrollUntilVisible(note, 200);
      expect(note, findsOneWidget);
      await tester.ensureVisible(find.text('Licences open source'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Licences open source'));
      await tester.pumpAndSettle();
      expect(find.byType(LicensePage), findsOneWidget);
    });

    testWidgets('en anglais', (tester) async {
      await h.pump(tester, systemLocales: const [Locale('en')]);
      expect(find.text('DAStv provides no content.'), findsOneWidget);
      expect(find.text('Open source licences'), findsOneWidget);
    });
  });
}
