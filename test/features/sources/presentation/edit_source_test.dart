import 'dart:convert';

import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/security/secure_vault.dart';
import 'package:dastv/features/sources/data/drift_playlist_importer.dart';
import 'package:dastv/features/sources/data/drift_source_repository.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:dastv/features/sources/domain/source.dart';
import 'package:dastv/features/sources/domain/source_naming.dart';
import 'package:dastv/features/sources/presentation/edit_source_screen.dart';
import 'package:dastv/features/sources/presentation/sources_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  group('Formulaire Modifier', () {
    late FakeSourceRepository repository;
    late FakeLoader loader;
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
}
