import 'package:dastv/core/design/widgets/v_field.dart';
import 'package:dastv/core/design/widgets/v_settings_group.dart';
import 'package:dastv/core/l10n/generated/app_localizations.dart';
import 'package:dastv/core/utils/app_version.dart';
import 'package:dastv/features/epg/domain/default_guide.dart';
import 'package:dastv/features/epg/domain/epg_importer.dart'
    show EpgImportFailure;
import 'package:dastv/features/settings/domain/app_settings.dart';
import 'package:dastv/features/settings/presentation/settings_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import '../../epg/epg_fakes.dart';
import 'settings_harness.dart';

void main() {
  setUpAll(loadInter);

  late SettingsAppHarness h;

  setUp(() => h = SettingsAppHarness());

  Finder groupTitled(String title) => find.ancestor(
    of: find.text(title.toUpperCase()),
    matching: find.byType(VSettingsGroup),
  );

  group('Écran Réglages sur PC (PC-14)', () {
    testWidgets('groupes de la maquette, en deux colonnes', (tester) async {
      await h.pump(tester);
      for (final title in [
        'Contenu',
        'Lecture',
        'Affichage',
        'Stockage',
        'Confidentialité',
        'À propos',
      ]) {
        expect(groupTitled(title), findsOneWidget, reason: title);
      }
      // Contenu et Lecture à gauche, Affichage à droite, à la même hauteur.
      final content = tester.getTopLeft(groupTitled('Contenu'));
      final display = tester.getTopLeft(groupTitled('Affichage'));
      expect(display.dx, greaterThan(content.dx));
      expect(display.dy, content.dy);
      expect(find.text('Playlists M3U et comptes Xtream'), findsOneWidget);
      expect(find.text('1 active'), findsOneWidget);
      expect(find.text('User-Agent par défaut'), findsOneWidget);
      expect(find.text('dastv/$appVersion'), findsOneWidget);
      expect(find.text('Referer par défaut'), findsOneWidget);
      expect(find.text('Aucun'), findsOneWidget);
    });

    testWidgets('une seule colonne sur une fenêtre étroite', (tester) async {
      await h.pump(tester, size: const Size(800, 1400));
      final content = tester.getTopLeft(groupTitled('Contenu'));
      final display = tester.getTopLeft(groupTitled('Affichage'));
      expect(display.dx, content.dx);
      expect(display.dy, greaterThan(content.dy));
    });

    testWidgets('épisode suivant automatique : activé par défaut, '
        'enregistré (US07)', (tester) async {
      await h.pump(tester);
      final row = find.ancestor(
        of: find.text('Épisode suivant automatique'),
        matching: find.byType(VSettingsRow),
      );
      expect(tester.widget<VSettingsRow>(row).toggled, isTrue);
      await tester.tap(find.text('Épisode suivant automatique'));
      await tester.pumpAndSettle();
      expect(h.screen.settings.saved.last.autoNextEpisode, isFalse);
    });

    testWidgets('mémoire tampon : 1, 3, 5 ou 10 s, enregistrée', (
      tester,
    ) async {
      await h.pump(tester);
      expect(find.text('3 s'), findsOneWidget);
      await tester.tap(find.text('Mémoire tampon'));
      await tester.pumpAndSettle();
      for (final label in ['1 s', '5 s', '10 s']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text('3 s'), findsNWidgets(2));
      await tester.tap(find.text('5 s'));
      await tester.pumpAndSettle();
      expect(find.text('5 s'), findsOneWidget);
      expect(h.screen.settings.saved.last.bufferSeconds, 5);
    });

    testWidgets('cache des images : place sur la limite, limite réglable '
        '(RG11)', (tester) async {
      await h.pump(tester);
      expect(find.text('312 Mo sur 500 Mo'), findsOneWidget);
      expect(find.text('Limite du cache'), findsOneWidget);
      await tester.tap(find.text('Limite du cache'));
      await tester.pumpAndSettle();
      for (final label in ['250 Mo', '1 Go', '2 Go']) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      await tester.tap(find.text('250 Mo'));
      await tester.pumpAndSettle();
      expect(h.screen.settings.saved.last.imageCacheLimitMb, 250);
      // La limite abaissée s'applique tout de suite.
      expect(h.settings.budget.enforced, 1);
      expect(find.text('312 Mo sur 250 Mo'), findsOneWidget);
    });

    testWidgets('préfixes films et séries (RG7) : saisis, enregistrés', (
      tester,
    ) async {
      await h.pump(tester);
      expect(find.text('VOD, Films, Séries'), findsOneWidget);
      await tester.tap(find.text('Préfixes films et séries'));
      await tester.pumpAndSettle();
      // Vides et doublons (casse ignorée) retirés.
      await tester.enterText(find.byType(VField), 'Cinéma,  VOD,, Docs, vod');
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();
      expect(h.screen.settings.saved.last.vodGroupPrefixes, [
        'Cinéma',
        'VOD',
        'Docs',
      ]);
      expect(find.text('Cinéma, VOD, Docs'), findsOneWidget);
    });

    testWidgets('« Annuler » ferme le choix sans rien changer', (tester) async {
      await h.pump(tester);
      await tester.tap(find.text('Mémoire tampon'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(find.text('3 s'), findsOneWidget);
      expect(h.screen.settings.saved, isEmpty);
    });

    testWidgets('en-têtes par défaut : saisis, enregistrés, vidés', (
      tester,
    ) async {
      await h.pump(tester);
      await tester.tap(find.text('User-Agent par défaut'));
      await tester.pumpAndSettle();
      expect(find.text('Vide : dastv/$appVersion'), findsOneWidget);
      final fields = find.descendant(
        of: find.byType(VField),
        matching: find.byType(EditableText),
      );
      await tester.enterText(fields.at(0), 'Lecteur/2.0');
      await tester.enterText(fields.at(1), 'http://portail.example.test/');
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();
      expect(find.text('Lecteur/2.0'), findsOneWidget);
      expect(find.text('http://portail.example.test/'), findsOneWidget);
      expect(h.screen.settings.saved.last.userAgent, 'Lecteur/2.0');

      await tester.tap(find.text('Referer par défaut'));
      await tester.pumpAndSettle();
      await tester.enterText(fields.at(0), '');
      await tester.enterText(fields.at(1), '   ');
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();
      expect(find.text('dastv/$appVersion'), findsOneWidget);
      expect(find.text('Aucun'), findsOneWidget);
      expect(h.screen.settings.saved.last, AppSettings.defaults);
    });

    testWidgets('langue audio préférée : langue de l\'app par défaut, puis '
        'une langue de la liste', (tester) async {
      await h.pump(tester);
      expect(find.text('Langue de l\'app'), findsOneWidget);
      await tester.tap(find.text('Langue audio préférée'));
      await tester.pumpAndSettle();
      expect(find.text('Deutsch'), findsOneWidget);
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(find.text('English'), findsOneWidget);
      expect(h.screen.settings.saved.last.audioLanguage, 'en');
    });

    testWidgets('texte à 200 % sans débordement', (tester) async {
      await h.pump(tester, textScale: 2);
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, -3000),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('Écran Réglages sur mobile (MO-14)', () {
    testWidgets('une colonne : en-têtes sur une ligne, thème en lien', (
      tester,
    ) async {
      await h.pump(tester, size: settingsPhone);
      expect(find.text('Réglages'), findsOneWidget);
      expect(find.bySemanticsLabel('Retour'), findsOneWidget);
      expect(find.text('En-têtes HTTP par défaut'), findsOneWidget);
      expect(find.text('User-Agent par défaut'), findsNothing);
      expect(find.text('Playlists M3U et comptes Xtream'), findsNothing);
      expect(find.text('Sombre'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('STOCKAGE ET CONFIDENTIALITÉ'),
        200,
      );
      expect(find.text('Rapports de plantage'), findsOneWidget);
    });

    testWidgets('en-têtes dans une feuille', (tester) async {
      await h.pump(tester, size: settingsPhone);
      await tester.tap(find.text('En-têtes HTTP par défaut'));
      await tester.pumpAndSettle();
      expect(find.byType(VField), findsNWidgets(2));
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(find.byType(VField), findsNothing);
    });

    testWidgets('texte à 200 % sans débordement', (tester) async {
      await h.pump(tester, size: settingsPhone, textScale: 2);
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(ListView), const Offset(0, -4000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('Guide des programmes : guide par défaut (US04, ADR 0026)', () {
    Future<void> openGuide(WidgetTester tester) async {
      await tester.tap(find.text('Guide des programmes'));
      await tester.pumpAndSettle();
    }

    testWidgets('éteint par défaut ; l\'allumer lance la mise à jour, son '
        'état s\'affiche', (tester) async {
      await h.pump(tester);
      expect(find.text('Sources seules'), findsOneWidget);
      await openGuide(tester);
      expect(find.textContaining('un service tiers'), findsOneWidget);
      expect(find.text('Guide par défaut'), findsOneWidget);
      expect(find.text('Mettre à jour maintenant'), findsNothing);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        defaultGuideUrl,
      );

      await tester.tap(find.text('Guide par défaut'));
      await tester.pumpAndSettle();
      final store = h.screen.defaultGuide;
      expect(store.status.enabled, isTrue);
      expect(h.screen.epgImporter.defaults, hasLength(1));
      // Dans le dialogue et sous la ligne, derrière.
      expect(find.textContaining('Mise à jour… 0'), findsNWidgets(2));
      // PC : pas de réglage des données mobiles.
      expect(find.text('Autoriser les données mobiles'), findsNothing);

      h.screen.epgImporter.pendingDefault!.complete(
        const DefaultGuideImported(programmes: 12, etag: '"v1"'),
      );
      await tester.pumpAndSettle();
      expect(
        find.text("Mise à jour à l'instant · 12 programmes"),
        findsNWidgets(2),
      );

      await tester.tap(find.text('Fermer'));
      await tester.pumpAndSettle();
      expect(find.text('Par défaut'), findsOneWidget);
      expect(
        find.text("Mise à jour à l'instant · 12 programmes"),
        findsOneWidget,
        reason: 'état sous la ligne, sur PC',
      );
    });

    testWidgets('adresse modifiée : gardée à la fermeture', (tester) async {
      await h.pump(tester);
      await openGuide(tester);
      await tester.enterText(
        find.byType(TextField),
        'https://guide.example.test/autre.xml.gz',
      );
      await tester.tap(find.text('Fermer'));
      await tester.pumpAndSettle();
      expect(
        h.screen.defaultGuide.status.url,
        'https://guide.example.test/autre.xml.gz',
      );
    });

    testWidgets('échec : sa raison sous la ligne (PC)', (tester) async {
      // Mis à jour à l'instant : pas de nouvelle tentative au démarrage.
      h.screen.defaultGuide.status = DefaultGuideStatus(
        enabled: true,
        offered: true,
        updatedAt: testNow.toUtc(),
        failure: EpgImportFailure.storage,
      );
      await h.pump(tester);
      expect(find.text('Échec : enregistrement impossible'), findsOneWidget);
    });

    testWidgets('l\'éteindre efface le guide par défaut', (tester) async {
      h.screen.defaultGuide.status = DefaultGuideStatus(
        enabled: true,
        offered: true,
        updatedAt: testNow.toUtc(),
        programmeCount: 12,
      );
      await h.pump(tester);
      await openGuide(tester);
      await tester.tap(find.text('Guide par défaut'));
      await tester.pumpAndSettle();
      expect(h.screen.defaultGuide.status.enabled, isFalse);
      expect(h.screen.epgImporter.clears, 1);
    });

    testWidgets('mobile : données mobiles ; texte à 200 % sans '
        'débordement', (tester) async {
      h.screen.defaultGuide.status = const DefaultGuideStatus(
        enabled: true,
        offered: true,
      );
      await h.pump(tester, size: settingsPhone, textScale: 2);
      await tester.scrollUntilVisible(find.text('Guide des programmes'), 200);
      await openGuide(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Autoriser les données mobiles'), findsOneWidget);
      await tester.ensureVisible(find.text('Autoriser les données mobiles'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Autoriser les données mobiles'));
      await tester.pumpAndSettle();
      expect(h.screen.defaultGuide.status.mobileData, isTrue);
    });
  });

  group('Tailles lisibles', () {
    testWidgets('Mo et Ko, selon la langue', (tester) async {
      await tester.pumpWidget(
        verreHarness(
          Builder(
            builder: (context) {
              final l10n = AppLocalizations.of(context);
              return Text(
                [
                  formatBytes(312 * 1024 * 1024, l10n),
                  formatBytes((4.2 * 1024 * 1024).round(), l10n),
                  formatBytes(85 * 1024, l10n),
                  formatBytes(0, l10n),
                ].join(' | '),
              );
            },
          ),
        ),
      );
      expect(find.text('312 Mo | 4,2 Mo | 85 Ko | 0 Ko'), findsOneWidget);
    });
  });
}
