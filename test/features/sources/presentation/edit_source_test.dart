import 'dart:convert';

import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/security/secure_vault.dart';
import 'package:dastv/features/epg/domain/epg_importer.dart';
import 'package:dastv/features/epg/presentation/epg_providers.dart';
import 'package:dastv/features/sources/data/drift_playlist_importer.dart';
import 'package:dastv/features/sources/data/drift_source_repository.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:dastv/features/sources/domain/source.dart';
import 'package:dastv/features/sources/domain/source_naming.dart';
import 'package:dastv/features/sources/presentation/edit_source_screen.dart';
import 'package:dastv/features/sources/presentation/sources_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import 'sources_fakes.dart';

const _playlist = '''
#EXTM3U
#EXTINF:-1,Canal Nord
http://stream.example.test/1.ts
''';

/// Champ de saisie de libellé [label].
Finder _field(String label) => find.descendant(
  of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first,
  matching: find.byType(TextField),
);

/// Texte saisi dans le champ [label].
String _value(WidgetTester tester, String label) =>
    tester.widget<TextField>(_field(label)).controller!.text;

/// US11 : « Modifier » change le nom (refusé s'il est déjà pris), l'URL,
/// l'URL du guide et les en-têtes User-Agent / Referer.
void main() {
  group('Modifier en base (RG1)', () {
    late AppDatabase db;
    late DriftSourceRepository sources;
    late int maison;

    Future<int> import(String name) async =>
        (await DriftPlaylistImporter(db).importNewSource(
          draft: M3uSourceDraft(name: name, url: 'http://$name.example.test/'),
          bytes: utf8.encode(_playlist),
          untitledName: 'Chaîne {n}',
        )).sourceId;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      sources = DriftSourceRepository(db, SecureVault());
      maison = await import('Maison');
      await import('Bureau');
    });
    tearDown(() => db.close());

    test('enregistre nom, URL, guide et en-têtes', () async {
      await sources.update(
        maison,
        const SourceEdit(
          name: 'Salon',
          url: 'http://playlist.example.test/salon.m3u',
          epgUrl: 'http://guide.example.test/salon.xml',
          userAgent: 'Lecteur-Test/2.0',
          referer: 'http://portail.example.test/',
        ),
      );
      final source = (await sources.find(maison))!;
      expect(source.name, 'Salon');
      expect(source.url, 'http://playlist.example.test/salon.m3u');
      expect(source.epgUrl, 'http://guide.example.test/salon.xml');
      expect(source.userAgent, 'Lecteur-Test/2.0');
      expect(source.referer, 'http://portail.example.test/');
      expect(source.channelCount, 1);

      // Champs facultatifs vidés.
      await sources.update(
        maison,
        const SourceEdit(name: 'Salon', url: 'http://salon.example.test/'),
      );
      final cleared = (await sources.find(maison))!;
      expect(cleared.epgUrl, isNull);
      expect(cleared.userAgent, isNull);
      expect(cleared.referer, isNull);
    });

    test('nom pris par une autre source, casse ignorée : refusé', () async {
      await expectLater(
        sources.update(
          maison,
          const SourceEdit(name: 'BUREAU', url: 'http://maison.example.test/'),
        ),
        throwsA(isA<SourceNameTakenException>()),
      );
      expect((await sources.find(maison))!.name, 'Maison');
    });

    test('garder son nom, ou en changer la casse : accepté', () async {
      await sources.update(
        maison,
        const SourceEdit(name: 'Maison', url: 'http://maison.example.test/'),
      );
      await sources.update(
        maison,
        const SourceEdit(name: 'MAISON', url: 'http://maison.example.test/'),
      );
      expect((await sources.find(maison))!.name, 'MAISON');
    });

    test('URL ou en-têtes changés : à rafraîchir ; nom ou guide seuls : '
        'non', () async {
      final source = (await sources.find(maison))!;
      SourceEdit edit({
        String url = 'http://Maison.example.test/',
        String? userAgent,
        String? epgUrl,
      }) => SourceEdit(
        name: 'Autre',
        url: url,
        userAgent: userAgent,
        epgUrl: epgUrl,
      );
      expect(source.url, 'http://Maison.example.test/');
      expect(
        edit(epgUrl: 'http://guide.example.test/').changesDownload(source),
        isFalse,
      );
      expect(
        edit(url: 'http://autre.example.test/').changesDownload(source),
        isTrue,
      );
      expect(
        edit(userAgent: 'Lecteur-Test/2.0').changesDownload(source),
        isTrue,
      );
    });
  });

  group('Modifier en base : identifiants Xtream (US05, RG6)', () {
    late AppDatabase db;
    late SecureVault vault;
    late DriftSourceRepository sources;
    late int id;

    SourceEdit edit({
      String name = 'Fournisseur',
      String? username,
      String? newPassword,
    }) => SourceEdit(
      name: name,
      url: 'http://fournisseur.example.test:8080',
      username: username,
      newPassword: newPassword,
    );

    setUp(() async {
      FlutterSecureStorage.setMockInitialValues({});
      db = AppDatabase(NativeDatabase.memory());
      vault = SecureVault();
      sources = DriftSourceRepository(db, vault);
      id = await db
          .into(db.sources)
          .insert(
            SourcesCompanion.insert(
              nom: 'Fournisseur',
              type: SourceKind.xtream,
              url: 'http://fournisseur.example.test:8080',
            ),
          );
    });
    tearDown(() => db.close());

    test('identifiant changé sans mot de passe : celui du coffre est '
        'gardé', () async {
      await vault.write(
        id,
        const SourceCredentials(
          username: 'lecteur42',
          password: 'Mdp-Secret_9',
        ),
      );
      await sources.update(id, edit(username: 'lecteur43'));
      final stored = (await vault.read(id))!;
      expect((stored.username, stored.password), ('lecteur43', 'Mdp-Secret_9'));
      expect(await sources.xtreamUsername(id), 'lecteur43');
    });

    test('coffre vide et pas de mot de passe : credentialsMissing, le reste '
        'est enregistré', () async {
      await expectLater(
        sources.update(id, edit(name: 'Salon', username: 'lecteur42')),
        throwsA(
          isA<PlaylistImportException>().having(
            (e) => e.failure,
            'failure',
            PlaylistImportFailure.credentialsMissing,
          ),
        ),
      );
      expect(await vault.read(id), isNull);
      expect((await sources.find(id))!.name, 'Salon');
    });
  });

  group('Formulaire Modifier', () {
    late FakeSourceRepository repository;
    late FakeLoader loader;
    late FakeEpgImporter epg;
    PickedGuideFile? pickedGuideFile;
    var done = 0;

    Future<void> pump(
      WidgetTester tester, {
      int sourceId = 1,
      FormFactor formFactor = FormFactor.desktop,
      double textScale = 1,
    }) async {
      setSurface(
        tester,
        formFactor == FormFactor.mobile
            ? const Size(390, 844)
            : const Size(1440, 900),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sourceRepositoryProvider.overrideWithValue(repository),
            playlistLoaderProvider.overrideWithValue(loader),
            playlistImporterProvider.overrideWithValue(FakeImporter()),
            epgImporterProvider.overrideWithValue(epg),
            guideFilePickerProvider.overrideWithValue(
              () async => pickedGuideFile,
            ),
          ],
          child: verreHarness(
            EditSourceScreen(sourceId: sourceId, onDone: () => done++),
            formFactor: formFactor,
            textScale: textScale,
            center: false,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> save(WidgetTester tester) async {
      await tester.ensureVisible(find.text('Enregistrer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();
    }

    setUp(() {
      done = 0;
      loader = FakeLoader();
      epg = FakeEpgImporter();
      pickedGuideFile = null;
      repository = FakeSourceRepository.withSources([
        Source(
          id: 1,
          name: 'Maison',
          type: SourceType.m3u,
          url: 'http://playlist.example.test/maison.m3u',
          epgUrl: 'http://guide.example.test/maison.xml',
          referer: 'http://portail.example.test/',
          active: true,
          channelCount: 24,
          updatedAt: DateTime.now().toUtc(),
        ),
        fakeSource(2, 'Bureau'),
        fakeSource(3, 'Chalet', url: localFileSourceUrl('chalet.m3u')),
        fakeSource(
          4,
          'Atelier',
          epgUrl: localFileSourceUrl('guide-atelier.xml'),
        ),
      ]);
    });

    testWidgets('pré-rempli ; options avancées ouvertes si un en-tête est '
        'défini', (tester) async {
      await pump(tester);
      expect(find.text('Modifier la source'), findsOneWidget);
      expect(_value(tester, 'Nom de la source'), 'Maison');
      expect(
        _value(tester, 'URL de la playlist'),
        'http://playlist.example.test/maison.m3u',
      );
      expect(
        _value(tester, 'Guide des programmes (facultatif)'),
        'http://guide.example.test/maison.xml',
      );
      expect(_value(tester, 'User-Agent'), '');
      expect(_value(tester, 'Referer'), 'http://portail.example.test/');
    });

    testWidgets('nom déjà pris : refusé, message sous le nom', (tester) async {
      await pump(tester);
      await tester.enterText(_field('Nom de la source'), 'bureau');
      await save(tester);
      expect(
        find.text('Ce nom est déjà utilisé. Choisissez-en un autre.'),
        findsOneWidget,
      );
      expect(done, 0);
      expect(repository.sources.first.name, 'Maison');
      // Corriger efface le message.
      await tester.enterText(_field('Nom de la source'), 'Salon');
      await tester.pump();
      expect(
        find.text('Ce nom est déjà utilisé. Choisissez-en un autre.'),
        findsNothing,
      );
    });

    testWidgets('renommer seulement : enregistré, sans rafraîchissement', (
      tester,
    ) async {
      await pump(tester);
      await tester.enterText(_field('Nom de la source'), 'Salon');
      await save(tester);
      expect(repository.sources.first.name, 'Salon');
      expect(repository.sources.first.referer, 'http://portail.example.test/');
      expect(loader.requests, isEmpty);
      expect(done, 1);
      expect(find.text('« Salon » enregistrée'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('nouvelle URL et nouveaux en-têtes : enregistrés, puis la '
        'source se rafraîchit', (tester) async {
      await pump(tester);
      await tester.enterText(
        _field('URL de la playlist'),
        'http://playlist.example.test/salon.m3u',
      );
      await tester.enterText(_field('User-Agent'), 'Lecteur-Test/2.0');
      await tester.enterText(_field('Referer'), '');
      await save(tester);

      final saved = repository.sources.first;
      expect(saved.url, 'http://playlist.example.test/salon.m3u');
      expect(saved.userAgent, 'Lecteur-Test/2.0');
      expect(saved.referer, isNull);
      expect(saved.epgUrl, 'http://guide.example.test/maison.xml');
      expect(loader.requests.single, (
        Uri.parse('http://playlist.example.test/salon.m3u'),
        'Lecteur-Test/2.0',
        null,
      ));
      expect(done, 1);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('URL invalide : refusée', (tester) async {
      await pump(tester);
      await tester.enterText(_field('URL de la playlist'), 'playlist.m3u');
      await save(tester);
      expect(
        find.text(
          'Saisissez une adresse qui commence par http:// ou https://.',
        ),
        findsOneWidget,
      );
      expect(repository.calls, isEmpty);
    });

    testWidgets('fichier local : pas d\'URL à modifier', (tester) async {
      await pump(tester, sourceId: 3);
      expect(find.text('URL de la playlist'), findsNothing);
      expect(find.text('chalet.m3u'), findsOneWidget);
      expect(
        find.text('Rafraîchissez la source pour choisir un autre fichier.'),
        findsOneWidget,
      );
      await save(tester);
      expect(repository.sources[2].url, 'file:///chalet.m3u');
      expect(done, 1);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('guide choisi sur l\'appareil (US04) : enregistré par son '
        'nom, puis importé', (tester) async {
      await pump(tester);
      pickedGuideFile = pickedGuide;
      await tester.ensureVisible(find.text('Choisir un fichier…'));
      await tester.tap(find.text('Choisir un fichier…'));
      await tester.pump();
      expect(find.text('guide-maison.xml'), findsOneWidget);
      await save(tester);

      expect(repository.sources.first.epgUrl, 'file:///guide-maison.xml');
      expect(epg.files.single, (1, pickedGuide.path));
      expect(loader.requests, isEmpty, reason: 'la playlist reste en place');
      expect(done, 1);
      epg.pending!.complete(42);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('guide local actuel : son nom affiché ; enregistrer sans '
        'rien changer ne le relit pas', (tester) async {
      await pump(tester, sourceId: 4);
      expect(find.text('guide-atelier.xml'), findsOneWidget);
      expect(_field('Guide des programmes (facultatif)'), findsNothing);
      await save(tester);
      expect(repository.sources[3].epgUrl, 'file:///guide-atelier.xml');
      expect(epg.files, isEmpty);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('« Retirer » le guide local : champ URL vide, guide '
        'effacé', (tester) async {
      await pump(tester, sourceId: 4);
      await tester.tap(find.text('Retirer'));
      await tester.pump();
      expect(_value(tester, 'Guide des programmes (facultatif)'), '');
      await save(tester);
      expect(repository.sources[3].epgUrl, isNull);
      expect(epg.files, isEmpty);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('source introuvable : retour', (tester) async {
      await pump(tester, sourceId: 42);
      expect(done, 1);
    });

    testWidgets('mobile : Annuler et Enregistrer dans la barre', (
      tester,
    ) async {
      await pump(tester, formFactor: FormFactor.mobile);
      await tester.tap(find.text('Annuler'));
      expect(done, 1);
      expect(repository.calls, isEmpty);
    });

    for (final formFactor in [FormFactor.desktop, FormFactor.mobile]) {
      testWidgets('texte à 200 % sans débordement (${formFactor.name})', (
        tester,
      ) async {
        await pump(tester, formFactor: formFactor, textScale: 2);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Formulaire Modifier : compte Xtream (US05)', () {
    late FakeSourceRepository repository;
    late FakeXtreamImporter xtream;
    var done = 0;

    Future<void> pump(WidgetTester tester) async {
      setSurface(tester, const Size(1440, 900));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sourceRepositoryProvider.overrideWithValue(repository),
            playlistLoaderProvider.overrideWithValue(FakeLoader()),
            playlistImporterProvider.overrideWithValue(FakeImporter()),
            xtreamImporterProvider.overrideWithValue(xtream),
          ],
          child: verreHarness(
            EditSourceScreen(sourceId: 1, onDone: () => done++),
            center: false,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> save(WidgetTester tester) async {
      await tester.ensureVisible(find.text('Enregistrer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();
    }

    setUp(() {
      done = 0;
      xtream = FakeXtreamImporter();
      repository = FakeSourceRepository.withSources([
        fakeSource(1, 'Fournisseur', type: SourceType.xtream),
      ])..usernames[1] = 'lecteur42';
    });

    testWidgets(
      'serveur et identifiant préremplis, mot de passe « Inchangé »',
      (tester) async {
        await pump(tester);
        expect(
          _value(tester, 'Serveur'),
          'http://fournisseur.example.test:8080',
        );
        expect(_value(tester, 'Identifiant'), 'lecteur42');
        expect(_value(tester, 'Mot de passe'), '');
        expect(find.text('Inchangé'), findsOneWidget);
        expect(
          find.text('Laissez vide pour garder le mot de passe actuel.'),
          findsOneWidget,
        );
        expect(find.text('URL de la playlist'), findsNothing);
      },
    );

    testWidgets('renommer seulement : identifiants non touchés, sans '
        'rafraîchissement', (tester) async {
      await pump(tester);
      await tester.enterText(_field('Nom de la source'), 'Salon');
      await save(tester);
      final edit = repository.edits.single;
      expect(edit.name, 'Salon');
      expect(edit.username, isNull);
      expect(edit.newPassword, isNull);
      expect(xtream.refreshes, isEmpty);
      expect(done, 1);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('nouveau mot de passe : enregistré, puis la source se '
        'rafraîchit', (tester) async {
      await pump(tester);
      await tester.enterText(_field('Mot de passe'), 'Nouveau-Mdp_7');
      await save(tester);
      final edit = repository.edits.single;
      expect(edit.username, 'lecteur42');
      expect(edit.newPassword, 'Nouveau-Mdp_7');
      expect(edit.url, 'http://fournisseur.example.test:8080');
      expect(xtream.refreshes, [1]);
      expect(done, 1);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('serveur saisi avec player_api.php : normalisé', (
      tester,
    ) async {
      await pump(tester);
      await tester.enterText(
        _field('Serveur'),
        'autre.example.test:8000/player_api.php?username=x',
      );
      await save(tester);
      expect(repository.edits.single.url, 'http://autre.example.test:8000');
      expect(xtream.refreshes, [1]);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('identifiants absents du coffre : mot de passe obligatoire', (
      tester,
    ) async {
      repository.usernames.clear();
      await pump(tester);
      expect(_value(tester, 'Identifiant'), '');
      expect(find.text('Inchangé'), findsNothing);
      expect(
        find.text(
          'Les identifiants de cette source ne sont plus sur cet appareil. '
          'Saisissez-les de nouveau.',
        ),
        findsOneWidget,
      );
      await save(tester);
      expect(repository.calls, isEmpty);
      expect(done, 0);

      await tester.enterText(_field('Identifiant'), 'lecteur42');
      await tester.enterText(_field('Mot de passe'), 'Mdp-Secret_9');
      await save(tester);
      final edit = repository.edits.single;
      expect(edit.username, 'lecteur42');
      expect(edit.newPassword, 'Mdp-Secret_9');
      expect(xtream.refreshes, [1]);
      expect(done, 1);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });
  });
}
