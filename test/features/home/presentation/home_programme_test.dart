import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_channel_tile.dart';
import 'package:dastv/core/design/widgets/v_feature_card.dart';
import 'package:dastv/core/design/widgets/v_hero.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../core/design/verre_harness.dart';
import '../../epg/epg_fakes.dart';
import 'home_harness.dart';

/// Programme en cours sur l'Accueil (US04, PC-04 et MO-04) : hero, carte
/// vedette, tuiles.
void main() {
  setUpAll(loadInter);

  late HomeScreenHarness h;
  setUp(() => h = HomeScreenHarness());

  final channels = [
    testChannel(0, 'Canal Nord HD', 'Généralistes', guideId: 1),
    testChannel(1, 'Atlas Info', 'Info'),
  ];

  Future<void> seed() async {
    h.history.lastWatched = channels[0];
    for (final channel in channels) {
      await h.favorites.add(channel.key, at: DateTime.utc(2026, 11, 27));
    }
    h.bed.epg
      ..channels = channels
      ..programmes[1] = [
        // 19:30 – 20:34 : à 20:00, 34 min restantes.
        testProgramme(
          'Les Sommets du monde',
          DateTime(2026, 11, 27, 19, 30),
          minutes: 64,
          description: 'Une équipe de guides prépare l\'ascension.',
        ),
      ];
  }

  Future<void> pump(
    WidgetTester tester, {
    FormFactor formFactor = FormFactor.desktop,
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

  testWidgets('PC : hero avec programme, horaires, description, avancement '
      'et temps restant', (tester) async {
    await seed();
    await pump(tester);
    final hero = tester.widget<VHero>(find.byType(VHero));
    expect(hero.title, 'Les Sommets du monde');
    expect(hero.eyebrow, 'Canal Nord HD · 19:30 – 20:34');
    expect(hero.description, 'Une équipe de guides prépare l\'ascension.');
    expect(hero.progress, closeTo(30 / 64, 0.001));
    expect(hero.progressLabel, '34 min restantes');
    expect(find.text('34 min restantes'), findsOneWidget);
  });

  testWidgets('PC : « Guide » ouvre le guide', (tester) async {
    await seed();
    await pump(tester);
    await tester.tap(find.text('Guide'));
    expect(h.guideRequests, 1);
  });

  testWidgets('mobile : carte vedette avec programme, chaîne et temps '
      'restant', (tester) async {
    await seed();
    await pump(tester, formFactor: FormFactor.mobile);
    final card = tester.widget<VFeatureCard>(find.byType(VFeatureCard));
    expect(card.title, 'Les Sommets du monde');
    expect(card.caption, 'Canal Nord HD · 34 min restantes');
    expect(card.progress, closeTo(30 / 64, 0.001));
  });

  for (final formFactor in [FormFactor.desktop, FormFactor.mobile]) {
    testWidgets('tuiles : programme en cours, avancement et heure de fin ; '
        'rien sans guide (${formFactor.name})', (tester) async {
      await seed();
      await pump(tester, formFactor: formFactor);
      final tiles = {
        for (final tile in tester.widgetList<VChannelTile>(
          find.byType(VChannelTile),
        ))
          if (tile.onPressed != null) tile.name: tile,
      };
      final canal = tiles['Canal Nord HD']!;
      expect(canal.title, 'Les Sommets du monde');
      expect(canal.progress, closeTo(30 / 64, 0.001));
      expect(canal.endTime, '20:34');
      final atlas = tiles['Atlas Info']!;
      expect(atlas.title, isNull);
      expect(atlas.progress, isNull);
      expect(atlas.endTime, isNull);
    });

    testWidgets('texte à 200 % sans débordement, avec guide '
        '(${formFactor.name})', (tester) async {
      await seed();
      await pump(tester, formFactor: formFactor, textScale: 2);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('sans guide : nom et groupe de la chaîne, comme avant US04', (
    tester,
  ) async {
    await seed();
    h.bed.epg.programmes.clear();
    await pump(tester);
    final hero = tester.widget<VHero>(find.byType(VHero));
    expect(hero.title, 'Canal Nord HD');
    expect(hero.eyebrow, 'Généralistes');
    expect(hero.progress, isNull);
  });
}
