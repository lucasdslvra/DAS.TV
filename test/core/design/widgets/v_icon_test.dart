import 'dart:io';

import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/v_icon.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

void main() {
  group('VIcon (T02, fiche Icônes)', () {
    test('les 34 icônes de la fiche, plus le cœur plein (US03), ont leur '
        'SVG en trait currentColor', () {
      expect(VIcons.values, hasLength(35));
      for (final icon in VIcons.values) {
        final file = File(icon.assetPath);
        expect(file.existsSync(), isTrue, reason: icon.assetPath);
        final svg = file.readAsStringSync();
        expect(svg, contains('viewBox="0 0 24 24"'), reason: icon.name);
        expect(svg, contains('stroke="currentColor"'), reason: icon.name);
        expect(svg, contains('stroke-width="2"'), reason: icon.name);
        expect(svg, contains('stroke-linecap="round"'), reason: icon.name);
      }
    });

    test('cœur plein : même tracé que le cœur, rempli (PC-05, US03)', () {
      String path(VIcons icon) =>
          RegExp(r'<path d="([^"]+)"')
              .firstMatch(File(icon.assetPath).readAsStringSync())!
              .group(1)!;
      expect(path(VIcons.heartFill), path(VIcons.heart));
      expect(
        File(VIcons.heartFill.assetPath).readAsStringSync(),
        contains('fill="currentColor"'),
      );
    });

    test('aucun SVG orphelin dans assets/icons/', () {
      final files = Directory('assets/icons')
          .listSync()
          .whereType<File>()
          .map((f) => f.uri.pathSegments.last)
          .toSet();
      expect(files, {for (final icon in VIcons.values) '${icon.name}.svg'});
    });

    testWidgets('tailles 16, 20 et 24 px', (tester) async {
      for (final size in [VIcon.sm, VIcon.md, VIcon.lg]) {
        await tester.pumpWidget(verreHarness(VIcon(VIcons.play, size: size)));
        expect(tester.getSize(find.byType(SvgPicture)), Size.square(size));
      }
      expect([VIcon.sm, VIcon.md, VIcon.lg], [16, 20, 24]);
    });

    testWidgets('couleur héritée de l\'IconTheme', (tester) async {
      await tester.pumpWidget(
        verreHarness(
          const IconTheme(
            data: IconThemeData(color: Color(0xFF30D158)),
            child: VIcon(VIcons.check),
          ),
        ),
      );
      final picture = tester.widget<SvgPicture>(find.byType(SvgPicture));
      expect(
        picture.colorFilter,
        const ColorFilter.mode(Color(0xFF30D158), BlendMode.srcIn),
      );
    });

    testWidgets('couleur par défaut : text-primary du thème', (tester) async {
      await tester.pumpWidget(verreHarness(const VIcon(VIcons.home)));
      final picture = tester.widget<SvgPicture>(find.byType(SvgPicture));
      expect(
        picture.colorFilter,
        ColorFilter.mode(VerreTheme.dark.colors.textPrimary, BlendMode.srcIn),
      );
    });

    testWidgets('décorative par défaut, libellée sur demande', (tester) async {
      await tester.pumpWidget(verreHarness(const VIcon(VIcons.home)));
      expect(
        tester.widget<SvgPicture>(find.byType(SvgPicture)).excludeFromSemantics,
        isTrue,
      );
      await tester.pumpWidget(
        verreHarness(const VIcon(VIcons.home, semanticLabel: 'Accueil')),
      );
      final picture = tester.widget<SvgPicture>(find.byType(SvgPicture));
      expect(picture.excludeFromSemantics, isFalse);
      expect(picture.semanticsLabel, 'Accueil');
    });
  });
}
