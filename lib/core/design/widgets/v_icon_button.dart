import 'package:material_ui/material_ui.dart';

import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'src/v_glass.dart';
import 'v_focusable.dart';
import 'v_icon.dart';

/// Variantes de la fiche Bouton icône.
enum VIconButtonVariant {
  /// Verre : sur image et dans la barre du haut PC (par défaut).
  glass,

  /// `surface-1` : sur fond, sur mobile.
  solid,

  /// Blanc inversé : Pause dans le lecteur.
  primary,
}

enum VIconButtonSize {
  /// 40 px (mobile).
  small,

  /// 46 px.
  regular,

  /// 52 px, à côté d'un `VButton`.
  large,
}

/// Bouton rond à icône seule (fiche Bouton icône).
///
/// [semanticLabel] est obligatoire : il est lu par les lecteurs d'écran et
/// affiché en infobulle.
///
/// Sur TV (`.v-tv .v-icon-btn`) : 68 px, icône de 28 px, quelle que soit la
/// taille ; au focus, blanc inversé et agrandi à 1.1.
class VIconButton extends StatelessWidget {
  const VIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.variant = VIconButtonVariant.glass,
    this.size = VIconButtonSize.regular,
    this.focusNode,
    this.autofocus = false,
  });

  final VIcons icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final VIconButtonVariant variant;
  final VIconButtonSize size;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final radius = BorderRadius.circular(verre.radius.full);
    final tv = FormFactor.of(context) == FormFactor.tv;
    final diameter = tv
        ? VerreMetrics.iconButtonSizeTv
        : switch (size) {
            VIconButtonSize.small => VerreMetrics.iconButtonSizeSm,
            VIconButtonSize.regular => VerreMetrics.iconButtonSize,
            VIconButtonSize.large => VerreMetrics.iconButtonSizeLg,
          };
    final iconSize = tv ? VerreMetrics.iconButtonIconSizeTv : VIcon.md;

    Widget surface(Widget child, {required bool inverse}) => switch (variant) {
      _ when inverse => DecoratedBox(
        decoration: BoxDecoration(
          color: colors.inverseBg,
          borderRadius: radius,
        ),
        child: child,
      ),
      VIconButtonVariant.glass => VGlass(borderRadius: radius, child: child),
      VIconButtonVariant.solid => DecoratedBox(
        decoration: BoxDecoration(color: colors.surface1, borderRadius: radius),
        child: child,
      ),
      VIconButtonVariant.primary => DecoratedBox(
        decoration: BoxDecoration(
          color: colors.inverseBg,
          borderRadius: radius,
        ),
        child: child,
      ),
    };

    return Tooltip(
      message: semanticLabel,
      excludeFromSemantics: true,
      child: Opacity(
        opacity: onPressed == null ? VerreMetrics.disabledOpacity : 1,
        child: VFocusable(
          onPressed: onPressed,
          borderRadius: radius,
          focusScale: VerreMetrics.iconButtonFocusScale,
          semanticLabel: semanticLabel,
          focusNode: focusNode,
          autofocus: autofocus,
          builder: (context, state) {
            // Fiche Focus TV : blanc inversé au focus.
            final inverse =
                variant == VIconButtonVariant.primary ||
                (state.tv && state.highlighted);
            return surface(
              inverse: inverse,
              SizedBox.square(
                dimension: diameter,
                child: Center(
                  child: VIcon(
                    icon,
                    size: iconSize,
                    color: inverse ? colors.inverseText : colors.textPrimary,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
