import 'package:material_ui/material_ui.dart';

import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';

/// Bandeau de l'accueil, PC et TV (fiche Hero) : image, voiles, puis
/// sur-titre, titre et actions en bas à gauche. Sur mobile, utiliser
/// `VFeatureCard`.
///
/// - Avec [art] : texte `on-media` quel que soit le thème, voile latéral et
///   fondu vers `bg`.
/// - Sans image (avant l'EPG, US04) : fond `surface-1`, couleurs du thème
///   (le blanc `on-media` serait illisible sur `surface-1` en thème clair,
///   décision US14) et [placeholder] (le logo de la chaîne) à droite du
///   texte, si la place le permet.
///
/// Hauteur 640 px sur PC, tout l'écran sur TV ; le hero s'allonge si le
/// texte agrandi l'exige. [topBar] se pose en haut, sur l'image.
class VHero extends StatelessWidget {
  const VHero({
    super.key,
    required this.title,
    this.badge,
    this.eyebrow,
    this.description,
    this.actions = const [],
    this.art,
    this.placeholder,
    this.topBar,
  });

  /// Titre `display`, sur deux lignes au plus.
  final String title;

  /// Badge du sur-titre (EN DIRECT).
  final Widget? badge;

  /// Texte du sur-titre, en capitales (chaîne · horaire).
  final String? eyebrow;

  /// Description, sur deux lignes au plus.
  final String? description;

  /// Boutons (Regarder, Guide, favori).
  final List<Widget> actions;

  /// Image plein cadre.
  final Widget? art;

  /// Affiché à droite du texte quand il n'y a pas d'image.
  final Widget? placeholder;

  /// Barre de navigation posée sur le hero.
  final Widget? topBar;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final formFactor = FormFactor.of(context);
    final margin = formFactor.pageMargin(verre.space);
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
      constraints: const BoxConstraints(
        maxWidth: VerreMetrics.heroContentMaxWidth,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (badge != null || eyebrow != null) ...[
            Wrap(
              spacing: VerreMetrics.heroEyebrowGap,
              runSpacing: verre.space.s1,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ?badge,
                if (eyebrow != null)
                  Text(
                    eyebrow.toUpperCase(),
                    style: verre.text.footnote.copyWith(
                      fontSize: VerreMetrics.heroEyebrowFontSize,
                      fontWeight: VerreMetrics.heroEyebrowWeight,
                      letterSpacing:
                          VerreMetrics.heroEyebrowFontSize *
                          VerreMetrics.heroEyebrowLetterSpacingEm,
                      color: secondary,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: VerreMetrics.heroContentGap),
          ],
          Semantics(
            header: true,
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: verre.text.display.copyWith(color: primary),
            ),
          ),
          if (description != null) ...[
            const SizedBox(height: VerreMetrics.heroContentGap),
            Text(
              description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: verre.text.body.copyWith(
                fontSize: VerreMetrics.heroDescFontSize,
                height: VerreMetrics.heroDescLineHeight,
                color: secondary,
              ),
            ),
          ],
          if (actions.isNotEmpty) ...[
            const SizedBox(
              height: VerreMetrics.heroContentGap + VerreMetrics.heroActionsTop,
            ),
            FocusTraversalGroup(
              child: Wrap(
                spacing: VerreMetrics.heroActionsGap,
                runSpacing: VerreMetrics.heroActionsGap,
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
        final logoStart =
            margin + VerreMetrics.heroContentMaxWidth + verre.space.s10;
        final showPlaceholder =
            !onMedia &&
            placeholder != null &&
            width - logoStart - margin >= VerreMetrics.heroLogoMinWidth;
        return ClipRect(
          child: Stack(
            children: [
              Positioned.fill(child: art ?? ColoredBox(color: colors.surface1)),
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
                height: VerreMetrics.heroFadeHeight,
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
                  bottom: VerreMetrics.heroContentBottom,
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
                    VerreMetrics.heroContentBottom,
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
