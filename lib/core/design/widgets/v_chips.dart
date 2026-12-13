import 'package:material_ui/material_ui.dart';

import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'v_focusable.dart';

/// Rangée défilante de chips de filtre (fiche Chips) : un chip par groupe
/// de la playlist, précédés de « Toutes » (et de « Favoris » avec US03).
/// Le chip choisi passe en blanc inversé.
class VChips extends StatelessWidget {
  const VChips({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
    this.semanticLabel,
    this.padding = EdgeInsets.zero,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Nom du groupe de filtres pour les lecteurs d'écran.
  final String? semanticLabel;

  /// Marges intérieures de la zone défilante (marge de page).
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final space = context.verre.space;
    final tv = FormFactor.of(context) == FormFactor.tv;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: FocusTraversalGroup(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: padding,
          // TV : le chip focalisé grandit sans être rogné.
          clipBehavior: tv ? Clip.none : Clip.hardEdge,
          child: Row(
            children: [
              for (var i = 0; i < labels.length; i++) ...[
                if (i > 0) SizedBox(width: space.s2),
                VChip(
                  label: labels[i],
                  selected: i == selectedIndex,
                  onPressed: () => onSelected(i),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Un chip de filtre (`.v-chip`).
///
/// Sur TV (`.v-tv .v-chip`) : 54 px, texte de 22 px ; au focus, blanc
/// inversé, agrandi à 1.08 avec l'ombre de focus ; le chip actif non
/// focalisé prend un voile blanc à 20 %.
class VChip extends StatelessWidget {
  const VChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final radius = BorderRadius.circular(verre.radius.full);
    final tv = FormFactor.of(context) == FormFactor.tv;
    // Dans une rangée défilante qui rogne : pas d'agrandissement hors TV
    // (décision US01 ; la fiche n'en prévoit qu'en TV,
    // `.v-tv .v-chip.is-focused`).
    return VFocusable(
      onPressed: onPressed,
      borderRadius: radius,
      selected: selected,
      focusScale: tv ? null : 1,
      showShadow: tv,
      builder: (context, state) {
        final inverse = state.tv ? state.highlighted : selected;
        final veil = state.tv && selected && !state.highlighted;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: inverse
                ? colors.inverseBg
                : veil
                ? colors.onMedia.withValues(
                    alpha: VerreMetrics.tvSelectedVeilOpacity,
                  )
                : state.highlighted
                ? colors.surface2
                : colors.surface1,
            borderRadius: radius,
            border: state.tv ? null : vInsetFocusBorder(verre, state),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: tv
                  ? VerreMetrics.chipHeightTv
                  : VerreMetrics.chipHeight,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: tv
                    ? VerreMetrics.chipPaddingXTv
                    : VerreMetrics.chipPaddingX,
              ),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  maxLines: 1,
                  style: verre.text.callout.copyWith(
                    fontSize: tv
                        ? VerreMetrics.chipFontSizeTv
                        : VerreMetrics.chipFontSize,
                    fontWeight: selected
                        ? VerreMetrics.chipSelectedWeight
                        : VerreMetrics.chipWeight,
                    color: inverse ? colors.inverseText : colors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Contrôle segmenté (fiche Chips) : 2 à 4 vues exclusives, comme
/// « Playlist M3U / Fichier local ».
///
/// [inGroup] : posé dans une ligne de réglages `surface-1` (thème, PC-14) :
/// piste `surface-2`, segment choisi en blanc inversé.
class VSegmented extends StatelessWidget {
  const VSegmented({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
    this.semanticLabel,
    this.expand = true,
    this.inGroup = false,
  }) : assert(labels.length >= 2 && labels.length <= maxSegments);

  /// Au-delà, des [VChips] prennent le relais (saisons d'une série).
  static const int maxSegments = 4;

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int>? onSelected;

  /// Nom du contrôle pour les lecteurs d'écran (« Type de source »).
  final String? semanticLabel;

  /// Pleine largeur, segments égaux (formulaires).
  final bool expand;

  /// Dans une ligne de réglages (`VSettingsRow`).
  final bool inGroup;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final items = [
      for (var i = 0; i < labels.length; i++)
        _Segment(
          label: labels[i],
          selected: i == selectedIndex,
          inverse: inGroup,
          onPressed: onSelected == null ? null : () => onSelected!(i),
        ),
    ];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: FocusTraversalGroup(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: inGroup ? colors.surface2 : colors.surface1,
            borderRadius: BorderRadius.circular(VerreMetrics.segmentedRadius),
          ),
          child: Padding(
            padding: const EdgeInsets.all(VerreMetrics.segmentedPadding),
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) const SizedBox(width: VerreMetrics.segmentedGap),
                  if (expand) Expanded(child: items[i]) else items[i],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.inverse,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final bool inverse;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final radius = BorderRadius.circular(VerreMetrics.segmentedItemRadius);
    // Dans la piste : pas d'agrandissement, qui déborderait (décision US01).
    return VFocusable(
      onPressed: onPressed,
      borderRadius: radius,
      selected: selected,
      focusScale: 1,
      showShadow: false,
      builder: (context, state) => DecoratedBox(
        decoration: BoxDecoration(
          color: selected
              ? (inverse ? colors.inverseBg : colors.surface2)
              : state.highlighted
              ? colors.surface2.withValues(
                  alpha: VerreMetrics.segmentedHoverOpacity,
                )
              : null,
          borderRadius: radius,
          border: vInsetFocusBorder(verre, state),
          boxShadow: selected ? VerreMetrics.segmentedSelectedShadow : null,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: VerreMetrics.segmentedItemHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: VerreMetrics.segmentedItemPaddingX,
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: verre.text.callout.copyWith(
                    fontSize: VerreMetrics.segmentedFontSize,
                    fontWeight: VerreMetrics.segmentedWeight,
                    color: selected
                        ? (inverse ? colors.inverseText : colors.textPrimary)
                        : colors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
