import 'package:material_ui/material_ui.dart';

import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'v_focusable.dart';
import 'v_icon.dart';
import 'v_icon_button.dart';
import 'v_progress.dart';
import 'v_toggle.dart';

/// Carte source (fiche Carte source), en deux variantes.
///
/// - [VSourceCard.choice] : écran Bienvenue PC (PC-01), un type de source à
///   ajouter. Carte `surface-1` arrondie, icône dans une tuile `surface-2`
///   (`.v-source__icon`), titre et description. Toute la carte est
///   cliquable, avec le focus Verre (agrandissement et ombre) ; elle
///   s'allonge si le texte agrandi l'exige.
/// - [VSourceCard.row] : ligne de l'écran Sources (PC-03, MO-03) : icône,
///   nom, méta (type, chaînes, mise à jour), état, action ([trailing] :
///   Rafraîchir ou Réessayer), interrupteur d'activation, bouton « Plus »,
///   et la progression d'une mise à jour en cours sous la ligne. Désactivée
///   ([active] faux) : toute la ligne passe à 55 % (`.v-source--off`).
///   Plus compacte sur mobile.
class VSourceCard extends StatelessWidget {
  const VSourceCard.choice({
    super.key,
    required this.icon,
    required this.title,
    required String this.description,
    required this.onPressed,
  }) : meta = const [],
       status = null,
       trailing = null,
       active = true,
       onActiveChanged = null,
       activeLabel = null,
       onMore = null,
       moreLabel = null,
       progress = null,
       progressLabel = null,
       progressValueLabel = null,
       _row = false;

  const VSourceCard.row({
    super.key,
    required this.icon,
    required this.title,
    this.meta = const [],
    this.status,
    this.trailing,
    required this.active,
    this.onActiveChanged,
    this.activeLabel,
    this.onMore,
    this.moreLabel,
    this.progress,
    this.progressLabel,
    this.progressValueLabel,
  }) : description = null,
       onPressed = null,
       _row = true;

  final VIcons icon;

  /// Titre de la carte de choix, nom de la source dans une ligne.
  final String title;
  final String? description;
  final VoidCallback? onPressed;

  /// Méta de la ligne, séparées par l'espacement de la fiche.
  final List<String> meta;

  /// État, après les méta : un `VBadge` (« À jour », erreur).
  final Widget? status;

  /// Action avant l'interrupteur : bouton Rafraîchir ou « Réessayer ».
  final Widget? trailing;

  /// Source active : interrupteur coché, ligne pleinement opaque.
  final bool active;

  /// Bascule l'activation ; `null` : pas d'interrupteur.
  final ValueChanged<bool>? onActiveChanged;

  /// Libellé de l'interrupteur (« Source Maison active »).
  final String? activeLabel;

  /// Bouton « Plus » (options) ; `null` : pas de bouton.
  final VoidCallback? onMore;
  final String? moreLabel;

  /// Mise à jour en cours, de 0 à 1 ; `null` : aucune.
  final double? progress;

  /// Texte au-dessus de la barre (« Mise à jour… ») et pourcentage.
  final String? progressLabel;
  final String? progressValueLabel;

  final bool _row;

  @override
  Widget build(BuildContext context) =>
      _row ? _buildRow(context) : _buildChoice(context);

  Widget _buildChoice(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final radius = BorderRadius.circular(verre.radius.lg);
    const gap = SizedBox(height: VerreMetrics.sourceChoiceGap);

    return VFocusable(
      onPressed: onPressed,
      borderRadius: radius,
      semanticLabel: '$title. ${description ?? ''}',
      builder: (context, state) => DecoratedBox(
        decoration: BoxDecoration(color: colors.surface1, borderRadius: radius),
        child: Padding(
          padding: EdgeInsets.all(verre.space.s6),
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: VerreMetrics.sourceIconSize,
                  height: VerreMetrics.sourceIconSize,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.surface2,
                    borderRadius: BorderRadius.circular(verre.radius.md),
                  ),
                  child: VIcon(icon, color: colors.textPrimary),
                ),
                gap,
                Text(
                  title,
                  style: verre.text.headline.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                gap,
                Text(
                  description ?? '',
                  style: verre.text.footnote.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRow(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final mobile = FormFactor.of(context) == FormFactor.mobile;
    final padding = mobile
        ? VerreMetrics.sourceRowPaddingMobile
        : VerreMetrics.sourceRowPadding;
    final gap = mobile
        ? VerreMetrics.sourceRowGapMobile
        : VerreMetrics.sourceRowGap;
    final iconSize = mobile
        ? VerreMetrics.sourceIconSizeMobile
        : VerreMetrics.sourceIconSize;
    final metaStyle = verre.text.footnote.copyWith(
      fontSize: mobile ? VerreMetrics.sourceMetaFontSizeMobile : null,
      color: colors.textSecondary,
    );
    final progress = this.progress;
    final onActiveChanged = this.onActiveChanged;
    final onMore = this.onMore;

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: verre.text.headline.copyWith(
            fontSize: mobile
                ? VerreMetrics.sourceNameFontSizeMobile
                : VerreMetrics.sourceNameFontSize,
            fontWeight: VerreMetrics.sourceNameWeight,
            color: colors.textPrimary,
          ),
        ),
        if (meta.isNotEmpty || status != null) ...[
          const SizedBox(height: VerreMetrics.sourceBodyGap),
          Wrap(
            spacing: VerreMetrics.sourceMetaGapX,
            runSpacing: VerreMetrics.sourceMetaGapY,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final item in meta) Text(item, style: metaStyle),
              // Badge réduit s'il dépasse la place (texte agrandi à 200 %).
              if (status != null)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: status,
                ),
            ],
          ),
        ],
      ],
    );

    final controls = <Widget>[
      ?trailing,
      if (onActiveChanged != null)
        VToggle(
          value: active,
          onChanged: onActiveChanged,
          semanticLabel: activeLabel ?? title,
        ),
      if (onMore != null)
        VIconButton(
          icon: VIcons.more,
          semanticLabel: moreLabel ?? title,
          variant: VIconButtonVariant.solid,
          size: VIconButtonSize.small,
          onPressed: onMore,
        ),
    ];

    // Texte très agrandi : les commandes passent sous le nom, pour laisser
    // au texte toute la largeur.
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) >=
        VerreMetrics.sourceRowStackedTextScale;

    final row = Row(
      children: [
        Container(
          width: iconSize,
          height: iconSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.surface2,
            borderRadius: BorderRadius.circular(verre.radius.md),
          ),
          child: ExcludeSemantics(
            child: VIcon(icon, color: colors.textPrimary),
          ),
        ),
        SizedBox(width: gap),
        Expanded(child: body),
        if (!stacked)
          for (final control in controls) ...[SizedBox(width: gap), control],
      ],
    );

    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface1,
        borderRadius: BorderRadius.circular(verre.radius.lg),
      ),
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            row,
            if (stacked && controls.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: gap),
                child: Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: gap,
                  runSpacing: gap,
                  children: controls,
                ),
              ),
            if (progress != null)
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: iconSize + gap,
                  top: mobile
                      ? VerreMetrics.sourceProgressGapMobile
                      : VerreMetrics.sourceProgressGap,
                ),
                child: Semantics(
                  liveRegion: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              progressLabel ?? '',
                              style:
                                  (mobile
                                          ? verre.text.caption
                                          : verre.text.footnote)
                                      .copyWith(
                                        color: mobile
                                            ? colors.textSecondary
                                            : colors.textPrimary,
                                      ),
                            ),
                          ),
                          if (progressValueLabel != null)
                            ExcludeSemantics(
                              child: Text(
                                progressValueLabel!,
                                style: verre.text.footnote.tabular.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                            ),
                        ],
                      ),
                      SizedBox(
                        height: mobile
                            ? VerreMetrics.sourceProgressGapMobile
                            : VerreMetrics.sourceProgressGap,
                      ),
                      VProgress(
                        value: progress,
                        size: mobile
                            ? VProgressSize.medium
                            : VProgressSize.large,
                        tone: VProgressTone.accent,
                        semanticLabel: progressLabel,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    return Semantics(
      container: true,
      child: active
          ? card
          : Opacity(opacity: VerreMetrics.sourceOffOpacity, child: card),
    );
  }
}
