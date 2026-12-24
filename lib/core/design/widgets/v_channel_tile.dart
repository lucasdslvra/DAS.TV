import 'package:material_ui/material_ui.dart';

import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'v_channel_logo.dart';
import 'v_focusable.dart';
import 'v_progress.dart';

/// Tuile de chaîne favorite (fiche Tuile de chaîne) : logo dans une surface
/// 16:9, puis une ligne de titre.
///
/// Avec le guide (US04) : titre du programme en cours, puis sa progression
/// et son heure de fin. Sans guide, seule la ligne du nom reste : ni barre
/// ni heure de fin, sans erreur.
///
/// Largeur 210 px sur PC, 150 px sur mobile (MO-04), 300 px sur TV avec des
/// textes lisibles à 3 m. Au focus, la
/// tuile grandit (`focus-scale`) et la surface se soulève (`shadow-focus`).
class VChannelTile extends StatelessWidget {
  const VChannelTile({
    super.key,
    required this.name,
    required this.onPressed,
    this.title,
    this.progress,
    this.endTime,
    this.logo,
  });

  /// Nom de la chaîne : écrit dans la surface à défaut de logo, et annoncé
  /// aux lecteurs d'écran.
  final String name;

  /// Ligne sous la surface ; le nom de la chaîne par défaut.
  final String? title;

  /// Avancement du programme en cours, de 0 à 1 ; `null` sans guide.
  final double? progress;

  /// Heure de fin du programme en cours, à droite de la barre.
  final String? endTime;

  /// Logo (`tvg-logo`), chargé à l'affichage.
  final ImageProvider? logo;
  final VoidCallback? onPressed;

  /// Largeur de la tuile selon le format.
  static double widthOf(BuildContext context) =>
      switch (FormFactor.of(context)) {
        FormFactor.mobile => VerreMetrics.channelTileWidthMobile,
        FormFactor.desktop => VerreMetrics.channelTileWidth,
        FormFactor.tv => VerreMetrics.channelTileWidthTv,
      };

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final formFactor = FormFactor.of(context);
    final tv = formFactor == FormFactor.tv;
    final radius = BorderRadius.circular(verre.radius.lg);
    final title = this.title ?? name;
    return SizedBox(
      width: widthOf(context),
      child: VFocusable(
        onPressed: onPressed,
        borderRadius: radius,
        semanticLabel: title == name ? name : '$name, $title',
        // L'ombre ne soulève que la surface, pas la ligne de titre.
        showShadow: false,
        builder: (context, state) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: verre.effects.durationFocus,
              decoration: BoxDecoration(
                color: colors.surface1,
                borderRadius: radius,
                border: Border.all(
                  color: colors.separator,
                  width: VerreMetrics.separatorWidth,
                ),
                boxShadow: state.highlighted ? verre.shadows.focus : null,
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: VChannelLogoArt(
                    name: name,
                    image: logo,
                    fontSize: switch (formFactor) {
                      FormFactor.mobile =>
                        VerreMetrics.channelTileArtFontSizeMobile,
                      FormFactor.desktop => VerreMetrics.channelTileArtFontSize,
                      FormFactor.tv => VerreMetrics.channelTileArtFontSizeTv,
                    },
                  ),
                ),
              ),
            ),
            SizedBox(
              height: tv
                  ? VerreMetrics.channelTileGapTv
                  : VerreMetrics.channelTileGap,
            ),
            ExcludeSemantics(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: verre.text.callout.copyWith(
                  fontSize: tv
                      ? VerreMetrics.channelTileTitleFontSizeTv
                      : VerreMetrics.channelTileTitleFontSize,
                  height: tv
                      ? VerreMetrics.channelTileTitleLineHeightTv
                      : VerreMetrics.channelTileTitleLineHeight,
                  fontWeight: VerreMetrics.channelTileTitleWeight,
                  color: colors.textPrimary,
                ),
              ),
            ),
            if (progress != null) ...[
              const SizedBox(height: VerreMetrics.channelTileRowTop),
              ExcludeSemantics(
                child: Row(
                  children: [
                    Expanded(child: VProgress(value: progress!)),
                    if (endTime != null) ...[
                      const SizedBox(width: VerreMetrics.channelTileRowGap),
                      Text(
                        endTime!,
                        style: verre.text.caption.tabular.copyWith(
                          fontSize: tv
                              ? VerreMetrics.channelTileRowFontSizeTv
                              : VerreMetrics.channelTileRowFontSize,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
