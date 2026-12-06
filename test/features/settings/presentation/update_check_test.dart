import 'dart:async';

import 'package:dastv/app/router.dart';
import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_dialog.dart';
import 'package:dastv/core/design/widgets/v_toast.dart';
import 'package:dastv/core/network/network_exception.dart';
import 'package:dastv/core/utils/app_version.dart';
import 'package:dastv/features/home/presentation/home_screen.dart';
import 'package:dastv/features/player/presentation/live_player_controller.dart';
import 'package:dastv/features/player/presentation/live_player_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Locale;

import '../../../core/design/verre_harness.dart';
import '../../channels/presentation/channels_harness.dart';
import 'settings_fakes.dart';
import 'settings_harness.dart';

const _title = 'Nouvelle version disponible';

/// Version publiée fictive, toujours plus récente que l'app, quelle que soit
/// la version de `pubspec.yaml`.
const _newer = '99.0.0';
const _text = 'dastv $_newer est disponible. Vous utilisez la $appVersion.';
const _open = 'Voir la nouvelle version';
const _later = 'Plus tard';
const _row = 'Rechercher une mise à jour';
final _page = Uri.parse('$githubRepositoryUrl/releases/tag/v$_newer');

void main() {
  setUpAll(loadInter);

  late SettingsAppHarness h;

  setUp(() => h = SettingsAppHarness());

  /// Laisse expirer un toast (4 s), pour ne laisser aucun minuteur.
  Future<void> expireToast(WidgetTester tester) async {
    await tester.pump(vToastDuration);
    await tester.pumpAndSettle();
  }

  group('Au démarrage (US17)', () {
    testWidgets('version plus récente : dialogue, puis page de la release', (
      tester,
    ) async {
      h.settings.releases.release = testRelease('v$_newer');
      await h.pump(tester, openSettings: false);
      expect(h.settings.releases.calls, 1);
      expect(find.text(_title), findsOneWidget);
      expect(find.text(_text), findsOneWidget);

      await tester.tap(find.text(_open));
      await tester.pumpAndSettle();
      expect(h.settings.urls.opened, [_page]);
      expect(find.byType(VDialog), findsNothing);
      expect(find.byType(VToast), findsNothing);
    });

    testWidgets('« Plus tard » ferme sans rien ouvrir', (tester) async {
      h.settings.releases.release = testRelease('v$_newer');
      await h.pump(tester, openSettings: false);
      await tester.tap(find.text(_later));
      await tester.pumpAndSettle();
      expect(find.byType(VDialog), findsNothing);
      expect(h.settings.urls.opened, isEmpty);
    });

    testWidgets('mobile : feuille, même proposition', (tester) async {
      h.settings.releases.release = testRelease('v$_newer');
      await h.pump(tester, size: settingsPhone, openSettings: false);
      final dialog = tester.widget<VDialog>(find.byType(VDialog));
      expect(dialog.sheet, isTrue);
      await tester.tap(find.text(_open));
      await tester.pumpAndSettle();
      expect(h.settings.urls.opened, [_page]);
    });

    testWidgets('à jour : rien ne s\'affiche', (tester) async {
      await h.pump(tester, openSettings: false);
      expect(h.settings.releases.calls, 1);
      expect(find.byType(VDialog), findsNothing);
      expect(find.byType(VToast), findsNothing);
    });

    testWidgets('hors ligne ou erreur : rien ne s\'affiche, rien ne bloque', (
      tester,
    ) async {
      h.settings.releases.error = const NetworkException(
        NetworkErrorKind.connection,
      );
      await h.pump(tester);
      expect(h.settings.releases.calls, 1);
      expect(find.byType(VDialog), findsNothing);
      expect(find.byType(VToast), findsNothing);
      // L'app reste utilisable : les Réglages se sont ouverts.
      expect(find.text(_row), findsOneWidget);
    });

    testWidgets('l\'interface n\'attend pas la réponse', (tester) async {
      h.settings.releases
        ..release = testRelease('v$_newer')
        ..gate = Completer<void>();
      await h.pump(tester);
      expect(find.text(_row), findsOneWidget);
      expect(find.byType(VDialog), findsNothing);
      h.settings.releases.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.text(_title), findsOneWidget);
    });

    testWidgets('au plus une fois par jour', (tester) async {
      h.settings.releases.release = testRelease('v$_newer');
      h.screen.settings.lastCheck = DateTime.now().toUtc().subtract(
        const Duration(hours: 2),
      );
      await h.pump(tester, openSettings: false);
      expect(h.settings.releases.calls, 0);
      expect(find.byType(VDialog), findsNothing);
    });

    testWidgets('vérification de plus de 24 h : nouvelle vérification', (
      tester,
    ) async {
      final before = DateTime.now().toUtc();
      h.screen.settings.lastCheck = before.subtract(const Duration(hours: 25));
      await h.pump(tester, openSettings: false);
      expect(h.settings.releases.calls, 1);
      expect(h.screen.settings.lastCheck!.isBefore(before), isFalse);
    });

    testWidgets('pas sur le lecteur plein écran : attend sa fermeture', (
      tester,
    ) async {
      h.settings.releases
        ..release = testRelease('v$_newer')
        ..gate = Completer<void>();
      await h.pump(tester, openSettings: false);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(HomeScreen)),
      );
      await container
          .read(livePlayerProvider.notifier)
          .start(testPlaylist, 0, appLanguage: 'fr');
      unawaited(h.router.push<void>(AppRoutes.livePlayer));
      // Le lecteur s'anime tant qu'il charge : pas de pumpAndSettle.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(LivePlayerScreen), findsOneWidget);

      h.settings.releases.gate!.complete();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(VDialog), findsNothing);

      h.router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(LivePlayerScreen), findsNothing);
      expect(find.text(_title), findsOneWidget);
    });

    testWidgets('navigateur indisponible : toast d\'erreur', (tester) async {
      h.settings.releases.release = testRelease('v$_newer');
      h.settings.urls.succeeds = false;
      await h.pump(tester, openSettings: false);
      await tester.tap(find.text(_open));
      await tester.pumpAndSettle();
      expect(find.text('Impossible d\'ouvrir le navigateur.'), findsOneWidget);
      await expireToast(tester);
    });
  });

  group('Réglages › Rechercher une mise à jour (US17)', () {
    Future<void> tapRow(WidgetTester tester, {String label = _row}) async {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    testWidgets('PC : ligne dans À propos, entre Version et Licences', (
      tester,
    ) async {
      await h.pump(tester);
      final version = tester.getTopLeft(find.text('Version')).dy;
      final row = tester.getTopLeft(find.text(_row)).dy;
      final licenses = tester.getTopLeft(find.text('Licences open source')).dy;
      expect(version < row && row < licenses, isTrue);
    });

    testWidgets('à jour : toast « dastv est à jour »', (tester) async {
      await h.pump(tester);
      await tapRow(tester);
      expect(h.settings.releases.calls, 2); // démarrage, puis Réglages
      expect(
        find.text('dastv est à jour (version $appVersion).'),
        findsOneWidget,
      );
      await expireToast(tester);
    });

    testWidgets('même vérification : sans attendre 24 h, version plus '
        'récente proposée et page ouverte', (tester) async {
      await h.pump(tester);
      h.settings.releases.release = testRelease('v$_newer');
      await tapRow(tester);
      expect(find.text(_text), findsOneWidget);
      await tester.tap(find.text(_open));
      await tester.pumpAndSettle();
      expect(h.settings.urls.opened, [_page]);
    });

    testWidgets('hors ligne : toast d\'erreur', (tester) async {
      await h.pump(tester);
      h.settings.releases.error = const NetworkException(
        NetworkErrorKind.timeout,
      );
      await tapRow(tester);
      expect(
        find.text(
          'Impossible de vérifier les mises à jour. Vérifiez la connexion.',
        ),
        findsOneWidget,
      );
      await expireToast(tester);
    });

    testWidgets('pendant la vérification : « Recherche… », un seul appel', (
      tester,
    ) async {
      await h.pump(tester);
      h.settings.releases.gate = Completer<void>();
      await tapRow(tester);
      expect(find.text('Recherche…'), findsOneWidget);
      await tester.tap(find.text(_row));
      await tester.pumpAndSettle();
      expect(h.settings.releases.calls, 2);

      h.settings.releases.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Recherche…'), findsNothing);
      await expireToast(tester);
    });

    testWidgets('mobile : ligne dans À propos', (tester) async {
      await h.pump(tester, size: settingsPhone);
      h.settings.releases.release = testRelease('v$_newer');
      await tester.scrollUntilVisible(find.text(_row), 200);
      await tapRow(tester);
      expect(find.text(_title), findsOneWidget);
    });

    testWidgets('en anglais', (tester) async {
      await h.pump(tester, systemLocales: const [Locale('en', 'US')]);
      h.settings.releases.release = testRelease('v$_newer');
      await tapRow(tester, label: 'Check for updates');
      expect(find.text('New version available'), findsOneWidget);
      expect(
        find.text('dastv $_newer is available. You are using $appVersion.'),
        findsOneWidget,
      );
    });

    for (final (name, size, formFactor) in [
      ('PC', settingsDesktop, FormFactor.desktop),
      ('mobile', settingsPhone, FormFactor.mobile),
    ]) {
      testWidgets('$name : texte agrandi à 200 % sans débordement', (
        tester,
      ) async {
        await h.pump(tester, size: size, formFactor: formFactor, textScale: 2);
        h.settings.releases.release = testRelease('v$_newer');
        if (formFactor == FormFactor.mobile) {
          await tester.scrollUntilVisible(find.text(_row), 200);
        }
        await tapRow(tester);
        expect(find.text(_title), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
