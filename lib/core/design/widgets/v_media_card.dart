import 'package:material_ui/material_ui.dart';

import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import '../tokens/verre_tokens.g.dart';
import 'v_focusable.dart';

/// Carte média (fiche MediaCard) : image 16:9 avec le titre posé dessus et
/// la barre de reprise, puis une ligne de méta (« S1 · É4 — La frontière »
/// à gauche, « 18 min restantes » à droite).
///
/// Rangée « Reprendre » (US08). Largeur du format : 320 px sur PC, 240 px
/// sur mobile (`--sm`), 420 px sur TV. Sans [image], la surface reste
/// sombre sous le titre. Au focus, la carte grandit (`focus-scale`) et
/// l'image se soulève (`shadow-focus`). Sur TV (`.v-tv .v-media-card`),
/// tailles agrandies et liseré blanc de 4 px autour de l'image focalisée.
class VMediaCard extends StatelessWidget {
  const VMediaCard({
    super.key,
    required this.title,
    required this.onPressed,
    this.image,
    this.progress,
    this.meta,
    this.trailing,
    this.semanticLabel,
    this.width,
    this.placeholder,
    this.badge,
  });

  /// Titre posé sur l'image (film ou série).
  final String title;
  final VoidCallback? onPressed;

  /// Image 16:9, chargée à l'affichage.
  final ImageProvider? image;

  /// Avancement de 0 à 1 ; `null` : pas de barre.
  final double? progress;

  /// Méta de gauche, en gras ; sans elle ni [trailing], pas de ligne.
  final String? meta;

  /// Méta de droite, en secondaire (temps qui reste).
  final String? trailing;

  /// Annonce des lecteurs d'écran ; par défaut le titre et la méta.
  final String? semanticLabel;

  /// Largeur imposée ; par défaut celle du [FormFactor] (440 dans la
  /// Recherche TV, TV-13).
  final double? width;

  /// Au centre de l'image quand il n'y en a pas : logo de la chaîne
  /// (Recherche TV, TV-13).
  final Widget? placeholder;

  /// En haut à gauche de l'image : badge DIRECT (TV-13).
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final formFactor = FormFactor.of(context);
    final small = formFactor == FormFactor.mobile;
    final tv = formFactor == FormFactor.tv;
    final width = this.width ?? formFactor.mediaCardWidth;
    final radius = BorderRadius.circular(
      tv ? VerreMetrics.mediaCardRadiusTv : verre.radius.lg,
    );
    final titleSize = tv
        ? VerreMetrics.mediaCardOverlayTitleFontSizeTv
        : small
        ? VerreMetrics.mediaCardTitleFontSizeSm
        : VerreMetrics.mediaCardTitleFontSize;
    final metaSize = tv
        ? VerreMetrics.mediaCardMetaFontSizeTv
        : small
        ? VerreMetrics.mediaCardMetaFontSizeSm
        : VerreMetrics.mediaCardMetaFontSize;
    final metaStyle = verre.text.footnote.copyWith(
      fontSize: metaSize,
      height: tv
          ? VerreMetrics.mediaCardMetaLineHeightTv
          : VerreMetrics.mediaCardMetaLineHeight,
    );
    final titleInsetX = tv
        ? VerreMetrics.mediaCardOverlayTitleLeftTv
        : VerreMetrics.mediaCardTitleInsetX;
    final gap = tv ? VerreMetrics.mediaCardGapTv : VerreMetrics.mediaCardGap;
    final meta = this.meta;
    final trailing = this.trailing;
    final progress = this.progress;
    final image = this.image;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final label = semanticLabel ?? [title, ?meta, ?trailing].join(', ');

    final art = Stack(
      fit: StackFit.expand,
      children: [
        // Fond sombre sous l'image : le titre `on-media` reste lisible tant
        // qu'elle charge ou si elle échoue.
        ColoredBox(color: VerreColors.dark.surface2),
        if (image == null && placeholder != null)
          Align(
            alignment: VerreMetrics.mediaCardPlaceholderAlignment,
            child: placeholder,
          ),
        if (image != null)
          Image(
            image: ResizeImage(
              image,
              width: (width * ratio).round(),
              policy: ResizeImagePolicy.fit,
            ),
            fit: BoxFit.cover,
            gaplessPlayback: true,
            excludeFromSemantics: true,
            frameBuilder: (context, child, frame, synchronous) =>
                AnimatedOpacity(
                  opacity: frame == null ? 0 : 1,
                  duration: verre.effects.durationFocus,
                  child: child,
                ),
            errorBuilder: (context, error, stackTrace) =>
                const SizedBox.shrink(),
          ),
        const DecoratedBox(
          decoration: BoxDecoration(gradient: VerreMetrics.featureScrim),
        ),
        Positioned(
          left: titleInsetX,
          right: titleInsetX,
          bottom: tv
              ? VerreMetrics.mediaCardOverlayTitleBottomTv
              : VerreMetrics.mediaCardTitleInsetBottom,
          child: Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: verre.text.headline.copyWith(
              fontSize: titleSize,
              height: VerreMetrics.mediaCardTitleLineHeight,
              fontWeight: VerreMetrics.mediaCardTitleWeight,
              letterSpacing:
                  titleSize * VerreMetrics.mediaCardTitleLetterSpacingEm,
              color: colors.onMedia,
            ),
          ),
        ),
        if (badge case final badge?)
          Positioned(
            left: tv
                ? VerreMetrics.mediaCardBadgeInsetTv
                : VerreMetrics.mediaCardBadgeInset,
            top: tv
                ? VerreMetrics.mediaCardBadgeInsetTv
                : VerreMetrics.mediaCardBadgeInset,
            child: badge,
          ),
        if (progress != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: tv
                ? VerreMetrics.mediaCardBarHeightTv
                : VerreMetrics.mediaCardBarHeight,
            child: ColoredBox(
              color: colors.mediaTrack,
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: progress.clamp(0.0, 1.0),
                child: ColoredBox(color: colors.onMedia),
              ),
            ),
          ),
      ],
    );

    return SizedBox(
      width: width,
      child: VFocusable(
        onPressed: onPressed,
        borderRadius: radius,
        semanticLabel: label,
        // L'ombre ne soulève que l'image, pas la méta.
        showShadow: false,
        builder: (context, state) => ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: verre.effects.durationFocus,
                decoration: BoxDecoration(
                  borderRadius: radius,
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
                child: ClipRRect(
                  borderRadius: radius,
                  child: AspectRatio(aspectRatio: 16 / 9, child: art),
                ),
              ),
              if (meta != null || trailing != null) ...[
                SizedBox(height: gap),
                // Une seule ligne : la rangée prend la hauteur d'une carte
                // modèle. Texte agrandi : la méta se coupe d'abord, le temps
                // restant garde au plus la moitié de la largeur.
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        meta ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: metaStyle.copyWith(
                          fontWeight: VerreMetrics.mediaCardMetaWeight,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    if (trailing != null) ...[
                      const SizedBox(width: VerreMetrics.mediaCardMetaGap),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: (width - VerreMetrics.mediaCardMetaGap) / 2,
                        ),
                        child: Text(
                          trailing,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: metaStyle.tabular.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
