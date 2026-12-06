import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/v_badge.dart';
import 'package:dastv/core/design/widgets/v_feature_card.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

void main() {
  setUpAll(loadInter);

  const placeholderKey = Key('logo');

  Widget card({Widget? art, VoidCallback? onPressed}) => SizedBox(
    width: 350,
    child: VFeatureCard(
      title: 'Atlas Info',
      caption: 'Info',
      badge: const VBadge(label: 'En direct', tone: VBadgeTone.live),
      art: art,
      placeholder: const SizedBox.expand(key: placeholderKey),
      semanticLabel: 'Regarder Atlas Info',
      onPressed: onPressed ?? () {},
    ),
  );

  group('VFeatureCard (US14, fiche Carte vedette)', () {
    testWidgets('176 px de haut, rayon xl, badge en haut à gauche', (
      tester,
    ) async {
      await tester.pumpWidget(verreHarness(card()));
      final rect = tester.getRect(find.byType(VFeatureCard));
      expect(rect.height, 176);
      final badge = tester.getRect(find.byType(VBadge));
      expect(badge.topLeft - rect.topLeft, const Offset(12, 12));
      expect(
        tester.widget<ClipRRect>(find.byType(ClipRRect).first).borderRadius,
        BorderRadius.circular(VerreTheme.dark.radius.xl),
      );
      expect(find.text('INFO'), findsOneWidget);
    });

    testWidgets('sans image : couleurs du thème et logo en haut à droite', (
      tester,
    ) async {
      await tester.pumpWidget(
        verreHarness(card(), brightness: Brightness.light),
      );
      final title = tester.widget<Text>(find.text('Atlas Info'));
      expect(title.style!.color, VerreTheme.light.colors.textPrimary);
      final logo = tester.getRect(find.byKey(placeholderKey));
      final rect = tester.getRect(find.byType(VFeatureCard));
      expect(rect.right - logo.right, 14);
      expect(logo.top - rect.top, 12);
    });

    testWidgets('avec image : texte on-media, pas de logo', (tester) async {
      await tester.pumpWidget(
        verreHarness(
          card(art: const ColoredBox(color: Color(0xFF1A2332))),
          brightness: Brightness.light,
        ),
      );
      final title = tester.widget<Text>(find.text('Atlas Info'));
      expect(title.style!.color, VerreTheme.light.colors.onMedia);
      expect(find.byKey(placeholderKey), findsNothing);
    });

    testWidgets('toute la carte est un bouton', (tester) async {
      final handle = tester.ensureSemantics();
      var pressed = 0;
      await tester.pumpWidget(verreHarness(card(onPressed: () => pressed++)));
      expect(
        semanticsOf(tester, find.byType(VFeatureCard)).label,
        startsWith('Regarder Atlas Info'),
      );
      await tester.tap(find.byType(VFeatureCard));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(pressed, 2);
      handle.dispose();
    });

    testWidgets('texte agrandi à 200 % : la carte s\'allonge sans déborder', (
      tester,
    ) async {
      await tester.pumpWidget(verreHarness(card(), textScale: 2));
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(VFeatureCard)).height,
        greaterThanOrEqualTo(176),
      );
    });
  });
}
