import 'dart:convert';
import 'dart:typed_data';

import 'package:dastv/core/design/widgets/v_toast.dart';
import 'package:dastv/core/design/widgets/v_tv_keyboard.dart';
import 'package:dastv/core/design/widgets/v_tv_pairing.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:dastv/features/sources/presentation/add_source_screen.dart';
import 'package:dastv/features/tv_pairing/domain/pairing_session.dart';
import 'package:dastv/features/tv_pairing/domain/pairing_submission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import 'pairing_test_bed.dart';

const _playlist = 'http://fournisseur.exemple/liste.m3u';

void main() {
  setUpAll(loadInter);
  tearDown(hideVToast);

  late PairingTestBed bed;
  late int imported;
  late int closed;

  setUp(() {
    bed = PairingTestBed();
    imported = 0;
    closed = 0;
  });

  Widget screen({AddSourceTvView view = AddSourceTvView.pairing}) =>
      AddSourceScreen(
        initialTvView: view,
        onImported: () => imported++,
        onClose: () => closed++,
      );

  VTvPairing pairing(WidgetTester tester) =>
      tester.widget<VTvPairing>(find.byType(VTvPairing));

  group('Écran « Ajouter une source » de la TV', () {
    testWidgets('affiche le QR code et l\'adresse en clair, avec le code', (
      tester,
    ) async {
      await bed.pump(tester, screen());
      final session = bed.host.session!;
      expect(bed.host.running, isTrue);
      expect(
        pairing(tester).qrData,
        'http://192.168.1.42:8080/pair?t=${session.token}',
      );
      expect(find.text('http://192.168.1.42:8080'), findsOneWidget);
      expect(find.text(formatPairingCode(session.code)), findsOneWidget);
      expect(find.text('Depuis votre téléphone'), findsOneWidget);
      expect(find.bySemanticsLabel('QR code de jumelage'), findsOneWidget);
      // La page du téléphone est dans la langue de la TV.
      expect(bed.host.texts!.languageCode, 'fr');
    });

    testWidgets('source envoyée : progression, toast, puis la TV ouvre la '
        'source et arrête le serveur (RG12)', (tester) async {
      await bed.pump(tester, screen());
      final outcome = bed.host.submit(
        const M3uPairingSubmission(url: _playlist),
      );
      await tester.pump();
      expect(bed.loader.requests.single.$1, Uri.parse(_playlist));
      expect(find.text('Téléchargement de la playlist…'), findsOneWidget);

      bed.loader.last!.completer.complete(
        Uint8List.fromList(utf8.encode('#EXTM3U\n')),
      );
      await tester.pump();
      await tester.pump();
      bed.importer.pending!.complete(
        const ImportReport(sourceId: 1, channelCount: 12),
      );
      await tester.pump();
      await tester.pump();

      final added = await outcome as PairingAdded;
      expect(added.summary, contains('12'));
      expect(imported, 1);
      expect(find.byType(VToast), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 10));
      expect(bed.host.closes, 1);
      expect(bed.host.running, isFalse);
      hideVToast();
    });

    testWidgets('mêmes contrôles que la saisie manuelle (RG14)', (
      tester,
    ) async {
      await bed.pump(tester, screen());
      final m3u = await bed.host.submit(
        const M3uPairingSubmission(url: 'pas une adresse'),
      );
      expect(
        (m3u as PairingInvalidFields).errors[PairingField.url],
        'Saisissez une adresse qui commence par http:// ou https://.',
      );
      final xtream = await bed.host.submit(
        const XtreamPairingSubmission(
          server: 'http://fournisseur.exemple:8080',
          username: ' ',
          password: '',
        ),
      );
      expect((xtream as PairingInvalidFields).errors.keys, {
        PairingField.username,
        PairingField.password,
      });
      expect(bed.loader.requests, isEmpty);
      expect(bed.xtream.drafts, isEmpty);
    });

    testWidgets('compte Xtream envoyé : même connexion que la saisie (US05)', (
      tester,
    ) async {
      await bed.pump(tester, screen());
      final outcome = bed.host.submit(
        const XtreamPairingSubmission(
          server: 'http://fournisseur.exemple:8080',
          username: 'utilisateur',
          password: 'secret',
        ),
      );
      await tester.pump();
      await tester.pump();
      final draft = bed.xtream.drafts.single;
      expect(draft.credentials.username, 'utilisateur');
      expect(draft.credentials.password, 'secret');
      bed.xtream.pending!.completeError(
        const PlaylistImportException(PlaylistImportFailure.rejected),
      );
      await tester.pump();
      final failed = await outcome as PairingFailed;
      expect(failed.field, PairingField.password);
      expect(bed.host.running, isTrue);
    });

    testWidgets('ajout refusé : message sur la TV, le serveur reste ouvert', (
      tester,
    ) async {
      await bed.pump(tester, screen());
      final outcome = bed.host.submit(
        const M3uPairingSubmission(url: _playlist),
      );
      await tester.pump();
      bed.loader.last!.completer.completeError(
        const PlaylistImportException(PlaylistImportFailure.unreachable),
      );
      await tester.pump();
      await tester.pump();
      final failed = await outcome as PairingFailed;
      expect(failed.field, PairingField.url);
      expect(failed.message, startsWith('Impossible de joindre le serveur'));
      expect(find.textContaining('Ajout refusé :'), findsOneWidget);
      expect(bed.host.running, isTrue);
      expect(imported, 0);
    });

    testWidgets('quitter l\'écran arrête le serveur (RG12)', (tester) async {
      await bed.pump(tester, screen());
      expect(bed.host.running, isTrue);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      expect(bed.host.running, isFalse);
    });

    testWidgets('sans réseau local : explication et Relancer', (tester) async {
      bed = PairingTestBed(address: null);
      await bed.pump(tester, screen());
      expect(bed.host.starts, 0);
      expect(pairing(tester).qrData, isNull);
      expect(
        find.text(
          'La TV n\'est connectée à aucun réseau local. Saisissez la source '
          'avec la télécommande.',
        ),
        findsOneWidget,
      );
      expect(find.text('Relancer le jumelage'), findsOneWidget);
    });
  });

  group('Saisie à la télécommande (TV-02)', () {
    testWidgets('clavier à l\'écran, puis retour au téléphone', (tester) async {
      await bed.pump(tester, screen());
      await tester.tap(find.text('Saisir avec la télécommande'));
      await tester.pumpAndSettle();
      expect(find.byType(VTvKeyboard), findsOneWidget);
      expect(find.byType(VTvPairing), findsNothing);
      // QR code masqué : serveur arrêté.
      expect(bed.host.running, isFalse);

      for (final key in ['http://', 'a', 'b', '.com']) {
        await tester.tap(find.text(key));
        await tester.pump();
      }
      final url = tester.widget<TextField>(find.byType(TextField));
      expect(url.controller!.text, 'http://ab.com');

      await tester.tap(find.text('Utiliser le téléphone à la place'));
      await tester.pumpAndSettle();
      expect(find.byType(VTvPairing), findsOneWidget);
      expect(bed.host.starts, 2);
      expect(bed.host.running, isTrue);
    });

    testWidgets('ouverte depuis Bienvenue : Retour ferme l\'écran', (
      tester,
    ) async {
      await bed.pump(tester, screen(view: AddSourceTvView.remote));
      expect(find.byType(VTvKeyboard), findsOneWidget);
      expect(bed.host.starts, 0);
      await tester.tap(find.bySemanticsLabel('Retour'));
      await tester.pump();
      expect(closed, 1);
    });

    testWidgets('compte Xtream : ↵ passe au champ suivant', (tester) async {
      await bed.pump(tester, screen(view: AddSourceTvView.remote));
      await tester.tap(find.text('Xtream Codes').first);
      await tester.pumpAndSettle();
      expect(find.text('Serveur'), findsOneWidget);
      await tester.tap(find.byType(TextField).first);
      await tester.pump();
      await tester.tap(find.text('↵'));
      await tester.pump();
      final username = tester.widgetList<TextField>(find.byType(TextField));
      expect(username.elementAt(1).focusNode!.hasFocus, isTrue);
    });
  });
}
