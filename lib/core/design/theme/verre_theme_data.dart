import 'package:material_ui/material_ui.dart';

import '../tokens/verre_tokens.g.dart';
import 'verre_metrics.dart';
import 'verre_theme.dart';

/// `ThemeData` de l'application : Inter, couleurs Verre et extension
/// [VerreTheme], aux effets réduits sur un appareil faible
/// ([reducedEffects], [VerreTheme.reduced]).
///
/// Le `ColorScheme` et le `TextTheme` sont dérivés des tokens pour que les
/// rares widgets Material utilisés tels quels restent cohérents.
ThemeData buildVerreTheme(
  Brightness brightness, {
  bool reducedEffects = false,
}) {
  final base = VerreTheme.of(brightness);
  final verre = reducedEffects ? base.reduced() : base;
  final c = verre.colors;
  final t = verre.text;

  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.inverseBg,
    onPrimary: c.inverseText,
    secondary: c.accent,
    onSecondary: c.onMedia,
    error: c.danger,
    onError: c.inverseText,
    surface: c.bg,
    onSurface: c.textPrimary,
    onSurfaceVariant: c.textSecondary,
    surfaceContainerLowest: c.bg,
    surfaceContainerLow: c.surface1,
    surfaceContainer: c.surface1,
    surfaceContainerHigh: c.surface2,
    surfaceContainerHighest: c.surface2,
    outline: c.separator,
    outlineVariant: c.glassBorder,
    shadow: c.scrim,
    scrim: c.scrim,
    inverseSurface: c.inverseBg,
    onInverseSurface: c.inverseText,
  );

  final textTheme = TextTheme(
    displayLarge: t.tvDisplay,
    displayMedium: t.display,
    displaySmall: t.title1,
    headlineLarge: t.title1,
    headlineMedium: t.title2,
    headlineSmall: t.title3,
    titleLarge: t.title3,
    titleMedium: t.headline,
    titleSmall: t.callout,
    bodyLarge: t.body,
    bodyMedium: t.body,
    bodySmall: t.footnote,
    labelLarge: t.headline,
    labelMedium: t.callout,
    labelSmall: t.caption,
  ).apply(bodyColor: c.textPrimary, displayColor: c.textPrimary);

  return ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: VerreTextStyles.fontSans,
    textTheme: textTheme,
    scaffoldBackgroundColor: c.bg,
    canvasColor: c.bg,
    // Le focus Verre passe par la profondeur (VFocusable), pas par la
    // surbrillance Material.
    focusColor: c.inverseBg.withValues(alpha: 0),
    hoverColor: c.inverseBg.withValues(alpha: 0),
    splashFactory: NoSplash.splashFactory,
    iconTheme: IconThemeData(color: c.textPrimary, size: VerreMetrics.iconMd),
    tooltipTheme: TooltipThemeData(
      textStyle: t.footnote.copyWith(color: c.inverseText),
      decoration: BoxDecoration(
        color: c.inverseBg,
        borderRadius: BorderRadius.circular(verre.radius.sm),
      ),
    ),
    extensions: [verre],
  );
}
