import 'package:material_ui/material_ui.dart';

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
    final link = variant == VButtonVariant.link;
    final radius = BorderRadius.circular(verre.radius.full);

    final (background, foreground) = switch (variant) {
      VButtonVariant.primary => (colors.inverseBg, colors.inverseText),
      VButtonVariant.glass => (colors.glass, colors.textPrimary),
      VButtonVariant.plain => (colors.surface1, colors.textPrimary),
      VButtonVariant.danger => (colors.surface1, colors.danger),
      VButtonVariant.link => (null, colors.accent),
    };
    final textStyle = small
        ? verre.text.callout.copyWith(fontWeight: VerreMetrics.buttonSmWeight)
        : verre.text.headline;
    final paddingX = link
        ? VerreMetrics.buttonLinkPaddingX
        : small
        ? VerreMetrics.buttonPaddingXSm
        : VerreMetrics.buttonPaddingX;
    final minHeight = link
        ? 0.0
        : small
        ? VerreMetrics.buttonHeightSm
        : VerreMetrics.buttonHeight;
    final gap = small ? VerreMetrics.buttonGapSm : VerreMetrics.buttonGap;

    final content = Row(
      mainAxisSize: block ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[VIcon(icon!), SizedBox(width: gap)],
        Flexible(child: Text(label, textAlign: TextAlign.center)),
        if (trailingIcon != null) ...[
          SizedBox(width: gap),
          VIcon(trailingIcon!, size: small ? VIcon.sm : VIcon.md),
        ],
      ],
    );

    Widget surface(Widget child) {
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
      builder: (context, state) => surface(
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: paddingX),
            child: IconTheme.merge(
              data: IconThemeData(color: foreground),
              child: DefaultTextStyle.merge(
                style: textStyle.copyWith(color: foreground),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );

    return Opacity(
      opacity: onPressed == null ? VerreMetrics.disabledOpacity : 1,
      child: block ? SizedBox(width: double.infinity, child: button) : button,
    );
  }
}
