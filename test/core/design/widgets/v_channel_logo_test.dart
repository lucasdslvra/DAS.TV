import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/v_channel_logo.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

/// Image qui échoue toujours.
class _BrokenImage extends ImageProvider<_BrokenImage> {
  @override
  Future<_BrokenImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    _BrokenImage key,
    ImageDecoderCallback decode,
  ) => MultiFrameImageStreamCompleter(
    codec: Future.error(Exception('logo indisponible')),
    scale: 1,
  );
}

void main() {
  group('VChannelLogo TV (T09, .v-tv .v-logo)', () {
    testWidgets('72 px, 56 px en petit', (tester) async {
      const regular = Key('regular');
      const small = Key('small');
      await tester.pumpWidget(
        verreHarness(
          formFactor: FormFactor.tv,
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              VChannelLogo(key: regular, name: 'Canal Nord'),
              VChannelLogo(
                key: small,
                name: 'Atlas Info',
                size: VChannelLogoSize.small,
              ),
            ],
          ),
        ),
      );
      expect(
        tester.getSize(find.byKey(regular)),
        const Size.square(VerreMetrics.logoSizeTv),
      );
      expect(
        tester.getSize(find.byKey(small)),
        const Size.square(VerreMetrics.logoSizeSmTv),
      );
    });
  });

  const colors = VerreTheme.dark;

  group('Initiales (fiche Logo de chaîne)', () {
    test('mots en capitales gardés, sinon première lettre', () {
      expect(channelInitials('Canal Nord'), 'CN');
      expect(channelInitials('Découverte HD'), 'DHD');
      expect(channelInitials('Musique 24'), 'M24');
      expect(channelInitials('Kids Planète'), 'KP');
      expect(channelInitials('Méridien'), 'Mé');
      expect(channelInitials('Horizon Sport Plus Extra'), 'HSP');
      expect(channelInitials('  '), '');
    });
  });

  group('VChannelLogo (US01, fiche Logo de chaîne)', () {
    testWidgets('tailles 32, 40, 52 et 72 px', (tester) async {
      for (final (size, dimension) in [
        (VChannelLogoSize.extraSmall, VerreMetrics.logoSizeXs),
        (VChannelLogoSize.small, VerreMetrics.logoSizeSm),
        (VChannelLogoSize.regular, VerreMetrics.logoSize),
        (VChannelLogoSize.large, VerreMetrics.logoSizeLg),
      ]) {
        await tester.pumpWidget(
          verreHarness(VChannelLogo(name: 'Canal Nord', size: size)),
        );
        expect(
          tester.getSize(find.byType(VChannelLogo)),
          Size.square(dimension),
        );
      }
    });

    testWidgets('sans logo : initiales sur surface-1 ; claire : inversée', (
      tester,
    ) async {
      await tester.pumpWidget(
        verreHarness(const VChannelLogo(name: 'Atlas Info')),
      );
      expect(find.text('AI'), findsOneWidget);
      expect(
        backgroundsOf(tester, find.byType(VChannelLogo)),
        contains(colors.colors.surface1),
      );

      await tester.pumpWidget(
        verreHarness(const VChannelLogo(name: 'Atlas Info', light: true)),
      );
      expect(
        backgroundsOf(tester, find.byType(VChannelLogo)),
        contains(colors.colors.inverseBg),
      );
    });

    testWidgets('logo indisponible : les initiales restent', (tester) async {
      await tester.pumpWidget(
        verreHarness(VChannelLogo(name: 'Canal Nord', image: _BrokenImage())),
      );
      expect(find.text('CN'), findsOneWidget, reason: 'pendant le chargement');
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      expect(find.text('CN'), findsOneWidget, reason: 'après l\'échec');
      expect(tester.takeException(), isNull);
    });

    testWidgets('logo image centré avec 15 % de marge', (tester) async {
      await tester.pumpWidget(
        verreHarness(VChannelLogo(name: 'Canal Nord', image: _BrokenImage())),
      );
      final padding = tester.widget<Padding>(
        find
            .ancestor(of: find.byType(Image), matching: find.byType(Padding))
            .first,
      );
      expect(
        padding.padding,
        const EdgeInsets.all(
          VerreMetrics.logoSize * VerreMetrics.logoImageInset,
        ),
      );
    });
  });
}
