import 'package:material_ui/material_ui.dart';

import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import '../tokens/verre_tokens.g.dart';
import 'v_focusable.dart';
import 'v_progress.dart';

/// Carte vedette, équivalent mobile du hero (fiche Carte vedette) : carte
/// arrondie de 176 px avec l'image, le badge, la légende et le titre.
/// Toute la carte est cliquable. Une seule par écran, sous l'en-tête.
///
/// - Avec [art] : texte `on-media`, voile sombre en bas.
/// - Sans image (avant l'EPG, US04) : fond `surface-1`, couleurs du thème
///   (décision US14) et [placeholder] (le logo de la chaîne) en haut à
///   droite.
///
/// La carte s'allonge si le texte agrandi l'exige.
class VFeatureCard extends StatelessWidget {
  const VFeatureCard({
    super.key,
    required this.title,
    required this.onPressed,
    this.badge,
    this.caption,
    this.art,
    this.placeholder,
    this.progress,
    this.semanticLabel,
  });

  final String title;
  final VoidCallback? onPressed;

  /// Badge en haut à gauche (EN DIRECT).
  final Widget? badge;

  /// Légende au-dessus du titre, en capitales (chaîne · temps restant).
  final String? caption;

  /// Image plein cadre.
  final Widget? art;

  /// Affiché en haut à droite quand il n'y a pas d'image.
  final Widget? placeholder;

  /// Avancement du programme en cours, sous le titre (US04).
  final double? progress;

  /// Ce que fait la carte (« Regarder Canal Nord ») ; le titre par défaut.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final art = this.art;
    final onMedia = art != null;
    final primary = onMedia ? colors.onMedia : colors.textPrimary;
    final secondary = onMedia
        ? colors.onMedia.withValues(alpha: VerreMetrics.featureCaptionOpacity)
        : colors.textSecondary;
    final radius = BorderRadius.circular(verre.radius.xl);
    final caption = this.caption;

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (caption != null)
          Text(
            caption.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: verre.text.caption.copyWith(color: secondary),
          ),
        if (caption != null)
          const SizedBox(height: VerreMetrics.featureBodyGap),
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: verre.text.title3.copyWith(
            fontSize: VerreMetrics.featureTitleFontSize,
            fontWeight: VerreMetrics.featureTitleWeight,
            letterSpacing:
                VerreMetrics.featureTitleFontSize *
                VerreMetrics.featureTitleLetterSpacingEm,
            color: primary,
          ),
        ),
        if (progress != null) ...[
          const SizedBox(height: VerreMetrics.featureBodyGap),
          VProgress(
            value: progress!,
            tone: onMedia ? VProgressTone.media : VProgressTone.neutral,
          ),
        ],
      ],
    );

    return VFocusable(
      onPressed: onPressed,
      borderRadius: radius,
      semanticLabel: semanticLabel ?? title,
      builder: (context, state) => ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            // Fond sombre sous l'image : le texte `on-media` reste lisible tant
            // qu'elle charge ou si elle échoue.
            Positioned.fill(
              child: ColoredBox(
                color: onMedia ? VerreColors.dark.bg : colors.surface1,
                child: art,
              ),
            ),
            if (onMedia)
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: VerreMetrics.featureScrim,
                  ),
                ),
              ),
            if (!onMedia && placeholder != null)
              Positioned(
                top: VerreMetrics.featureBadgeInset,
                right: VerreMetrics.featureBodyInset,
                width: VerreMetrics.featureLogoSize.width,
                height: VerreMetrics.featureLogoSize.height,
                child: placeholder!,
              ),
            if (badge case final badge?)
              Positioned(
                top: VerreMetrics.featureBadgeInset,
                left: VerreMetrics.featureBadgeInset,
                child: badge,
              ),
            // Le texte donne sa taille à la carte : au moins 176 px, plus si
            // le texte agrandi l'exige.
            ExcludeSemantics(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: double.infinity,
                  minHeight: VerreMetrics.featureHeight,
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    VerreMetrics.featureBodyInset,
                    VerreMetrics.featureBadgeInset +
                        VerreMetrics.featureLogoSize.height,
                    VerreMetrics.featureBodyInset,
                    VerreMetrics.featureBodyInset,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.bottomStart,
                    widthFactor: 1,
                    heightFactor: 1,
                    child: body,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
