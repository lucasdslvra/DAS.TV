import 'dart:typed_data';

import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/v_progress.dart';
import 'package:dastv/core/design/widgets/v_toast.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:dastv/features/sources/domain/playlist_loader.dart';
import 'package:dastv/features/sources/presentation/add_source_screen.dart';
import 'package:dastv/features/sources/presentation/sources_providers.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import 'sources_fakes.dart';

const _url = 'http://playlist.example.test/user/pass/liste.m3u';

void main() {
  setUpAll(loadInter);

  late FakeSourceRepository repository;
  late FakeLoader loader;
  late FakeImporter importer;
  late int imported;
  late int closed;
  PickedPlaylistFile? picked;

  setUp(() {
    repository = FakeSourceRepository();
    loader = FakeLoader();
    importer = FakeImporter();
    imported = 0;
    closed = 0;
    picked = null;
  });
  tearDown(hideVToast);

  Future<void> pumpScreen(
    WidgetTester tester, {
    FormFactor formFactor = FormFactor.desktop,
    double textScale = 1,
    Locale locale = const Locale('fr'),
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
          playlistLoaderProvider.overrideWithValue(loader),
          playlistImporterProvider.overrideWithValue(importer),
          playlistFilePickerProvider.overrideWithValue(() async => picked),
        ],
        child: verreHarness(
          AddSourceScreen(
            onImported: () => imported++,
            onClose: () => closed++,
          ),
          formFactor: formFactor,
          textScale: textScale,
          locale: locale,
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

  Future<void> submitUrl(WidgetTester tester, String url) async {
    await tester.enterText(field('URL de la playlist'), url);
    await tester.ensureVisible(find.text('Ajouter'));
    await tester.tap(find.text('Ajouter'));
    await tester.pump();
  }

  Future<void> failDownload(
    WidgetTester tester,
    PlaylistImportFailure failure, {
    int? statusCode,
  }) async {
    await submitUrl(tester, _url);
    loader.last!.completer.completeError(
      PlaylistImportException(failure, statusCode: statusCode),
    );
    await tester.pump();
    await tester.pump();
  }

  group('URL valide : import puis liste (US01)', () {
    testWidgets('progression, toast de fin, liste des chaînes', (tester) async {
      await pumpScreen(tester);
      await submitUrl(tester, _url);

      // Téléchargement.
      expect(find.text('Téléchargement de la playlist…'), findsOneWidget);
      expect(find.byType(VProgress), findsOneWidget);
      expect(loader.requests.single.$1.toString(), _url);
      loader.onProgress!(500, 1000);
      await tester.pump();
      expect(
        tester.widget<VProgress>(find.byType(VProgress)).value,
        closeTo(0.15, 0.001),
      );

      // Analyse puis insertion.
      loader.last!.completer.complete(Uint8List(0));
      await tester.pump();
      await tester.pump();
      expect(find.text('Analyse de la playlist…'), findsOneWidget);
      final draft = importer.drafts.single;
      expect(draft.name, 'playlist.example.test', reason: 'nom proposé');
      expect(draft.url, _url, reason: 'stockée telle quelle (ADR 0002)');
      expect(importer.untitledName, 'Chaîne {n}');

      importer.onProgress!(const ImportParsed(10000));
      importer.onProgress!(const ImportInserted(5000, 10000));
      await tester.pump();
      expect(find.text('Enregistrement des chaînes…'), findsOneWidget);
      expect(find.textContaining('chaînes sur'), findsOneWidget);
      expect(
        tester.widget<VProgress>(find.byType(VProgress)).value,
        closeTo(0.675, 0.001),
      );
      expect(imported, 0);

      importer.pending!.complete(
        const ImportReport(
          sourceId: 1,
          channelCount: 3,
          hiddenVodCount: 6,
          ignoredCount: 1,
          duplicateCount: 1,
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(imported, 1);
      expect(
        find.text(
          'playlist.example.test : 3 chaînes importées · '
          '6 films et séries masqués · 2 entrées ignorées',
        ),
        findsOneWidget,
      );
      await tester.pump(vToastDuration);
      expect(find.byType(VToast), findsNothing);
    });

    testWidgets('nom, guide et en-têtes saisis transmis à la source', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tester.enterText(field('Nom de la source'), 'Maison');
      await tester.enterText(
        field('Guide des programmes (facultatif)'),
        'http://epg.example.test/guide.xml',
      );
      await tester.tap(find.text('Options avancées'));
      await tester.pump();
      await tester.enterText(field('User-Agent'), 'Lecteur-Test/1.0');
      await tester.enterText(field('Referer'), 'http://portail.example.test/');
      await submitUrl(tester, _url);

      expect(loader.requests.single.$2, 'Lecteur-Test/1.0');
      expect(loader.requests.single.$3, 'http://portail.example.test/');
      loader.last!.completer.complete(Uint8List(0));
      await tester.pump();
      await tester.pump();
      final draft = importer.drafts.single;
      expect(draft.name, 'Maison');
      expect(draft.epgUrl, 'http://epg.example.test/guide.xml');
      expect(draft.userAgent, 'Lecteur-Test/1.0');
      expect(draft.referer, 'http://portail.example.test/');
    });

    testWidgets('nom proposé déjà pris : suffixé « (2) »', (tester) async {
      repository = FakeSourceRepository(['playlist.example.test']);
      await pumpScreen(tester);
      await submitUrl(tester, _url);
      loader.last!.completer.complete(Uint8List(0));
      await tester.pump();
      await tester.pump();
      expect(importer.drafts.single.name, 'playlist.example.test (2)');
    });
  });

  group('Fichier local .m3u ou .m3u8 (US01)', () {
    testWidgets('choisi, lu puis importé', (tester) async {
      picked = pickedFile('maison.m3u8');
      await pumpScreen(tester);
      await tester.tap(find.text('Fichier local'));
      await tester.pump();
      expect(find.text('URL de la playlist'), findsNothing);

      await tester.tap(find.text('Choisir un fichier'));
      await tester.pump();
      expect(find.text('maison.m3u8'), findsOneWidget);

      await tester.tap(find.text('Ajouter'));
      await tester.pump();
      await tester.pump();
      expect(loader.requests, isEmpty, reason: 'aucun téléchargement');
      final draft = importer.drafts.single;
      expect(draft.name, 'maison');
      expect(draft.url, 'file:///maison.m3u8');
    });

    testWidgets('aucun fichier choisi : erreur, rien n\'est importé', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tester.tap(find.text('Fichier local'));
      await tester.pump();
      await tester.tap(find.text('Ajouter'));
      await tester.pump();
      expect(find.text('Choisissez un fichier .m3u ou .m3u8.'), findsOneWidget);
      expect(importer.drafts, isEmpty);
    });

    testWidgets('fichier illisible : erreur claire', (tester) async {
      picked = pickedFile('maison.m3u', unreadable: true);
      await pumpScreen(tester);
      await tester.tap(find.text('Fichier local'));
      await tester.pump();
      await tester.tap(find.text('Choisir un fichier'));
      await tester.pump();
      await tester.tap(find.text('Ajouter'));
      await tester.pump();
      await tester.pump();
      expect(
        find.text('Impossible de lire ce fichier. Choisissez-en un autre.'),
        findsOneWidget,
      );
    });

    testWidgets('fichier non M3U : message propre au fichier', (tester) async {
      picked = pickedFile('notes.txt');
      await pumpScreen(tester);
      await tester.tap(find.text('Fichier local'));
      await tester.pump();
      await tester.tap(find.text('Choisir un fichier'));
      await tester.pump();
      await tester.tap(find.text('Ajouter'));
      await tester.pump();
      await tester.pump();
      importer.pending!.completeError(
        const PlaylistImportException(PlaylistImportFailure.notM3u),
      );
      await tester.pump();
      await tester.pump();
      expect(
        find.textContaining('Vérifiez le fichier choisi.'),
        findsOneWidget,
      );
    });
  });

  group('Erreur claire, sans plantage (US01)', () {
    testWidgets('URL mal saisie : refusée avant tout appel', (tester) async {
      await pumpScreen(tester);
      await submitUrl(tester, 'playlist.example.test/liste.m3u');
      expect(
        find.text(
          'Saisissez une adresse qui commence par http:// ou https://.',
        ),
        findsOneWidget,
      );
      expect(loader.requests, isEmpty);
    });

    for (final (failure, status, message) in [
      (
        PlaylistImportFailure.unreachable,
        null,
        'Impossible de joindre le serveur. Vérifiez l\'URL ou réessayez.',
      ),
      (
        PlaylistImportFailure.notFound,
        404,
        'Playlist introuvable (code 404). Vérifiez l\'URL fournie par votre '
            'opérateur.',
      ),
      (
        PlaylistImportFailure.accessDenied,
        403,
        'Le serveur refuse l\'accès à la playlist (code 403). Vérifiez l\'URL '
            'fournie par votre opérateur.',
      ),
      (
        PlaylistImportFailure.serverError,
        500,
        'Le serveur a répondu par une erreur (code 500). Réessayez plus tard.',
      ),
    ]) {
      testWidgets('téléchargement en échec : ${failure.name}', (tester) async {
        await pumpScreen(tester);
        await failDownload(tester, failure, statusCode: status);
        expect(find.text(message), findsOneWidget);
        expect(find.byType(VProgress), findsNothing, reason: 'formulaire');
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('contenu non M3U : message de la maquette MO-02', (
      tester,
    ) async {
      await pumpScreen(tester);
      await submitUrl(tester, _url);
      loader.last!.completer.complete(Uint8List(0));
      await tester.pump();
      await tester.pump();
      importer.pending!.completeError(
        const PlaylistImportException(PlaylistImportFailure.notM3u),
      );
      await tester.pump();
      await tester.pump();
      expect(
        find.text(
          'Ce fichier n\'est pas une playlist M3U (pas d\'en-tête #EXTM3U). '
          'Vérifiez l\'URL fournie par votre opérateur.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('erreur corrigée : on peut réessayer', (tester) async {
      await pumpScreen(tester);
      await failDownload(tester, PlaylistImportFailure.unreachable);
      await submitUrl(tester, 'http://playlist.example.test/autre.m3u');
      expect(loader.requests, hasLength(2));
      expect(find.byType(VProgress), findsOneWidget);
    });

    testWidgets('nom déjà pris : erreur sous le nom (RG1)', (tester) async {
      repository = FakeSourceRepository(['Maison']);
      await pumpScreen(tester);
      await tester.enterText(field('Nom de la source'), 'maison');
      await submitUrl(tester, _url);
      await tester.pump();
      expect(
        find.text('Ce nom est déjà utilisé. Choisissez-en un autre.'),
        findsOneWidget,
      );
      expect(loader.requests, isEmpty);
    });

    testWidgets('annuler le téléchargement : retour au formulaire', (
      tester,
    ) async {
      await pumpScreen(tester);
      await submitUrl(tester, _url);
      await tester.tap(find.text('Annuler'));
      await tester.pump();
      await tester.pump();
      expect(loader.last!.cancelled, isTrue);
      expect(find.byType(VProgress), findsNothing);
      expect(find.text('URL de la playlist'), findsOneWidget);
      expect(find.textContaining('Impossible'), findsNothing);
    });

    testWidgets('pendant l\'analyse, l\'annulation est désactivée', (
      tester,
    ) async {
      await pumpScreen(tester);
      await submitUrl(tester, _url);
      loader.last!.completer.complete(Uint8List(0));
      await tester.pump();
      await tester.pump();
      await tester.tap(find.text('Annuler'));
      await tester.pump();
      expect(find.text('Analyse de la playlist…'), findsOneWidget);
    });
  });

  group('Mise en page (maquettes PC-02 et MO-02)', () {
    testWidgets('« Options avancées » : survol dans la carte, sans débord', (
      tester,
    ) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await pumpScreen(tester);
      final header = find.text('Options avancées');
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(header));
      await tester.pumpAndSettle();

      final transform = tester.widget<Transform>(
        find.ancestor(of: header, matching: find.byType(Transform)).first,
      );
      expect(transform.transform.getMaxScaleOnAxis(), 1);
      final box = tester.widget<Container>(
        find.ancestor(of: header, matching: find.byType(Container)).first,
      );
      expect(
        (box.decoration! as BoxDecoration).color,
        VerreTheme.dark.colors.surface2,
      );
    });

    testWidgets('PC : titre, « Votre source », Annuler et Ajouter', (
      tester,
    ) async {
      await pumpScreen(tester);
      expect(find.text('Ajouter une source'), findsOneWidget);
      expect(find.text('Votre source'), findsOneWidget);
      expect(find.text('Playlist M3U'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Retour'));
      expect(closed, 1);
    });

    testWidgets('mobile : barre « Annuler · Nouvelle source · Ajouter »', (
      tester,
    ) async {
      await pumpScreen(tester, formFactor: FormFactor.mobile);
      expect(find.text('Nouvelle source'), findsOneWidget);
      expect(find.text('Votre source'), findsNothing);
      await tester.tap(find.text('Annuler'));
      expect(closed, 1);
      await submitUrl(tester, _url);
      expect(loader.requests, hasLength(1));
    });

    testWidgets('anglais', (tester) async {
      await pumpScreen(tester, locale: const Locale('en'));
      expect(find.text('Your source'), findsOneWidget);
      expect(find.text('M3U playlist'), findsOneWidget);
    });

    for (final formFactor in [FormFactor.mobile, FormFactor.desktop]) {
      testWidgets('texte à 200 % sans débordement (${formFactor.name})', (
        tester,
      ) async {
        await pumpScreen(tester, formFactor: formFactor, textScale: 2);
        await tester.tap(find.text('Options avancées'));
        await tester.pump();
        expect(tester.takeException(), isNull);
        await submitUrl(tester, _url);
        loader.onProgress!(1200000, null);
        await tester.pump();
        expect(tester.takeException(), isNull);
      });
    }
  });
}
