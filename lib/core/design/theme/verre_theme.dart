import 'package:material_ui/material_ui.dart';

import '../tokens/verre_tokens.g.dart';

/// Thème « Verre » exposé aux widgets par `context.verre`.
///
/// Toutes les valeurs viennent de `verre_tokens.g.dart`, généré depuis
/// `docs/design/tokens.json`. Couleurs et ombres changent avec le thème ;
/// typographie, espacements, rayons et effets sont communs.
@immutable
class VerreTheme extends ThemeExtension<VerreTheme> {
  const VerreTheme({
    required this.brightness,
    required this.colors,
    required this.shadows,
    this.text = VerreTextStyles.standard,
    this.space = VerreSpacing.standard,
    this.radius = VerreRadii.standard,
    this.effects = VerreEffects.standard,
  });

  /// Thème sombre : par défaut, et seul thème sur TV.
  static const VerreTheme dark = VerreTheme(
    brightness: Brightness.dark,
    colors: VerreColors.dark,
    shadows: VerreShadows.dark,
  );

  static const VerreTheme light = VerreTheme(
    brightness: Brightness.light,
    colors: VerreColors.light,
    shadows: VerreShadows.light,
  );

  static VerreTheme of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  final Brightness brightness;
  final VerreColors colors;
  final VerreShadows shadows;
  final VerreTextStyles text;
  final VerreSpacing space;
  final VerreRadii radius;
  final VerreEffects effects;

  @override
  VerreTheme copyWith({
    Brightness? brightness,
    VerreColors? colors,
    VerreShadows? shadows,
    VerreTextStyles? text,
    VerreSpacing? space,
    VerreRadii? radius,
    VerreEffects? effects,
  }) {
    return VerreTheme(
      brightness: brightness ?? this.brightness,
      colors: colors ?? this.colors,
      shadows: shadows ?? this.shadows,
      text: text ?? this.text,
      space: space ?? this.space,
      radius: radius ?? this.radius,
      effects: effects ?? this.effects,
    );
  }

  @override
  VerreTheme lerp(covariant VerreTheme? other, double t) {
    if (other == null) return this;
    final nearest = t < 0.5 ? this : other;
    return VerreTheme(
      brightness: nearest.brightness,
      colors: VerreColors.lerp(colors, other.colors, t),
      shadows: VerreShadows.lerp(shadows, other.shadows, t),
      text: VerreTextStyles.lerp(text, other.text, t),
      space: nearest.space,
      radius: nearest.radius,
      effects: nearest.effects,
    );
  }
}
