import 'package:material_ui/material_ui.dart';

import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'src/v_glass.dart';
import 'v_focusable.dart';
import 'v_icon.dart';

/// Variantes de la fiche Bouton.
enum VButtonVariant {
  /// Blanc inversé : une seule action principale par écran.
  primary,

  /// Verre : action secondaire posée sur une image (hero, lecteur).
  glass,

  /// Plein : action secondaire sur `bg`.
  plain,

  /// Action destructive (supprimer une source).
  danger,

  /// Action tertiaire, texte `accent`.
  link,
}

enum VButtonSize {
  /// 52 px.
  regular,

  /// 40 px (`v-btn--sm`).
  small,
}

/// Bouton en pilule (fiche Bouton).
///
/// La hauteur est un minimum : le bouton grandit avec la taille du texte.
///
/// Sur TV (`.v-tv .v-btn`) : 68 px (56 px en petit), texte de 26 px (22),
/// icône de 28 px ; au focus, les variantes verre et plein passent en blanc
/// inversé.
class VButton extends StatelessWidget {
  const VButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = VButtonVariant.primary,
    this.size = VButtonSize.regular,
    this.icon,
    this.trailingIcon,
    this.block = false,
    this.focusNode,
    this.autofocus = false,
  });

  final String label;

  /// `null` : bouton désactivé (opacité 40 %).
  final VoidCallback? onPressed;
  final VButtonVariant variant;
  final VButtonSize size;

  /// Icône optionnelle avant le libellé.
  final VIcons? icon;

  /// Icône optionnelle après le libellé (chevron d'un filtre, PC-07).
  final VIcons? trailingIcon;

  /// Pleine largeur (`v-btn--block`, formulaires mobiles).
  final bool block;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final small = size == VButtonSize.small;
    final tv = FormFactor.of(context) == FormFactor.tv;
    final link = variant == VButtonVariant.link;
    final radius = BorderRadius.circular(verre.radius.full);

    final (background, foreground) = switch (variant) {
      VButtonVariant.primary => (colors.inverseBg, colors.inverseText),
      VButtonVariant.glass => (colors.glass, colors.textPrimary),
      VButtonVariant.plain => (colors.surface1, colors.textPrimary),
      VButtonVariant.danger => (colors.surface1, colors.danger),
      VButtonVariant.link => (null, colors.accent),
    };
    final baseStyle = small
        ? verre.text.callout.copyWith(fontWeight: VerreMetrics.buttonSmWeight)
        : verre.text.headline;
    final textStyle = tv
        ? baseStyle.copyWith(
            fontSize: small
                ? VerreMetrics.buttonFontSizeSmTv
                : VerreMetrics.buttonFontSizeTv,
          )
        : baseStyle;
    final paddingX = link
        ? VerreMetrics.buttonLinkPaddingX
        : tv
        ? (small
              ? VerreMetrics.buttonPaddingXSmTv
              : VerreMetrics.buttonPaddingXTv)
        : small
        ? VerreMetrics.buttonPaddingXSm
        : VerreMetrics.buttonPaddingX;
    final minHeight = link
        ? 0.0
        : tv
        ? (small ? VerreMetrics.buttonHeightSmTv : VerreMetrics.buttonHeightTv)
        : small
        ? VerreMetrics.buttonHeightSm
        : VerreMetrics.buttonHeight;
    final gap = tv
        ? VerreMetrics.buttonGapTv
        : small
        ? VerreMetrics.buttonGapSm
        : VerreMetrics.buttonGap;
    final iconSize = tv ? VerreMetrics.buttonIconSizeTv : VIcon.md;
    // Fiche Focus TV : verre et plein passent en blanc inversé au focus.
    final invertsOnFocus =
        variant == VButtonVariant.glass || variant == VButtonVariant.plain;

    final content = Row(
      mainAxisSize: block ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          VIcon(icon!, size: iconSize),
          SizedBox(width: gap),
        ],
        Flexible(child: Text(label, textAlign: TextAlign.center)),
        if (trailingIcon != null) ...[
          SizedBox(width: gap),
          VIcon(
            trailingIcon!,
            size: tv
                ? iconSize
                : small
                ? VIcon.sm
                : VIcon.md,
          ),
        ],
      ],
    );

    Widget surface(Widget child, {required bool inverse}) {
      if (inverse) {
        return DecoratedBox(
          decoration: BoxDecoration(
            color: colors.inverseBg,
            borderRadius: radius,
          ),
          child: child,
        );
      }
      if (variant == VButtonVariant.glass) {
        return VGlass(borderRadius: radius, child: child);
      }
      return DecoratedBox(
        decoration: BoxDecoration(color: background, borderRadius: radius),
        child: child,
      );
    }

    final button = VFocusable(
      onPressed: onPressed,
      borderRadius: radius,
      showShadow: !link,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: (context, state) {
        final inverse = invertsOnFocus && state.tv && state.highlighted;
        final color = inverse ? colors.inverseText : foreground;
        return surface(
          inverse: inverse,
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: paddingX),
              child: IconTheme.merge(
                data: IconThemeData(color: color),
                child: DefaultTextStyle.merge(
                  style: textStyle.copyWith(color: color),
                  child: content,
                ),
              ),
            ),
          ),
        );
      },
    );

    return Opacity(
      opacity: onPressed == null ? VerreMetrics.disabledOpacity : 1,
      child: block ? SizedBox(width: double.infinity, child: button) : button,
    );
  }
}
