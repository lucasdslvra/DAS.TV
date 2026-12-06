import 'package:material_ui/material_ui.dart';

import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'v_channel_logo.dart';
import 'v_focusable.dart';

/// Tuile de chaîne favorite (fiche Tuile de chaîne) : logo dans une surface
/// 16:9, puis une ligne de titre.
///
/// Sans EPG (avant US04), seule la ligne du nom reste : ni programme, ni
/// barre de progression, ni heure de fin.
///
/// Largeur 210 px sur PC et TV, 150 px sur mobile (MO-04). Au focus, la
/// tuile grandit (`focus-scale`) et la surface se soulève (`shadow-focus`).
class VChannelTile extends StatelessWidget {
  const VChannelTile({
    super.key,
    required this.name,
    required this.onPressed,
    this.title,
    this.logo,
  });

  /// Nom de la chaîne : écrit dans la surface à défaut de logo, et annoncé
  /// aux lecteurs d'écran.
  final String name;

  /// Ligne sous la surface ; le nom de la chaîne par défaut.
  final String? title;

  /// Logo (`tvg-logo`), chargé à l'affichage.
  final ImageProvider? logo;
  final VoidCallback? onPressed;

  /// Largeur de la tuile selon le format.
  static double widthOf(BuildContext context) =>
      FormFactor.of(context) == FormFactor.mobile
      ? VerreMetrics.channelTileWidthMobile
      : VerreMetrics.channelTileWidth;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final mobile = FormFactor.of(context) == FormFactor.mobile;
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
                    fontSize: mobile
                        ? VerreMetrics.channelTileArtFontSizeMobile
                        : VerreMetrics.channelTileArtFontSize,
                  ),
                ),
              ),
            ),
            const SizedBox(height: VerreMetrics.channelTileGap),
            ExcludeSemantics(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: verre.text.callout.copyWith(
                  fontSize: VerreMetrics.channelTileTitleFontSize,
                  height: VerreMetrics.channelTileTitleLineHeight,
                  fontWeight: VerreMetrics.channelTileTitleWeight,
                  color: colors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
