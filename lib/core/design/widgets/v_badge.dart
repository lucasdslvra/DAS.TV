import 'package:material_ui/material_ui.dart';

import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';

/// Variantes de la fiche Badges.
enum VBadgeTone {
  /// `surface-2` : 4K, HD, NOUVEAU.
  neutral,

  /// Rouge `live` et point blanc : EN DIRECT, seul usage du rouge.
  live,

  /// Liseré `glass-border`, sur image.
  outline,

  /// Texte seul, états de source.
  success,
  warning,
  danger,
}

/// Petite étiquette en capitales (fiche Badges).
///
/// [label] est donné en casse normale : il est affiché en capitales et lu
/// tel quel par les lecteurs d'écran.
class VBadge extends StatelessWidget {
  const VBadge({
    super.key,
    required this.label,
    this.tone = VBadgeTone.neutral,
  });

  final String label;
  final VBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final (background, foreground) = switch (tone) {
      VBadgeTone.neutral => (colors.surface2, colors.textPrimary),
      VBadgeTone.live => (colors.live, colors.onMedia),
      VBadgeTone.outline => (null, colors.textSecondary),
      VBadgeTone.success => (null, colors.success),
      VBadgeTone.warning => (null, colors.warning),
      VBadgeTone.danger => (null, colors.danger),
    };
    final textOnly =
        tone == VBadgeTone.success ||
        tone == VBadgeTone.warning ||
        tone == VBadgeTone.danger;

    return Semantics(
      label: label,
      excludeSemantics: true,
      child: ConstrainedBox(
        // Hauteur minimale, pas fixe : le texte agrandi à 200 % reste lisible.
        constraints: const BoxConstraints(minHeight: VerreMetrics.badgeHeight),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(verre.radius.xs),
            border: tone == VBadgeTone.outline
                ? Border.all(
                    color: colors.glassBorder,
                    width: VerreMetrics.badgeOutlineWidth,
                  )
                : null,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: textOnly ? 0 : VerreMetrics.badgePaddingX,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (tone == VBadgeTone.live) ...[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.onMedia,
                      shape: BoxShape.circle,
                    ),
                    child: const SizedBox.square(
                      dimension: VerreMetrics.badgeLiveDotSize,
                    ),
                  ),
                  const SizedBox(width: VerreMetrics.badgeGap),
                ],
                Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  softWrap: false,
                  style: verre.text.caption.copyWith(
                    fontSize: VerreMetrics.badgeFontSize,
                    height: VerreMetrics.badgeLineHeight,
                    fontWeight: VerreMetrics.badgeWeight,
                    letterSpacing:
                        VerreMetrics.badgeFontSize *
                        VerreMetrics.badgeLetterSpacingEm,
                    color: foreground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
