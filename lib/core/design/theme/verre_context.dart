import 'package:material_ui/material_ui.dart';

import 'verre_theme.dart';

extension VerreContext on BuildContext {
  /// Thème Verre courant. Lève une erreur si le `ThemeData` ne le déclare
  /// pas (voir `buildVerreTheme`).
  VerreTheme get verre {
    final theme = Theme.of(this).extension<VerreTheme>();
    if (theme == null) {
      throw FlutterError(
        'VerreTheme absent du ThemeData : construire le thème avec '
        'buildVerreTheme().',
      );
    }
    return theme;
  }
}

extension VerreTextStyleX on TextStyle {
  /// Chiffres tabulaires, pour les horaires du lecteur et du guide.
  TextStyle get tabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
