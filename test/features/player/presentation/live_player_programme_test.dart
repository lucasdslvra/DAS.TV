import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_player_controls.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../core/design/verre_harness.dart';
import '../../epg/epg_fakes.dart';
import 'live_player_fakes.dart';
import 'live_player_harness.dart';

/// Programme en cours dans le lecteur direct (US04, PC-11 et MO-11).
void main() {
  setUpAll(loadInter);

  final channels = [
    testChannel(0, 'Canal Nord', guideId: 1),
    testChannel(1, 'Atlas Info'),
  ];

  ScreenTestBed guided() {
    final bed = ScreenTestBed();
    bed.epg
      ..channels = channels
      ..programmes[1] = [
        testProgramme(
          'Le Journal du soir',
          DateTime(2026, 11, 27, 19, 30),
          category: 'Information',
        ),
        testProgramme('Le grand débat', DateTime(2026, 11, 27, 20, 30)),
      ];
    return bed;
  }

  VPlayerControls controls(WidgetTester tester) =>
      tester.widget<VPlayerControls>(find.byType(VPlayerControls));

  for (final formFactor in [FormFactor.mobile, FormFactor.desktop]) {
    testWidgets('titre du programme, horaires, avancement et programme '
        'suivant (${formFactor.name})', (tester) async {
      await pumpLivePlayer(
        tester,
        guided(),
        channels: channels,
        formFactor: formFactor,
      );
      await settleGuide(tester);

      expect(controls(tester).title, 'Le Journal du soir');
      expect(
        controls(tester).kicker,
        formFactor == FormFactor.desktop
            ? 'Canal Nord · Information'
            : 'Canal Nord',
      );
      final scrubber = tester.widget<VLiveScrubber>(find.byType(VLiveScrubber));
      expect(scrubber.start, '19:30');
      expect(scrubber.end, '20:30');
      expect(scrubber.progress, closeTo(0.5, 0.001));
      expect(find.text('Ensuite 20:30 · Le grand débat'), findsOneWidget);
      expect(find.text('DIRECT'), findsOneWidget);
    });

    testWidgets('texte à 200 % sans débordement, avec programme '
        '(${formFactor.name})', (tester) async {
      await pumpLivePlayer(
        tester,
        guided(),
        channels: channels,
        formFactor: formFactor,
        textScale: 2,
      );
      await settleGuide(tester);
      expect(tester.takeException(), isNull);
      expect(find.byType(VLiveScrubber), findsOneWidget);
    });
  }

  testWidgets('chaîne sans guide : nom, groupe et badge seul, sans '
      'erreur', (tester) async {
    await pumpLivePlayer(tester, guided(), channels: channels, index: 1);
    await settleGuide(tester);
    expect(controls(tester).title, 'Atlas Info');
    expect(controls(tester).kicker, 'Info');
    expect(find.byType(VLiveScrubber), findsNothing);
    expect(find.textContaining('Ensuite'), findsNothing);
    expect(find.text('DIRECT'), findsOneWidget);
  });

  testWidgets('le bouton Guide ouvre le guide', (tester) async {
    var guides = 0;
    await pumpLivePlayer(
      tester,
      guided(),
      channels: channels,
      onOpenGuide: () => guides++,
    );
    await tester.tap(find.bySemanticsLabel('Guide'));
    expect(guides, 1);
  });
}
