import 'package:material_ui/material_ui.dart';

import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'v_focusable.dart';
import 'v_progress.dart';

/// Ligne de liste de l'écran Direct et de la recherche (fiche Ligne de
/// chaîne) : logo, nom, programme en cours, heure de fin, progression.
///
/// Pensée pour une liste de 10 000 chaînes (`ListView.builder`) : aucune
/// mesure coûteuse, hauteur stable.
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
    this.progress,
    this.playing = false,
    this.card = false,
    this.showSeparator = true,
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

  /// Avancement du programme en cours, de 0 à 1.
  final double? progress;

  /// Chaîne en lecture : nom en `accent` (`.is-playing`).
  final bool playing;

  /// Variante `--card` (liste du lecteur, TV) : fond au focus, sans
  /// séparateur.
  final bool card;

  /// Filet `separator` sous la ligne ; faux pour la dernière.
  final bool showSeparator;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final meta = verre.text.footnote;
    final radius = card
        ? BorderRadius.circular(verre.radius.lg)
        : BorderRadius.zero;

    Widget content(VFocusState state) {
      final body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: verre.text.headline.copyWith(
                    fontSize: VerreMetrics.channelRowNameFontSize,
                    fontWeight: VerreMetrics.channelRowNameWeight,
                    color: playing ? colors.accent : colors.textPrimary,
                  ),
                ),
              ),
              if (endTime != null) ...[
                SizedBox(width: verre.space.s2),
                Text(
                  endTime!,
                  style: meta.tabular.copyWith(
                    fontWeight: VerreMetrics.channelRowMetaWeight,
                    color: colors.textTertiary,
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
              style: meta.copyWith(color: colors.textSecondary),
            ),
          ],
          if (progress != null) ...[
            const SizedBox(height: VerreMetrics.channelRowBodyGap),
            VProgress(value: progress!),
          ],
        ],
      );

      return DecoratedBox(
        decoration: BoxDecoration(
          color: card && state.highlighted ? colors.surface1 : null,
          borderRadius: radius,
          border: !card && showSeparator
              ? Border(
                  bottom: BorderSide(
                    color: colors.separator,
                    width: VerreMetrics.separatorWidth,
                  ),
                )
              : null,
        ),
        child: Padding(
          padding: card
              ? VerreMetrics.channelRowCardPadding
              : const EdgeInsets.symmetric(
                  vertical: VerreMetrics.channelRowPaddingY,
                ),
          child: Row(
            children: [
              if (number != null) ...[
                SizedBox(
                  width: VerreMetrics.channelRowNumberWidth,
                  child: Text(
                    '$number',
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    style: meta.tabular.copyWith(
                      fontWeight: VerreMetrics.channelRowNumberWeight,
                      color: colors.textTertiary,
                    ),
                  ),
                ),
                const SizedBox(width: VerreMetrics.channelRowGap),
              ],
              logo,
              const SizedBox(width: VerreMetrics.channelRowGap),
              Expanded(child: body),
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
      // (`.v-channel-row--card.is-focused`).
      focusScale: 1,
      showShadow: card,
      semanticLabel: name,
      builder: (context, state) => content(state),
    );
  }
}
