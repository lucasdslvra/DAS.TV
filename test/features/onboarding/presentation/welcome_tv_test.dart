import 'dart:convert';
import 'dart:typed_data';

import 'package:dastv/app/app.dart';
import 'package:dastv/app/router.dart';
import 'package:dastv/core/design/widgets/v_button.dart';
import 'package:dastv/core/design/widgets/v_toast.dart';
import 'package:dastv/core/design/widgets/v_tv_keyboard.dart';
import 'package:dastv/core/design/widgets/v_tv_pairing.dart';
import 'package:dastv/features/onboarding/presentation/welcome_screen.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:dastv/features/tv_pairing/domain/pairing_session.dart';
import 'package:dastv/features/tv_pairing/domain/pairing_submission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_harness.dart';
import '../../../core/design/verre_harness.dart';
import '../../tv_pairing/pairing_fakes.dart';
import '../../tv_pairing/presentation/pairing_test_bed.dart';

void main() {
  setUpAll(loadInter);
  tearDown(hideVToast);

  late PairingTestBed bed;
  late int remote;
  late int imported;

  setUp(() {
    bed = PairingTestBed();
    remote = 0;
    imported = 0;
  });

  Widget welcome() => WelcomeScreen(
    onAddUrl: () {},
    onAddXtream: () {},
    onAddFile: () {},
    onRemoteEntry: () => remote++,
    onImported: () => imported++,
  );

  testWidgets('TV-01 : QR code, adresse et code, comme la maquette', (
    tester,
  ) async {
    await bed.pump(tester, welcome());
    final session = bed.host.session!;
    expect(find.text('DAStv'), findsOneWidget);
    expect(find.text('Bienvenue sur DAStv'), findsOneWidget);
    expect(find.text('DAStv ne fournit aucun contenu.'), findsOneWidget);
    expect(
      tester.widget<VTvPairing>(find.byType(VTvPairing)).qrData,
      'http://192.168.1.42:8080/pair?t=${session.token}',
    );
    expect(find.text('http://192.168.1.42:8080'), findsOneWidget);
    expect(find.text(formatPairingCode(session.code)), findsOneWidget);

    // « Saisir avec la télécommande » a le focus et ouvre la saisie.
    final focused = FocusManager.instance.primaryFocus!.context!
        .findAncestorWidgetOfExactType<VButton>();
    expect(focused?.label, 'Saisir avec la télécommande');
    await tester.tap(find.text('Saisir avec la télécommande'));
    expect(remote, 1);
  });

  testWidgets('source envoyée par le téléphone : progression, toast, puis '
      'l\'Accueil', (tester) async {
    await bed.pump(tester, welcome());
    final outcome = bed.host.submit(
      const M3uPairingSubmission(url: 'http://fournisseur.exemple/liste.m3u'),
    );
    await tester.pump();
    expect(find.byType(VTvPairing), findsNothing);
    bed.loader.last!.completer.complete(
      Uint8List.fromList(utf8.encode('#EXTM3U\n')),
    );
    await tester.pump();
    await tester.pump();
    bed.importer.pending!.complete(
      const ImportReport(sourceId: 1, channelCount: 3),
    );
    await tester.pump();
    await tester.pump();
    expect(await outcome, isA<PairingAdded>());
    expect(imported, 1);
    expect(find.byType(VToast), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 10));
    expect(bed.host.running, isFalse);
    hideVToast();
  });

  testWidgets('dans l\'app : Bienvenue TV, puis la saisie à la télécommande', (
    tester,
  ) async {
    setSurface(tester, const Size(960, 540));
    final host = FakePairingHost();
    final router = buildRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      withProviders(
        DastvApp(locale: const Locale('fr'), router: router, isTv: true),
        pairingHost: host,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(VTvPairing), findsOneWidget);
    expect(host.running, isTrue);

    await tester.tap(find.text('Saisir avec la télécommande'));
    await tester.pumpAndSettle();
    expect(router.state.uri.toString(), AppRoutes.welcomeAddRemote);
    expect(find.byType(VTvKeyboard), findsOneWidget);
    // Bienvenue quittée : son serveur est arrêté.
    expect(host.running, isFalse);

    // Retour sur Bienvenue : nouveau serveur, nouveau jeton.
    await tester.tap(find.bySemanticsLabel('Retour'));
    await tester.pumpAndSettle();
    expect(find.byType(VTvPairing), findsOneWidget);
    expect(host.starts, 2);
    expect(host.running, isTrue);
  });
}
