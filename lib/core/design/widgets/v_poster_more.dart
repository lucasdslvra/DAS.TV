import 'package:material_ui/material_ui.dart';

import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'v_focusable.dart';
import 'v_icon.dart';
import 'v_poster.dart';

/// Tuile « Voir plus » au bout d'une rangée d'affiches (fiche Poster ;
/// Accueil, demande du 14/12/2026) : même taille, même rayon et même focus
/// qu'une [VPoster], sur un fond `surface-1` ; une flèche dans un rond,
/// puis [label]. Mène à l'écran qui montre toute la liste.
class VPosterMore extends StatelessWidget {
  const VPosterMore({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = VPosterSize.regular,
  });

  final String label;
  final VoidCallback? onPressed;
  final VPosterSize size;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final small = size == VPosterSize.small;
    final tv = FormFactor.of(context) == FormFactor.tv;
    final radius = BorderRadius.circular(
      small
          ? VerreMetrics.posterRadiusSm
          : tv
          ? VerreMetrics.posterRadiusTv
          : verre.radius.md,
    );
    final circle = tv
        ? VerreMetrics.posterMoreCircleTv
        : small
        ? VerreMetrics.posterMoreCircleSm
        : VerreMetrics.posterMoreCircle;
    return SizedBox(
      width: VPoster.widthOf(context, size),
      child: VFocusable(
        onPressed: onPressed,
        borderRadius: radius,
        semanticLabel: label,
        showShadow: false,
        builder: (context, state) => AnimatedContainer(
          duration: verre.effects.durationFocus,
          decoration: BoxDecoration(
            color: colors.surface1,
            borderRadius: radius,
            border: Border.all(
              color: colors.glassBorder,
              width: VerreMetrics.glassBorderWidth,
            ),
            boxShadow: state.highlighted ? verre.shadows.focus : null,
          ),
          foregroundDecoration: tv && state.highlighted
              ? BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(
                    color: VerreMetrics.tvFocusRingColor,
                    width: VerreMetrics.tvFocusRingWidth,
                    strokeAlign: BorderSide.strokeAlignOutside,
                  ),
                )
              : null,
          child: AspectRatio(
            aspectRatio: VerreMetrics.posterAspectRatio,
            child: ExcludeSemantics(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: circle,
                    height: circle,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: state.highlighted
                          ? colors.textPrimary
                          : colors.glass,
                    ),
                    alignment: Alignment.center,
                    child: VIcon(
                      VIcons.right,
                      size: circle * VerreMetrics.posterMoreIconRatio,
                      color: state.highlighted ? colors.bg : colors.textPrimary,
                    ),
                  ),
                  SizedBox(height: verre.space.s3),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: verre.space.s2),
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: verre.text.callout.copyWith(
                        fontSize: tv
                            ? VerreMetrics.posterCaptionFontSizeTv
                            : VerreMetrics.posterCaptionFontSize,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
