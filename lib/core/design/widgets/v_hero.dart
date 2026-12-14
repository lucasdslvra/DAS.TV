import 'package:material_ui/material_ui.dart';

import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import '../tokens/verre_tokens.g.dart';
import 'v_progress.dart';

/// Bandeau de l'accueil, PC et TV (fiche Hero) : image, voiles, puis
/// sur-titre, titre et actions en bas à gauche. Sur mobile, utiliser
/// `VFeatureCard`.
///
/// - Avec [art] : texte `on-media` quel que soit le thème, voile latéral et
///   fondu vers `bg`.
/// - Sans image (pas de guide, ou programme sans `<icon>`) : fond
///   `surface-1`, couleurs du thème (le blanc `on-media` serait illisible
///   sur `surface-1` en thème clair, décision US14) et [placeholder] (le
///   logo de la chaîne) à droite du texte, si la place le permet.
///
/// Hauteur 640 px sur PC, tout l'écran sur TV ; le hero s'allonge si le
/// texte agrandi l'exige. [topBar] se pose en haut, sur l'image. Sur TV
/// (`.v-tv .v-hero`), titre `tv-display`, marges `space-tv` et tailles
/// agrandies ; le texte s'élargit à 900 px.
///
/// Fiche d'un film (PC-09, US06) : [meta] remplace le sur-titre par la
/// ligne `.v-detail-meta` (année, durée, genre, badges 4K…), et
/// [contentMaxWidth] élargit le texte (620 px).
class VHero extends StatelessWidget {
  const VHero({
    super.key,
    required this.title,
    this.badge,
    this.eyebrow,
    this.description,
    this.progress,
    this.progressLabel,
    this.actions = const [],
    this.art,
    this.placeholder,
    this.topBar,
    this.meta = const [],
    this.contentMaxWidth = VerreMetrics.heroContentMaxWidth,
    this.contentBottom,
    this.fadeHeight,
  });

  /// Titre `display`, sur deux lignes au plus.
  final String title;

  /// Badge du sur-titre (EN DIRECT).
  final Widget? badge;

  /// Texte du sur-titre, en capitales (chaîne · horaire).
  final String? eyebrow;

  /// Description, sur deux lignes au plus.
  final String? description;

  /// Avancement du programme (`__progress`, US04) et temps restant à
  /// droite de la barre (« 34 min restantes »).
  final double? progress;
  final String? progressLabel;

  /// Boutons (Regarder, Guide, favori).
  final List<Widget> actions;

  /// Image plein cadre.
  final Widget? art;

  /// Affiché à droite du texte quand il n'y a pas d'image.
  final Widget? placeholder;

  /// Barre de navigation posée sur le hero.
  final Widget? topBar;

  /// Ligne au-dessus du titre (`.v-detail-meta`) : textes et badges.
  final List<Widget> meta;

  /// Largeur maximale du texte : 580 px, 620 px pour une fiche.
  final double contentMaxWidth;

  /// Distance entre le bas du hero et le bas du texte ; par défaut 96 px
  /// (PC) et 300 px (TV). TV-04 la porte à 390 px au-dessus de la rangée,
  /// TV-09 la réduit à 150 px.
  final double? contentBottom;

  /// Hauteur du fondu vers `bg` en bas du hero ; par défaut 260 px
  /// (TV-04 : 460 px, sous la rangée qui dépasse).
  final double? fadeHeight;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final formFactor = FormFactor.of(context);
    final tv = formFactor == FormFactor.tv;
    final margin = formFactor.pageMargin(verre.space);
    final maxWidth = tv ? VerreMetrics.heroContentMaxWidthTv : contentMaxWidth;
    final gap = tv
        ? VerreMetrics.heroContentGapTv
        : VerreMetrics.heroContentGap;
    final contentBottom =
        this.contentBottom ??
        (tv
            ? VerreMetrics.heroContentBottomTv
            : VerreMetrics.heroContentBottom);
    final eyebrowSize = tv
        ? VerreMetrics.heroEyebrowFontSizeTv
        : VerreMetrics.heroEyebrowFontSize;
    final actionsGap = tv
        ? VerreMetrics.heroActionsGapTv
        : VerreMetrics.heroActionsGap;
    final height = formFactor.heroHeight ?? MediaQuery.sizeOf(context).height;
    final art = this.art;
    final onMedia = art != null;
    final primary = onMedia ? colors.onMedia : colors.textPrimary;
    final secondary = onMedia
        ? colors.onMedia.withValues(
            alpha: VerreMetrics.heroOnMediaSecondaryOpacity,
          )
        : colors.textSecondary;

    final eyebrow = this.eyebrow;
    final description = this.description;
    final content = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (meta.isNotEmpty) ...[
            DefaultTextStyle.merge(
              style: verre.text.callout.copyWith(
                fontSize: tv
                    ? VerreMetrics.detailMetaFontSizeTv
                    : VerreMetrics.detailMetaFontSize,
                color: secondary,
              ),
              child: Wrap(
                spacing: tv
                    ? VerreMetrics.detailMetaGapTv
                    : VerreMetrics.detailMetaGap,
                runSpacing: tv
                    ? VerreMetrics.detailMetaRunGapTv
                    : VerreMetrics.detailMetaRunGap,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: meta,
              ),
            ),
            SizedBox(height: gap),
          ],
          if (badge != null || eyebrow != null) ...[
            Wrap(
              spacing: tv
                  ? VerreMetrics.heroEyebrowGapTv
                  : VerreMetrics.heroEyebrowGap,
              runSpacing: verre.space.s1,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ?badge,
                if (eyebrow != null)
                  Text(
                    eyebrow.toUpperCase(),
                    style: verre.text.footnote.copyWith(
                      fontSize: eyebrowSize,
                      fontWeight: VerreMetrics.heroEyebrowWeight,
                      letterSpacing:
                          eyebrowSize * VerreMetrics.heroEyebrowLetterSpacingEm,
                      color: secondary,
                    ),
                  ),
              ],
            ),
            SizedBox(height: gap),
          ],
          Semantics(
            header: true,
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: (tv ? verre.text.tvDisplay : verre.text.display).copyWith(
                color: primary,
              ),
            ),
          ),
          if (description != null) ...[
            SizedBox(height: gap),
            Text(
              description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: verre.text.body.copyWith(
                fontSize: tv
                    ? VerreMetrics.heroDescFontSizeTv
                    : VerreMetrics.heroDescFontSize,
                height: tv
                    ? VerreMetrics.heroDescLineHeightTv
                    : VerreMetrics.heroDescLineHeight,
                color: secondary,
              ),
            ),
          ],
          if (progress != null) ...[
            SizedBox(height: gap),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: tv
                      ? VerreMetrics.heroProgressWidthTv
                      : VerreMetrics.heroProgressWidth,
                  child: VProgress(
                    value: progress!,
                    size: VProgressSize.medium,
                    tone: onMedia ? VProgressTone.media : VProgressTone.neutral,
                  ),
                ),
                if (progressLabel != null) ...[
                  const SizedBox(width: VerreMetrics.heroProgressGap),
                  Flexible(
                    child: Text(
                      progressLabel!,
                      style: verre.text.callout.copyWith(
                        fontSize: tv
                            ? VerreMetrics.heroProgressFontSizeTv
                            : VerreMetrics.heroProgressFontSize,
                        color: onMedia
                            ? colors.onMedia.withValues(
                                alpha: VerreMetrics.heroProgressOpacity,
                              )
                            : colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
          if (actions.isNotEmpty) ...[
            SizedBox(height: gap + VerreMetrics.heroActionsTop),
            FocusTraversalGroup(
              child: Wrap(
                spacing: actionsGap,
                runSpacing: actionsGap,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: actions,
              ),
            ),
          ],
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final logoStart = margin + maxWidth + verre.space.s10;
        final showPlaceholder =
            !onMedia &&
            placeholder != null &&
            width - logoStart - margin >= VerreMetrics.heroLogoMinWidth;
        return ClipRect(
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
                    decoration: BoxDecoration(gradient: VerreMetrics.heroScrim),
                  ),
                ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: fadeHeight ?? VerreMetrics.heroFadeHeight,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [colors.bg, colors.bg.withValues(alpha: 0)],
                    ),
                  ),
                ),
              ),
              if (showPlaceholder)
                PositionedDirectional(
                  start: logoStart,
                  end: margin,
                  top: VerreMetrics.heroTopReserve,
                  bottom: contentBottom,
                  child: Center(
                    child: SizedBox.fromSize(
                      size: VerreMetrics.heroLogoSize,
                      child: placeholder,
                    ),
                  ),
                ),
              // Le contenu donne sa taille au hero : au moins [height], plus
              // si le texte agrandi l'exige.
              ConstrainedBox(
                constraints: BoxConstraints(minWidth: width, minHeight: height),
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    margin,
                    VerreMetrics.heroTopReserve,
                    margin,
                    contentBottom,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.bottomStart,
                    widthFactor: 1,
                    heightFactor: 1,
                    child: content,
                  ),
                ),
              ),
              if (topBar case final bar?)
                Positioned(top: 0, left: 0, right: 0, child: bar),
            ],
          ),
        );
      },
    );
  }
}
