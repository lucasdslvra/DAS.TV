import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/widgets/v_tv_pairing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../verre_harness.dart';
import 'tv_test_helpers.dart';

const _address = 'http://192.168.1.42:8080';

VTvPairing _pairing({
  VTvPairingLayout layout = VTvPairingLayout.row,
  String? qrData = '$_address/pair?t=exemple',
  String? status,
}) => VTvPairing(
  layout: layout,
  qrData: qrData,
  qrSemanticLabel: 'QR code de jumelage',
  title: 'Depuis votre téléphone',
  text: 'Scannez le code.',
  addressIntro: 'Ou ouvrez cette adresse',
  address: _address,
  codeIntro: 'et entrez le code',
  code: '482 913',
  codeSemanticLabel: 'Code de jumelage : 4 8 2 9 1 3',
  status: status,
);

void main() {
  setUpAll(loadInter);

  testWidgets('QR code sur fond blanc, adresse et code (fiche)', (
    tester,
  ) async {
    await pumpTv(tester, _pairing());
    expect(find.byType(QrImageView), findsOneWidget);
    expect(
      tester.getSize(
        find
            .ancestor(
              of: find.byType(QrImageView),
              matching: find.byType(Container),
            )
            .first,
      ),
      const Size.square(VerreMetrics.pairQrSize),
    );
    final qr = tester.widget<QrImageView>(find.byType(QrImageView));
    expect(qr.backgroundColor, VerreMetrics.pairQrBackground);
    expect(find.text(_address), findsOneWidget);
    expect(find.text('482 913'), findsOneWidget);
    final code = tester.widget<Text>(find.text('482 913'));
    expect(code.style!.fontSize, VerreMetrics.pairCodeFontSize);
    expect(find.bySemanticsLabel('QR code de jumelage'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Code de jumelage : 4 8 2 9 1 3'),
      findsOneWidget,
    );
  });

  testWidgets('colonne TV-01 : 900 px, QR de 280 px', (tester) async {
    await pumpTv(tester, _pairing(layout: VTvPairingLayout.column));
    expect(
      tester.getSize(find.byType(VTvPairing)).width,
      VerreMetrics.pairColumnWidth,
    );
    expect(
      tester.getSize(
        find
            .ancestor(
              of: find.byType(QrImageView),
              matching: find.byType(Container),
            )
            .first,
      ),
      const Size.square(VerreMetrics.pairColumnQrSize),
    );
  });

  testWidgets('sans QR code (serveur arrêté) : place gardée, message', (
    tester,
  ) async {
    await pumpTv(tester, _pairing(qrData: null, status: 'Jumelage arrêté.'));
    expect(find.byType(QrImageView), findsNothing);
    expect(find.text('Jumelage arrêté.'), findsOneWidget);
  });

  testWidgets('texte à 200 % sans débordement', (tester) async {
    setSurface(tester, const Size(1920, 1080));
    await tester.pumpWidget(
      verreHarness(
        SizedBox(
          width: VerreMetrics.pairColumnWidth,
          child: SingleChildScrollView(
            child: _pairing(layout: VTvPairingLayout.column),
          ),
        ),
        textScale: 2,
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
