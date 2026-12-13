import 'package:dastv/core/design/widgets/v_tv_pairing.dart';
import 'package:dastv/features/sources/presentation/add_source_screen.dart';
import 'package:dastv/features/tv_pairing/domain/pairing_server.dart';
import 'package:dastv/features/tv_pairing/presentation/pairing_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../core/design/verre_harness.dart';
import 'pairing_test_bed.dart';

const _hint =
    'Toujours rien reçu. Vérifiez que le téléphone est sur le même Wi-Fi que '
    'la TV : les réseaux invités et certaines box bloquent les échanges entre '
    'appareils. Vous pouvez aussi saisir la source avec la télécommande.';

void main() {
  setUpAll(loadInter);

  late PairingTestBed bed;

  setUp(() => bed = PairingTestBed());

  Future<void> pumpScreen(WidgetTester tester) =>
      bed.pump(tester, AddSourceScreen(onImported: () {}, onClose: () {}));

  testWidgets('60 s sans connexion : l\'écran explique le problème de réseau', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.pump(
      PairingController.networkHintDelay - const Duration(seconds: 1),
    );
    expect(find.text(_hint), findsNothing);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(_hint), findsOneWidget);
    expect(
      tester.widget<VTvPairing>(find.byType(VTvPairing)).statusTone,
      VTvPairingTone.warning,
    );
    // Le jumelage reste possible : QR code toujours affiché.
    expect(bed.host.running, isTrue);

    // Le téléphone finit par joindre la TV : le message change.
    bed.host.onEvent!(PairingEvent.request);
    await tester.pump();
    expect(find.text(_hint), findsNothing);
    expect(
      find.text('Téléphone connecté. En attente de l\'envoi…'),
      findsOneWidget,
    );
  });

  testWidgets('un téléphone connecté avant 60 s : pas d\'explication', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.pump(const Duration(seconds: 20));
    bed.host.onEvent!(PairingEvent.request);
    await tester.pump(PairingController.networkHintDelay);
    expect(find.text(_hint), findsNothing);
  });

  testWidgets('5 minutes sans activité : serveur arrêté, puis Relancer '
      '(RG12)', (tester) async {
    await pumpScreen(tester);
    await tester.pump(const Duration(minutes: 4));
    // Une requête repousse l'arrêt.
    bed.host.onEvent!(PairingEvent.request);
    await tester.pump(const Duration(minutes: 4));
    expect(bed.host.running, isTrue);
    await tester.pump(const Duration(minutes: 1));
    expect(bed.host.running, isFalse);
    expect(
      find.text('Jumelage arrêté après 5 minutes sans activité.'),
      findsOneWidget,
    );
    expect(tester.widget<VTvPairing>(find.byType(VTvPairing)).qrData, isNull);

    await tester.tap(find.text('Relancer le jumelage'));
    await tester.pump();
    await tester.pump();
    expect(bed.host.starts, 2);
    expect(bed.host.running, isTrue);
    expect(
      tester.widget<VTvPairing>(find.byType(VTvPairing)).qrData,
      contains(bed.host.session!.token),
    );
  });

  testWidgets('5 requêtes invalides : jumelage arrêté', (tester) async {
    await pumpScreen(tester);
    bed.host.onEvent!(PairingEvent.closed);
    await tester.pump();
    expect(bed.host.running, isFalse);
    expect(
      find.text('Jumelage arrêté après trop d\'essais invalides.'),
      findsOneWidget,
    );
  });

  testWidgets('code échangé : la TV affiche le nouveau code', (tester) async {
    await pumpScreen(tester);
    final session = bed.host.session!;
    session.consumeCode();
    session.consumeToken();
    bed.host.onEvent!(PairingEvent.secretsChanged);
    await tester.pump();
    expect(
      tester.widget<VTvPairing>(find.byType(VTvPairing)).qrData,
      contains(session.token),
    );
  });
}
