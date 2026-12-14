import 'package:material_ui/material_ui.dart';

import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'v_focusable.dart';
import 'v_progress.dart';

/// Ligne de liste de l'écran Direct et de la recherche (fiche Ligne de
/// chaîne) : logo, nom, programme en cours, heure de fin, progression.
///
/// Pensée pour une liste de 10 000 chaînes (`ListView.builder`) : aucune
/// mesure coûteuse, hauteur stable.
///
/// Sur TV (`.v-tv .v-channel-row`) : sans filet, coins de 20 px, tailles
/// agrandies ; au focus, la ligne passe en blanc inversé, grandit de 1.04
/// et se soulève (`shadow-focus`).
class VChannelRow extends StatelessWidget {
  const VChannelRow({
    super.key,
    required this.name,
    required this.logo,
    this.onPressed,
    this.onDoublePressed,
    this.onSubmitted,
    this.number,
    this.subtitle,
    this.endTime,
    this.trailing,
    this.badge,
    this.highlight,
    this.progress,
    this.playing = false,
    this.card = false,
    this.showSeparator = true,
    this.semanticLabel,
    this.autofocus = false,
    this.focusNode,
  });

  final String name;

  /// En général un `VChannelLogo`.
  final Widget logo;

  /// `null` : ligne inerte.
  final VoidCallback? onPressed;

  /// Double-clic (PC : plein écran).
  final VoidCallback? onDoublePressed;

  /// Entrée, si elle agit autrement que le clic (PC : plein écran).
  final VoidCallback? onSubmitted;

  /// Numéro de chaîne (`__num`), facultatif.
  final int? number;

  /// Programme en cours (US04), ou autre information secondaire.
  final String? subtitle;

  /// Heure de fin du programme, à droite du nom.
  final String? endTime;

  /// Autre information à droite du nom, à la place de [endTime] : source
  /// de la chaîne dans la recherche (US16).
  final String? trailing;

  /// Badge à droite du nom, à la place de [endTime] et [trailing] : DIRECT
  /// d'un programme en cours dans la recherche (US04).
  final Widget? badge;

  /// Partie du nom trouvée par la recherche, en `accent` (`<mark>` des
  /// maquettes Recherche) ; ignorée si elle sort du nom.
  final TextRange? highlight;

  /// Avancement du programme en cours, de 0 à 1.
  final double? progress;

  /// Chaîne en lecture : nom en `accent` (`.is-playing`).
  final bool playing;

  /// Variante `--card` (liste du lecteur, TV) : fond au focus, sans
  /// séparateur.
  final bool card;

  /// Filet `separator` sous la ligne ; faux pour la dernière.
  final bool showSeparator;

  /// Libellé lu par les lecteurs d'écran ; [name] par défaut.
  final String? semanticLabel;

  /// Prend le focus à l'ouverture de l'écran (TV : liste du lecteur,
  /// chaînes d'une catégorie).
  final bool autofocus;

  /// Nœud de focus fourni par l'écran, pour donner le focus à la ligne.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final tv = FormFactor.of(context) == FormFactor.tv;
    final radius = tv
        ? BorderRadius.circular(VerreMetrics.channelRowRadiusTv)
        : card
        ? BorderRadius.circular(verre.radius.lg)
        : BorderRadius.zero;
    final gap = tv ? VerreMetrics.channelRowGapTv : VerreMetrics.channelRowGap;

    Widget content(VFocusState state) {
      // TV focalisée : blanc inversé, textes secondaires à 72 %.
      final inverse = tv && state.highlighted;
      final secondaryInverse = colors.inverseText.withValues(
        alpha: VerreMetrics.tvInverseSecondaryOpacity,
      );
      final primary = inverse
          ? colors.inverseText
          : playing
          ? colors.accent
          : colors.textPrimary;
      final tertiary = inverse ? secondaryInverse : colors.textTertiary;
      final secondary = inverse ? secondaryInverse : colors.textSecondary;
      final meta = tv
          ? verre.text.footnote.copyWith(
              fontSize: VerreMetrics.channelRowSecondaryFontSizeTv,
            )
          : verre.text.footnote;
      final program = tv
          ? meta.copyWith(
              fontSize: VerreMetrics.channelRowProgramFontSizeTv,
              height: VerreMetrics.channelRowProgramLineHeightTv,
            )
          : meta;
      Widget body(double trailingMaxWidth) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text.rich(
                  _nameSpan(colors.accent),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: verre.text.headline.copyWith(
                    fontSize: tv
                        ? VerreMetrics.channelRowNameFontSizeTv
                        : VerreMetrics.channelRowNameFontSize,
                    height: tv ? VerreMetrics.channelRowNameLineHeightTv : null,
                    fontWeight: VerreMetrics.channelRowNameWeight,
                    color: primary,
                  ),
                ),
              ),
              if (badge != null) ...[
                SizedBox(width: verre.space.s2),
                badge!,
              ] else if (endTime != null) ...[
                SizedBox(width: verre.space.s2),
                Text(
                  endTime!,
                  style: meta.tabular.copyWith(
                    fontWeight: VerreMetrics.channelRowMetaWeight,
                    color: tertiary,
                  ),
                ),
              ] else if (trailing != null) ...[
                SizedBox(width: verre.space.s2),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: trailingMaxWidth),
                  child: Text(
                    trailing!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: meta.copyWith(
                      fontWeight: VerreMetrics.channelRowMetaWeight,
                      color: tertiary,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: VerreMetrics.channelRowBodyGap),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: program.copyWith(color: secondary),
            ),
          ],
          if (progress != null) ...[
            const SizedBox(height: VerreMetrics.channelRowBodyGap),
            if (inverse)
              _InverseProgress(value: progress!)
            else
              VProgress(value: progress!),
          ],
        ],
      );

      return DecoratedBox(
        decoration: BoxDecoration(
          color: inverse
              ? colors.inverseBg
              : card && state.highlighted
              ? colors.surface1
              : null,
          borderRadius: radius,
          border: !tv && !card && showSeparator
              ? Border(
                  bottom: BorderSide(
                    color: colors.separator,
                    width: VerreMetrics.separatorWidth,
                  ),
                )
              : null,
        ),
        child: Padding(
          padding: tv
              ? VerreMetrics.channelRowPaddingTv
              : card
              ? VerreMetrics.channelRowCardPadding
              : const EdgeInsets.symmetric(
                  vertical: VerreMetrics.channelRowPaddingY,
                ),
          child: Row(
            children: [
              if (number != null) ...[
                SizedBox(
                  width: tv
                      ? VerreMetrics.channelRowNumberWidthTv
                      : VerreMetrics.channelRowNumberWidth,
                  child: Text(
                    '$number',
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    style: meta.tabular.copyWith(
                      fontWeight: VerreMetrics.channelRowNumberWeight,
                      color: tertiary,
                    ),
                  ),
                ),
                SizedBox(width: gap),
              ],
              logo,
              SizedBox(width: gap),
              Expanded(
                child: trailing == null || endTime != null || badge != null
                    ? body(double.infinity)
                    : LayoutBuilder(
                        builder: (context, constraints) => body(
                          constraints.maxWidth *
                              VerreMetrics.channelRowTrailingMaxFraction,
                        ),
                      ),
              ),
            ],
          ),
        ),
      );
    }

    return VFocusable(
      onPressed: onPressed,
      onDoublePressed: onDoublePressed,
      onSubmitted: onSubmitted,
      borderRadius: radius,
      // Une ligne pleine largeur ne grandit pas : seul le fond change
      // (`.v-channel-row--card.is-focused`). Sur TV, elle grandit de 1.04.
      focusScale: tv ? VerreMetrics.channelRowFocusScaleTv : 1,
      showShadow: card || tv,
      semanticLabel: semanticLabel ?? name,
      autofocus: autofocus,
      focusNode: focusNode,
      builder: (context, state) => content(state),
    );
  }

  /// Nom, avec la partie [highlight] en [accent].
  TextSpan _nameSpan(Color accent) {
    final range = highlight;
    if (range == null ||
        !range.isValid ||
        range.isCollapsed ||
        range.end > name.length) {
      return TextSpan(text: name);
    }
    return TextSpan(
      children: [
        TextSpan(text: range.textBefore(name)),
        TextSpan(
          text: range.textInside(name),
          style: TextStyle(color: accent),
        ),
        TextSpan(text: range.textAfter(name)),
      ],
    );
  }
}

/// Progression d'une ligne TV en blanc inversé : piste noire à 15 %,
/// remplissage `inverse-text` (`.v-tv .v-channel-row.is-focused
/// .v-progress`).
class _InverseProgress extends StatelessWidget {
  const _InverseProgress({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final radius = BorderRadius.circular(verre.radius.full);
    return ClipRRect(
      borderRadius: radius,
      child: SizedBox(
        height: VerreMetrics.progressHeightTv,
        child: ColoredBox(
          color: VerreMetrics.channelRowInverseTrackTv,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              widthFactor: value.clamp(0.0, 1.0),
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: verre.colors.inverseText,
                  borderRadius: radius,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
