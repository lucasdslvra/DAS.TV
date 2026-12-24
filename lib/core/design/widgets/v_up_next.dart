import 'package:material_ui/material_ui.dart';

import '../layout/form_factor.dart';
import '../layout/image_sizing.dart';
import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'src/v_glass.dart';
import 'v_button.dart';
import 'v_icon.dart';

/// Carte « Épisode suivant » du lecteur VOD (fiche UpNext, US07) : vignette
/// du suivant, compte à rebours, titre, « Lire maintenant » et « Annuler ».
///
/// Le widget n'a pas d'horloge : la feature fait le compte à rebours et
/// passe [countdownLabel] (« Épisode suivant dans 8 s »). Toujours sur la
/// vidéo : texte `on-media`, verre sombre. Sur TV (`.v-tv .v-upnext`) :
/// marges, vignette et coins agrandis, textes `tv-caption` et
/// `tv-headline`.
///
/// La largeur vient du parent, au plus [maxWidthOf].
class VUpNext extends StatelessWidget {
  const VUpNext({
    super.key,
    required this.countdownLabel,
    required this.title,
    required this.playLabel,
    required this.cancelLabel,
    required this.onPlay,
    required this.onCancel,
    this.image,
    this.autofocus = false,
    this.playFocusNode,
  });

  /// « Épisode suivant dans 8 s ».
  final String countdownLabel;

  /// « S1 · É5 — Le retour ».
  final String title;
  final String playLabel;
  final String cancelLabel;
  final VoidCallback onPlay;
  final VoidCallback onCancel;

  /// Vignette de l'épisode suivant.
  final ImageProvider? image;

  /// Donne le focus à « Lire maintenant » (clavier, télécommande).
  final bool autofocus;

  /// Nœud de focus de « Lire maintenant », pour que l'écran lui donne le
  /// focus quand un autre élément l'a déjà ([autofocus] ne suffit pas).
  final FocusNode? playFocusNode;

  /// Largeur de la carte selon le format.
  static double maxWidthOf(BuildContext context) =>
      FormFactor.of(context) == FormFactor.tv
      ? VerreMetrics.upNextWidthTv
      : VerreMetrics.upNextWidth;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final image = this.image;
    final tv = FormFactor.of(context) == FormFactor.tv;
    final actionsGap = tv
        ? VerreMetrics.upNextActionsGapTv
        : VerreMetrics.upNextActionsGap;
    return Semantics(
      container: true,
      liveRegion: true,
      child: VGlass(
        borderRadius: BorderRadius.circular(
          tv ? VerreMetrics.upNextRadiusTv : verre.radius.xl,
        ),
        blur: verre.effects.blurBar,
        color: colors.glassStrong,
        child: Padding(
          padding: EdgeInsets.all(
            tv ? VerreMetrics.upNextPaddingTv : VerreMetrics.upNextPadding,
          ),
          child: Row(
            children: [
              SizedBox(
                width: tv
                    ? VerreMetrics.upNextThumbWidthTv
                    : VerreMetrics.upNextThumbWidth,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                    tv
                        ? VerreMetrics.upNextThumbRadiusTv
                        : VerreMetrics.upNextThumbRadius,
                  ),
                  child: AspectRatio(
                    aspectRatio: VerreMetrics.episodeThumbAspectRatio,
                    child: ColoredBox(
                      color: colors.surface2,
                      child: image == null
                          ? null
                          : Image(
                              // Décodée à la taille affichée (ADR 0034).
                              image: ResizeImage.resizeIfNeeded(
                                imageCacheWidth(
                                  context,
                                  tv
                                      ? VerreMetrics.upNextThumbWidthTv
                                      : VerreMetrics.upNextThumbWidth,
                                ),
                                null,
                                image,
                              ),
                              fit: BoxFit.cover,
                              excludeFromSemantics: true,
                              errorBuilder: (context, error, stackTrace) =>
                                  const SizedBox.shrink(),
                            ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: tv ? VerreMetrics.upNextGapTv : VerreMetrics.upNextGap,
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      countdownLabel,
                      style: (tv ? verre.text.tvCaption : verre.text.caption)
                          .copyWith(
                            color: colors.onMedia.withValues(
                              alpha: VerreMetrics.upNextCaptionOpacity,
                            ),
                          ),
                    ),
                    SizedBox(
                      height: tv
                          ? VerreMetrics.upNextLineGapTv
                          : VerreMetrics.upNextLineGap,
                    ),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: (tv ? verre.text.tvHeadline : verre.text.headline)
                          .copyWith(color: colors.onMedia),
                    ),
                    SizedBox(
                      height: tv
                          ? VerreMetrics.upNextActionsTopTv
                          : VerreMetrics.upNextActionsTop,
                    ),
                    FocusTraversalGroup(
                      child: Wrap(
                        spacing: actionsGap,
                        runSpacing: actionsGap,
                        children: [
                          VButton(
                            label: playLabel,
                            icon: VIcons.play,
                            size: VButtonSize.small,
                            autofocus: autofocus,
                            focusNode: playFocusNode,
                            onPressed: onPlay,
                          ),
                          VButton(
                            label: cancelLabel,
                            variant: VButtonVariant.glass,
                            size: VButtonSize.small,
                            onPressed: onCancel,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
