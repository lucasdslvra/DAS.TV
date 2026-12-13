import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:dastv/core/design/theme/verre_theme.dart';
import 'package:dastv/core/design/widgets/src/v_glass.dart';
import 'package:dastv/core/design/widgets/v_icon.dart';
import 'package:dastv/core/design/widgets/v_toast.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

void main() {
  group('VToast TV (T09, .v-tv .v-toast)', () {
    testWidgets('texte de 24 px, pastille de 44 px', (tester) async {
      await tester.pumpWidget(
        verreHarness(
          formFactor: FormFactor.tv,
          const VToast(message: 'Source ajoutée'),
        ),
      );
      expect(
        tester.widget<Text>(find.text('Source ajoutée')).style!.fontSize,
        VerreMetrics.toastFontSizeTv,
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is SizedBox &&
              widget.width == VerreMetrics.toastIconSizeTv &&
              widget.height == VerreMetrics.toastIconSizeTv,
        ),
        findsOneWidget,
      );
    });
  });

  const colors = VerreTheme.dark;

  group('VToast (US01, fiche Toast)', () {
    testWidgets('pilule de verre, icône selon la variante', (tester) async {
      await tester.pumpWidget(
        verreHarness(const VToast(message: '24 chaînes importées')),
      );
      expect(find.byType(VGlass), findsOneWidget);
      final icon = tester.widget<VIcon>(find.byType(VIcon));
      expect(icon.icon, VIcons.check);
      expect(icon.color, colors.colors.success);

      await tester.pumpWidget(
        verreHarness(const VToast(message: 'Échec', tone: VToastTone.error)),
      );
      final error = tester.widget<VIcon>(find.byType(VIcon));
      expect(error.icon, VIcons.alert);
      expect(error.color, colors.colors.danger);
    });

    testWidgets('showVToast : visible 4 s, remplacé par le suivant', (
      tester,
    ) async {
      late BuildContext context;
      await tester.pumpWidget(
        verreHarness(
          Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      );
      showVToast(context, message: 'Premier');
      await tester.pump();
      expect(find.text('Premier'), findsOneWidget);

      showVToast(context, message: 'Second');
      await tester.pump();
      expect(find.text('Premier'), findsNothing);
      expect(find.text('Second'), findsOneWidget);

      await tester.pump(vToastDuration);
      expect(find.text('Second'), findsNothing);
    });

    testWidgets('annoncé aux lecteurs d\'écran', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(verreHarness(const VToast(message: 'Fini')));
      expect(
        tester.getSemantics(find.text('Fini')),
        isSemantics(isLiveRegion: true),
      );
      semantics.dispose();
    });
  });
}
