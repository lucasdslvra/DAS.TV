import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import '../../theme/verre_context.dart';
import '../../theme/verre_metrics.dart';

/// Panneau en verre dépoli : `glass` + `glass-border` + flou et saturation
/// de l'arrière-plan (`backdrop-filter: blur() saturate()`).
///
/// Sans flou (effets réduits d'un appareil faible, T11, ADR 0034) : pas de
/// `BackdropFilter`, coûteux pour un petit GPU, et un fond `glass-strong`,
/// plus couvrant, pour garder le texte lisible sur une image ou une vidéo.
///
/// Aide interne aux widgets Verre, pas une fiche de composant.
class VGlass extends StatelessWidget {
  const VGlass({
    super.key,
    required this.borderRadius,
    required this.child,
    this.blur,
    this.saturation = VerreMetrics.glassSaturation,
    this.color,
    this.shadows = const [],
  });

  final BorderRadius borderRadius;
  final Widget child;

  /// Écart type du flou ; `blur-glass` par défaut.
  final double? blur;
  final double saturation;

  /// Teinte du verre ; `glass` par défaut.
  final Color? color;

  /// Ombres extérieures (jamais dessinées sous le verre).
  final List<BoxShadow> shadows;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final sigma = blur ?? verre.effects.blurGlass;
    final border = Border.all(
      color: verre.colors.glassBorder,
      width: VerreMetrics.glassBorderWidth,
    );
    if (verre.reducesEffects || sigma <= 0) {
      return CustomPaint(
        painter: VOuterShadowPainter(
          shadows: shadows,
          borderRadius: borderRadius,
        ),
        child: ClipRRect(
          borderRadius: borderRadius,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color ?? verre.colors.glassStrong,
              borderRadius: borderRadius,
              border: border,
            ),
            child: child,
          ),
        ),
      );
    }
    return CustomPaint(
      painter: VOuterShadowPainter(
        shadows: shadows,
        borderRadius: borderRadius,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.compose(
            outer: ColorFilter.matrix(saturationMatrix(saturation)),
            inner: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color ?? verre.colors.glass,
              borderRadius: borderRadius,
              border: border,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Matrice `saturate(s)` des filtres CSS (coefficients de luminance Rec. 709).
List<double> saturationMatrix(double s) {
  const r = 0.2126, g = 0.7152, b = 0.0722;
  final i = 1 - s;
  return [
    r * i + s, g * i, b * i, 0, 0, //
    r * i, g * i + s, b * i, 0, 0, //
    r * i, g * i, b * i + s, 0, 0, //
    0, 0, 0, 1, 0, //
  ];
}

/// Dessine des ombres seulement à l'extérieur de la forme, comme
/// `box-shadow` en CSS : sous un panneau translucide, l'ombre ne doit pas
/// assombrir le verre.
class VOuterShadowPainter extends CustomPainter {
  const VOuterShadowPainter({
    required this.shadows,
    required this.borderRadius,
  });

  final List<BoxShadow> shadows;
  final BorderRadius borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    if (shadows.isEmpty) return;
    final rect = Offset.zero & size;
    final shape = borderRadius.toRRect(rect);
    canvas
      ..save()
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(rect.inflate(size.longestSide + 200))
          ..addRRect(shape),
      );
    for (final shadow in shadows) {
      canvas.drawRRect(
        shape.shift(shadow.offset).inflate(shadow.spreadRadius),
        shadow.toPaint(),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(VOuterShadowPainter oldDelegate) =>
      !listEquals(shadows, oldDelegate.shadows) ||
      borderRadius != oldDelegate.borderRadius;
}
