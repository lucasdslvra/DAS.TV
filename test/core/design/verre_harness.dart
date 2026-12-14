import 'dart:io';

import 'package:dastv/app/app.dart';
import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/theme/verre_theme_data.dart';
import 'package:dastv/core/design/widgets/src/v_glass.dart';
import 'package:dastv/core/l10n/generated/app_localizations.dart';
import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Enveloppe [child] dans une app au thème Verre, traduite, avec format et
/// taille de texte réglables.
Widget verreHarness(
  Widget child, {
  Brightness brightness = Brightness.dark,
  FormFactor? formFactor,
  double textScale = 1,
  Locale locale = const Locale('fr'),
  bool center = true,
  bool reducedEffects = false,
}) {
  return MaterialApp(
    theme: buildVerreTheme(brightness, reducedEffects: reducedEffects),
    locale: locale,
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, app) {
      Widget result = MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: app!,
      );
      if (formFactor != null) {
        result = VerreLayout(formFactor: formFactor, child: result);
      }
      return result;
    },
    home: Scaffold(body: center ? Center(child: child) : child),
  );
}

/// Taille logique de la fenêtre de test.
void setSurface(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Charge Inter depuis assets/fonts/ (les tests utilisent sinon une police
/// de substitution aux glyphes carrés). À appeler dans `setUpAll`.
Future<void> loadInter() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final loader = FontLoader('Inter');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    final bytes = File('assets/fonts/Inter-$weight.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

/// Agrandissement appliqué par le `VFocusable` sous [finder].
double focusScaleOf(WidgetTester tester, Finder finder) {
  final transform = tester.widget<Transform>(
    find.descendant(of: finder, matching: find.byType(Transform)).first,
  );
  return transform.transform.getMaxScaleOnAxis();
}

/// Ombres de focus dessinées par le `VFocusable` sous [finder].
List<BoxShadow> focusShadowsOf(WidgetTester tester, Finder finder) {
  final paint = tester
      .widgetList<CustomPaint>(
        find.descendant(of: finder, matching: find.byType(CustomPaint)),
      )
      .firstWhere((p) => p.painter is VOuterShadowPainter);
  return (paint.painter! as VOuterShadowPainter).shadows;
}

/// Couleurs de fond des `DecoratedBox` sous [finder].
List<Color> backgroundsOf(WidgetTester tester, Finder finder) => [
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(of: finder, matching: find.byType(DecoratedBox)),
  ))
    if (box.decoration case BoxDecoration(:final color?)) color,
];

/// Nœud sémantique du `VFocusable` sous [finder].
SemanticsNode semanticsOf(WidgetTester tester, Finder finder) =>
    tester.getSemantics(
      find.descendant(of: finder, matching: find.byType(MergeSemantics)).first,
    );
