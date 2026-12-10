import 'package:material_ui/material_ui.dart';

import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'v_focusable.dart';
import 'v_icon.dart';

/// Ligne d'épisode de la fiche série (fiche Episode, US07) : vignette 16:9,
/// numéro et titre, durée, résumé, barre de progression ou mention « Vu ».
///
/// [seenLabel] non nul affiche la mention « Vu » avec l'icône check, en
/// `success` (épisode vu à plus de 90 %, RG9). [progress] pose la barre de
/// reprise sur la vignette.
///
/// [compact] (`--compact`, mobile) : vignette de 128 px, durée sous le
/// titre. [divider] trace le filet du bas (tous sauf le dernier).
class VEpisode extends StatelessWidget {
  const VEpisode({
    super.key,
    required this.title,
    required this.onPressed,
    this.meta,
    this.description,
    this.image,
    this.progress,
    this.seenLabel,
    this.compact = false,
    this.divider = true,
    this.semanticLabel,
  });

  /// « 4. La frontière ».
  final String title;
  final VoidCallback? onPressed;

  /// Durée (« 48 min ») ou temps restant.
  final String? meta;
  final String? description;

  /// Vignette, chargée à l'affichage.
  final ImageProvider? image;

  /// Reprise, de 0 à 1 ; `null` : pas de barre.
  final double? progress;

  /// « Vu » ; `null` : épisode pas encore vu.
  final String? seenLabel;
  final bool compact;
  final bool divider;

  /// Annoncé à la place du titre, de la durée et de « Vu ».
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final radius = BorderRadius.circular(verre.radius.sm);
    final titleStyle = verre.text.body.copyWith(
      fontSize: compact
          ? VerreMetrics.episodeTitleFontSizeCompact
          : VerreMetrics.episodeTitleFontSize,
      fontWeight: VerreMetrics.episodeTitleWeight,
      color: colors.textPrimary,
    );
    final metaStyle = verre.text.footnote.copyWith(color: colors.textSecondary);
    final descStyle = verre.text.body.copyWith(
      fontSize: compact
          ? VerreMetrics.episodeDescFontSizeCompact
          : VerreMetrics.episodeDescFontSize,
      height: compact
          ? VerreMetrics.episodeDescLineHeightCompact
          : VerreMetrics.episodeDescLineHeight,
      color: colors.textSecondary,
    );
    final meta = this.meta;
    final description = this.description;
    final seenLabel = this.seenLabel;
    final progress = this.progress;
    final label = semanticLabel ?? [title, ?meta, ?seenLabel].join(', ');

    final thumb = SizedBox(
      width: compact
          ? VerreMetrics.episodeThumbWidthCompact
          : VerreMetrics.episodeThumbWidth,
      child: ClipRRect(
        borderRadius: radius,
        child: AspectRatio(
          aspectRatio: VerreMetrics.episodeThumbAspectRatio,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: colors.surface1),
              if (image case final image?)
                Image(
                  image: image,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  gaplessPlayback: true,
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox.shrink(),
                ),
              if (progress != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: VerreMetrics.episodeBarHeight,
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
          ),
        ),
      ),
    );

    final titleText = Text(
      title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: titleStyle,
    );
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (compact || meta == null)
          titleText
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: titleText),
              const SizedBox(width: VerreMetrics.episodeTitleGap),
              Text(meta, style: metaStyle),
            ],
          ),
        if (compact && meta != null) ...[
          const SizedBox(height: VerreMetrics.episodeLineGap),
          Text(meta, style: metaStyle),
        ],
        if (description != null) ...[
          const SizedBox(height: VerreMetrics.episodeLineGap),
          Text(
            description,
            maxLines: compact ? 2 : 3,
            overflow: TextOverflow.ellipsis,
            style: descStyle,
          ),
        ],
        if (seenLabel != null) ...[
          const SizedBox(height: VerreMetrics.episodeLineGap),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              VIcon(VIcons.check, size: VIcon.sm, color: colors.success),
              const SizedBox(width: VerreMetrics.episodeSeenGap),
              Text(
                seenLabel,
                style: verre.text.footnote.copyWith(
                  fontSize: VerreMetrics.episodeSeenFontSize,
                  fontWeight: VerreMetrics.episodeSeenWeight,
                  color: colors.success,
                ),
              ),
            ],
          ),
        ],
      ],
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        border: divider
            ? Border(bottom: BorderSide(color: colors.separator))
            : null,
      ),
      child: VFocusable(
        onPressed: onPressed,
        borderRadius: radius,
        semanticLabel: label,
        showShadow: false,
        focusScale: 1,
        builder: (context, state) => AnimatedContainer(
          duration: verre.effects.durationFocus,
          decoration: BoxDecoration(
            borderRadius: radius,
            color: state.highlighted ? colors.surface1 : null,
          ),
          padding: const EdgeInsets.symmetric(
            vertical: VerreMetrics.episodePaddingY,
          ),
          child: ExcludeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                thumb,
                const SizedBox(width: VerreMetrics.episodeGap),
                Expanded(child: body),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
