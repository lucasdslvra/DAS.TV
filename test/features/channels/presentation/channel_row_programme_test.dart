import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_channel_row.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter_test/flutter_test.dart';

import '../../../core/design/verre_harness.dart';
import '../../epg/epg_fakes.dart';
import 'channels_harness.dart';

/// Programme en cours dans Direct (US04, maquettes MO-05 et PC-05).
void main() {
  setUpAll(loadInter);

  late ChannelsScreenHarness h;
  setUp(() => h = ChannelsScreenHarness());

  /// Canal Nord a un guide ; Atlas Info a un guide sans programme ce soir ;
  /// Horizon Sport n'a pas de correspondance (RG3).
  final channels = [
    testChannel(0, 'Canal Nord HD', 'Généralistes', guideId: 1),
    testChannel(1, 'Atlas Info', 'Info', guideId: 2),
    testChannel(2, 'Horizon Sport', 'Sport'),
  ];

  void seedGuide() {
    h.bed.epg
      ..channels = channels
      ..programmes[1] = [
        testProgramme(
          'Le Journal du soir',
          DateTime(2026, 11, 27, 19, 30),
          description: 'Les nouvelles de la région.',
        ),
        testProgramme(
          'Le grand débat',
          DateTime(2026, 11, 27, 20, 30),
          minutes: 90,
          category: 'Débat',
        ),
        testProgramme('Météo', DateTime(2026, 11, 27, 22)),
        testProgramme('Film', DateTime(2026, 11, 27, 23)),
      ]
      ..programmes[2] = [
        testProgramme('Demain matin', DateTime(2026, 11, 28, 7)),
      ];
  }

  /// Monte Direct et laisse arriver l'heure puis le guide de chaque ligne.
  Future<void> pumpGuide(
    WidgetTester tester,
    List<Channel> channels, {
    required FormFactor formFactor,
    double textScale = 1,
  }) async {
    await h.pump(
      tester,
      channels,
      formFactor: formFactor,
      textScale: textScale,
    );
    await settleGuide(tester);
  }

  VChannelRow row(WidgetTester tester, String name) => tester
      .widgetList<VChannelRow>(find.byType(VChannelRow))
      .firstWhere((row) => row.name == name);

  for (final formFactor in [FormFactor.mobile, FormFactor.desktop]) {
    testWidgets('programme en cours, heure de fin et progression '
        '(${formFactor.name})', (tester) async {
      seedGuide();
      await pumpGuide(tester, channels, formFactor: formFactor);

      final canal = row(tester, 'Canal Nord HD');
      expect(canal.subtitle, 'Le Journal du soir');
      expect(canal.endTime, '20:30');
      // 20:00 sur 19:30 – 20:30 : moitié.
      expect(canal.progress, closeTo(0.5, 0.001));
    });

    testWidgets('chaîne sans correspondance ou sans programme en cours : '
        'rien, sans erreur (${formFactor.name})', (tester) async {
      seedGuide();
      await pumpGuide(tester, channels, formFactor: formFactor);

      for (final name in ['Atlas Info', 'Horizon Sport']) {
        final other = row(tester, name);
        expect(other.subtitle, isNull, reason: name);
        expect(other.endTime, isNull, reason: name);
        expect(other.progress, isNull, reason: name);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('texte à 200 % sans débordement, avec guide '
        '(${formFactor.name})', (tester) async {
      seedGuide();
      await pumpGuide(tester, channels, formFactor: formFactor, textScale: 2);
      expect(tester.takeException(), isNull);
      expect(find.byType(VChannelRow), findsWidgets);
    });
  }

  testWidgets('sans aucun guide : lignes sans programme, comme avant US04', (
    tester,
  ) async {
    await h.pump(tester, testPlaylist);
    for (final row in tester.widgetList<VChannelRow>(
      find.byType(VChannelRow),
    )) {
      expect(row.subtitle, isNull);
      expect(row.progress, isNull);
    }
  });

  testWidgets('PC : aperçu avec chaîne et horaires, titre, description, '
      'puis « Ensuite sur… » (PC-05)', (tester) async {
    seedGuide();
    await pumpGuide(tester, channels, formFactor: FormFactor.desktop);
    await tester.tap(find.text('Canal Nord HD'));
    // Un clic simple attend le délai du double-clic (plein écran).
    await tester.pump(kDoubleTapTimeout);
    await settleGuide(tester);

    expect(find.text('Canal Nord HD · 19:30 – 20:30'), findsOneWidget);
    expect(find.text('Les nouvelles de la région.'), findsOneWidget);
    expect(find.text('Ensuite sur Canal Nord HD'), findsOneWidget);
    expect(find.text('20:30'), findsWidgets);
    expect(find.text('Débat · 1 h 30'), findsOneWidget);
    expect(find.text('Météo'), findsOneWidget);
    // Deux programmes suivants seulement.
    expect(find.text('Film'), findsNothing);
  });

  testWidgets('PC : aperçu d\'une chaîne sans correspondance : groupe et nom', (
    tester,
  ) async {
    seedGuide();
    await pumpGuide(tester, channels, formFactor: FormFactor.desktop);
    await tester.tap(find.text('Horizon Sport'));
    // Un clic simple attend le délai du double-clic (plein écran).
    await tester.pump(kDoubleTapTimeout);
    await settleGuide(tester);
    expect(find.text('Sport'), findsWidgets);
    expect(find.text('Horizon Sport'), findsNWidgets(2));
    expect(find.textContaining('Ensuite sur'), findsNothing);
  });
}
