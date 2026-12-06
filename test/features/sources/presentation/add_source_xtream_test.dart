import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_chips.dart';
import 'package:dastv/core/design/widgets/v_progress.dart';
import 'package:dastv/core/design/widgets/v_toast.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:dastv/features/sources/domain/xtream_importer.dart';
import 'package:dastv/features/sources/presentation/add_source_controller.dart';
import 'package:dastv/features/sources/presentation/add_source_screen.dart';
import 'package:dastv/features/sources/presentation/sources_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import 'sources_fakes.dart';

const _server = 'fournisseur.example.test:8080';
const _username = 'lecteur42';
const _password = 'Mdp-Secret_9';

/// Onglet Xtream Codes de l'ajout de source (US05 ; PC-02, MO-02).
void main() {
  setUpAll(loadInter);

  late FakeSourceRepository repository;
  late FakeXtreamImporter xtream;
  late int imported;

  setUp(() {
    repository = FakeSourceRepository();
    xtream = FakeXtreamImporter();
    imported = 0;
  });
  tearDown(hideVToast);

  Future<void> pumpScreen(
    WidgetTester tester, {
    FormFactor formFactor = FormFactor.desktop,
    double textScale = 1,
    AddSourceMode initialMode = AddSourceMode.xtream,
  }) async {
    setSurface(
      tester,
      formFactor == FormFactor.mobile
          ? const Size(390, 844)
          : const Size(1280, 900),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sourceRepositoryProvider.overrideWithValue(repository),
          playlistLoaderProvider.overrideWithValue(FakeLoader()),
          playlistImporterProvider.overrideWithValue(FakeImporter()),
          xtreamImporterProvider.overrideWithValue(xtream),
          playlistFilePickerProvider.overrideWithValue(() async => null),
        ],
        child: verreHarness(
          AddSourceScreen(
            initialMode: initialMode,
            onImported: () => imported++,
            onClose: () {},
          ),
          formFactor: formFactor,
          textScale: textScale,
          center: false,
        ),
      ),
    );
    await tester.pump();
  }

  Finder field(String label) => find.descendant(
    of: find
        .ancestor(of: find.text(label), matching: find.byType(Column))
        .first,
    matching: find.byType(TextField),
  );

  /// Texte d'aide ou d'erreur sous le champ [label].
  Finder under(String label, String message) => find.descendant(
    of: find
        .ancestor(of: find.text(label), matching: find.byType(Column))
        .first,
    matching: find.text(message),
  );

  Future<void> fill(
    WidgetTester tester, {
    String server = _server,
    String username = _username,
    String password = _password,
  }) async {
    await tester.enterText(field('Serveur'), server);
    await tester.enterText(field('Identifiant'), username);
    await tester.enterText(field('Mot de passe'), password);
  }

  Future<void> connect(
    WidgetTester tester, {
    String label = 'Se connecter',
  }) async {
    await tester.ensureVisible(find.text(label));
    await tester.tap(find.text(label));
    await tester.pump();
    await tester.pump();
  }

  Future<void> fail(WidgetTester tester, PlaylistImportException error) async {
    xtream.pending!.completeError(error);
    await tester.pump();
    await tester.pump();
  }

  group('Formulaire (PC-02)', () {
    testWidgets('serveur, identifiant, mot de passe masqué, coffre', (
      tester,
    ) async {
      await pumpScreen(tester, initialMode: AddSourceMode.url);
      expect(find.text('Serveur'), findsNothing);
      await tester.tap(find.text('Xtream Codes'));
      await tester.pump();

      expect(tester.widget<VSegmented>(find.byType(VSegmented)).labels, [
        'Playlist M3U',
        'Xtream Codes',
        'Fichier local',
      ]);
      expect(find.text('Serveur'), findsOneWidget);
      expect(find.text('Identifiant'), findsOneWidget);
      expect(
        tester.widget<TextField>(field('Mot de passe')).obscureText,
        isTrue,
      );
      expect(
        find.text(
          'Les identifiants restent sur cet appareil, dans le coffre '
          'sécurisé du système.',
        ),
        findsOneWidget,
      );
      expect(
        find.text('Laissez vide pour utiliser le guide fourni par le serveur.'),
        findsOneWidget,
      );
      expect(find.text('Se connecter'), findsOneWidget);
      // Identifiant et mot de passe côte à côte.
      expect(
        tester.getRect(field('Identifiant')).top,
        tester.getRect(field('Mot de passe')).top,
      );
    });

    testWidgets('champs vides : quoi saisir, sans appel au serveur', (
      tester,
    ) async {
      await pumpScreen(tester);
      await connect(tester);
      expect(
        find.text(
          'Saisissez l\'adresse du serveur, par exemple '
          'http://fournisseur.exemple:8080.',
        ),
        findsOneWidget,
      );
      expect(
        find.text('Saisissez l\'identifiant fourni par votre opérateur.'),
        findsOneWidget,
      );
      expect(
        find.text('Saisissez le mot de passe fourni par votre opérateur.'),
        findsOneWidget,
      );
      expect(xtream.drafts, isEmpty);
    });
  });

  group(
    'Identifiants invalides : erreur renvoyée par le serveur (critère 1)',
    () {
      testWidgets('message du serveur affiché sous le mot de passe', (
        tester,
      ) async {
        await pumpScreen(tester);
        await fill(tester);
        await connect(tester);
        await fail(
          tester,
          const PlaylistImportException(
            PlaylistImportFailure.rejected,
            serverMessage: 'Abonnement suspendu, contactez le service client.',
          ),
        );
        expect(
          under(
            'Mot de passe',
            'Abonnement suspendu, contactez le service client.',
          ),
          findsOneWidget,
        );
        expect(imported, 0);
        // Corriger la saisie efface l'erreur.
        await tester.enterText(field('Mot de passe'), 'autre');
        await tester.pump();
        expect(
          find.text('Abonnement suspendu, contactez le service client.'),
          findsNothing,
        );
      });

      testWidgets('sans message : « Identifiant ou mot de passe refusé par le '
          'serveur. »', (tester) async {
        await pumpScreen(tester);
        await fill(tester);
        await connect(tester);
        await fail(
          tester,
          const PlaylistImportException(PlaylistImportFailure.rejected),
        );
        expect(
          under(
            'Mot de passe',
            'Identifiant ou mot de passe refusé par le serveur.',
          ),
          findsOneWidget,
        );
      });

      testWidgets('serveur injoignable ou pas Xtream : sous le serveur', (
        tester,
      ) async {
        await pumpScreen(tester);
        await fill(tester);
        await connect(tester);
        await fail(
          tester,
          const PlaylistImportException(PlaylistImportFailure.notXtream),
        );
        expect(
          under(
            'Serveur',
            'Ce serveur ne répond pas comme un serveur Xtream Codes. Vérifiez '
                'l\'adresse fournie par votre opérateur.',
          ),
          findsOneWidget,
        );

        await connect(tester);
        await fail(
          tester,
          const PlaylistImportException(PlaylistImportFailure.unreachable),
        );
        expect(
          under(
            'Serveur',
            'Impossible de joindre le serveur. Vérifiez l\'URL ou réessayez.',
          ),
          findsOneWidget,
        );
      });

      testWidgets('coffre inaccessible : quoi faire', (tester) async {
        await pumpScreen(tester);
        await fill(tester);
        await connect(tester);
        await fail(
          tester,
          const PlaylistImportException(PlaylistImportFailure.vault),
        );
        expect(
          find.text(
            'Impossible d\'utiliser le coffre sécurisé du système. '
            'Déverrouillez-le, puis réessayez.',
          ),
          findsOneWidget,
        );
      });
    },
  );

  group('Connexion réussie', () {
    testWidgets(
      'serveur normalisé, identifiants, étapes, toast avec le guide',
      (tester) async {
        await pumpScreen(tester);
        await fill(tester, username: ' $_username ');
        await connect(tester);

        final draft = xtream.drafts.single;
        expect(draft.name, 'fournisseur.example.test', reason: 'nom proposé');
        expect(draft.server.toString(), 'http://fournisseur.example.test:8080');
        expect(
          draft.credentials,
          const SourceCredentials(username: _username, password: _password),
        );
        expect(draft.epgUrl, isNull);
        expect('$draft', isNot(contains(_password)));

        expect(find.text('Connexion au serveur…'), findsOneWidget);
        xtream.onProgress!(
          const XtreamImportProgress(XtreamImportStep.catalog, 0.2),
        );
        await tester.pump();
        expect(find.text('Téléchargement des chaînes…'), findsOneWidget);
        xtream.onProgress!(
          const XtreamImportProgress(
            XtreamImportStep.inserting,
            0.5,
            inserted: 500,
            total: 3410,
          ),
        );
        await tester.pump();
        expect(find.text('Enregistrement des chaînes…'), findsOneWidget);
        expect(
          tester.widget<VProgress>(find.byType(VProgress)).value,
          closeTo(0.5, 0.001),
        );
        xtream.onProgress!(
          const XtreamImportProgress(XtreamImportStep.guide, 0.9),
        );
        await tester.pump();
        expect(
          find.text('Téléchargement du guide des programmes…'),
          findsOneWidget,
        );

        xtream.pending!.complete(
          const ImportReport(
            sourceId: 1,
            channelCount: 3,
            guide: GuideOutcome.imported(120),
          ),
        );
        await tester.pump();
        await tester.pump();
        expect(imported, 1);
        expect(
          find.text(
            'fournisseur.example.test : 3 chaînes importées · '
            'guide : 120 programmes',
          ),
          findsOneWidget,
        );
        await tester.pump(vToastDuration);
      },
    );

    testWidgets('guide en échec : signalé dans le toast', (tester) async {
      await pumpScreen(tester);
      await fill(tester);
      await connect(tester);
      xtream.pending!.complete(
        const ImportReport(
          sourceId: 1,
          channelCount: 3,
          guide: GuideOutcome.failed(),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.textContaining('guide indisponible'), findsOneWidget);
      await tester.pump(vToastDuration);
    });

    testWidgets('Annuler pendant la connexion : retour au formulaire', (
      tester,
    ) async {
      await pumpScreen(tester);
      await fill(tester);
      await connect(tester);
      await tester.tap(find.text('Annuler'));
      await tester.pump();
      await tester.pump();
      expect(xtream.cancellation!.isCancelled, isTrue);
      expect(find.text('Serveur'), findsOneWidget);
      expect(find.byType(VProgress), findsNothing);
    });
  });

  group('Mobile (MO-02)', () {
    testWidgets('segments courts, « Ajouter », note du trousseau', (
      tester,
    ) async {
      await pumpScreen(tester, formFactor: FormFactor.mobile);
      expect(tester.widget<VSegmented>(find.byType(VSegmented)).labels, [
        'M3U',
        'Xtream',
        'Fichier',
      ]);
      expect(
        find.text(
          'Les identifiants restent sur ce téléphone, dans le trousseau '
          'sécurisé.',
        ),
        findsOneWidget,
      );
      // Identifiant et mot de passe l'un sous l'autre.
      expect(
        tester.getRect(field('Mot de passe')).top,
        greaterThan(tester.getRect(field('Identifiant')).bottom),
      );
      await fill(tester);
      await tester.tap(find.text('Ajouter'));
      await tester.pump();
      expect(xtream.drafts, hasLength(1));
    });
  });

  for (final formFactor in [FormFactor.desktop, FormFactor.mobile]) {
    testWidgets('texte à 200 % sans débordement (${formFactor.name})', (
      tester,
    ) async {
      await pumpScreen(tester, formFactor: formFactor, textScale: 2);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Mot de passe'));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }
}
