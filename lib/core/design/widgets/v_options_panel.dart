import 'package:material_ui/material_ui.dart';

import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'src/v_glass.dart';
import 'v_focusable.dart';
import 'v_icon.dart';

/// Panneau en verre du lecteur : un titre et des options exclusives (fiche
/// Panneau d'options). Pistes audio, sous-titres, plus tard qualité.
///
/// Posé sur l'image : texte `on-media`. Chaque option est un bouton radio
/// pour les lecteurs d'écran (`menuitemradio`) ; l'option choisie porte une
/// coche `accent`.
///
/// Sur TV (`.v-tv .v-panel`) : panneau et options agrandis, option
/// focalisée en blanc inversé.
///
/// [VOptionsPanel.menu] : même panneau en menu d'actions, hors du lecteur
/// (bouton « Plus » d'une source, US11) : texte aux couleurs du thème, sans
/// coche, [destructive] en `danger`.
class VOptionsPanel extends StatelessWidget {
  const VOptionsPanel({
    super.key,
    required this.title,
    required this.options,
    required this.selectedIndex,
    required this.onSelected,
    this.width = VerreMetrics.playerPanelWidth,
    this.emptyLabel,
  }) : menu = false,
       destructive = const {};

  const VOptionsPanel.menu({
    super.key,
    required this.title,
    required this.options,
    required this.onSelected,
    this.destructive = const {},
    this.width = VerreMetrics.playerPanelWidth,
  }) : selectedIndex = null,
       emptyLabel = null,
       menu = true;

  final String title;
  final List<String> options;

  /// Option choisie ; `null` : aucune.
  final int? selectedIndex;
  final ValueChanged<int> onSelected;

  /// Largeur du panneau ; `null` : celle du parent (feuille mobile).
  final double? width;

  /// Texte affiché quand [options] est vide.
  final String? emptyLabel;

  /// Menu d'actions plutôt que choix exclusif.
  final bool menu;

  /// Index des actions destructrices (menu), en `danger`.
  final Set<int> destructive;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final tv = FormFactor.of(context) == FormFactor.tv;
    final foreground = menu ? colors.textPrimary : colors.onMedia;
    final textStyle = verre.text.callout.copyWith(
      fontSize: tv
          ? VerreMetrics.optionFontSizeTv
          : VerreMetrics.optionFontSize,
      color: foreground,
    );
    final gap = tv ? VerreMetrics.panelGapTv : VerreMetrics.panelGap;

    final panel = VGlass(
      borderRadius: BorderRadius.circular(
        tv ? VerreMetrics.panelRadiusTv : verre.radius.xl,
      ),
      blur: verre.effects.blurBar,
      color: colors.glassStrong,
      child: Padding(
        padding: EdgeInsets.all(
          tv ? VerreMetrics.panelPaddingTv : VerreMetrics.panelPadding,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                title,
                style: verre.text.callout.copyWith(
                  fontSize: tv
                      ? VerreMetrics.panelTitleFontSizeTv
                      : VerreMetrics.panelTitleFontSize,
                  fontWeight: VerreMetrics.panelTitleWeight,
                  color: foreground,
                ),
              ),
            ),
            if (options.isEmpty && emptyLabel != null) ...[
              SizedBox(height: gap),
              Padding(
                padding: tv
                    ? VerreMetrics.optionPaddingTv
                    : VerreMetrics.optionPadding,
                child: Text(
                  emptyLabel!,
                  style: textStyle.copyWith(
                    color: colors.onMedia.withValues(
                      alpha: VerreMetrics.onMediaSecondaryOpacity,
                    ),
                  ),
                ),
              ),
            ],
            for (final (index, label) in options.indexed) ...[
              SizedBox(height: gap),
              _Option(
                label: label,
                selected: index == selectedIndex,
                style: destructive.contains(index)
                    ? textStyle.copyWith(color: colors.danger)
                    : textStyle,
                highlight: foreground,
                menu: menu,
                onPressed: () => onSelected(index),
              ),
            ],
          ],
        ),
      ),
    );

    return FocusTraversalGroup(
      child: width == null ? panel : SizedBox(width: width, child: panel),
    );
  }
}

/// Option du panneau (`.v-option`).
class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.selected,
    required this.style,
    required this.highlight,
    required this.menu,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final TextStyle style;

  /// Teinte du fond survolé ou choisi.
  final Color highlight;

  /// Action de menu : bouton simple pour les lecteurs d'écran.
  final bool menu;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final tv = FormFactor.of(context) == FormFactor.tv;
    final radius = BorderRadius.circular(
      tv ? VerreMetrics.optionRadiusTv : VerreMetrics.optionRadius,
    );
    return VFocusable(
      onPressed: onPressed,
      borderRadius: radius,
      // Posée dans un panneau : ne grandit pas (décision US01, comme les
      // segments), fond au survol et liseré `accent` au focus clavier.
      focusScale: 1,
      showShadow: false,
      selected: selected,
      builder: (context, state) {
        // Focus TV : blanc inversé (`.v-tv .v-option.is-focused`).
        final inverse = state.tv && state.highlighted;
        final opacity = selected
            ? VerreMetrics.optionSelectedOpacity
            : state.highlighted
            ? VerreMetrics.optionHoverOpacity
            : 0.0;
        return Semantics(
          inMutuallyExclusiveGroup: menu ? null : true,
          checked: menu ? null : selected,
          label: label,
          excludeSemantics: true,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: inverse
                  ? colors.inverseBg
                  : highlight.withValues(alpha: opacity),
              borderRadius: radius,
            ),
            position: DecorationPosition.background,
            child: Container(
              foregroundDecoration: BoxDecoration(
                borderRadius: radius,
                border: tv ? null : vInsetFocusBorder(verre, state),
              ),
              padding: tv
                  ? VerreMetrics.optionPaddingTv
                  : VerreMetrics.optionPadding,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: style.copyWith(
                        color: inverse ? colors.inverseText : null,
                        fontWeight: selected
                            ? VerreMetrics.optionSelectedWeight
                            : null,
                      ),
                    ),
                  ),
                  if (selected) ...[
                    const SizedBox(width: VerreMetrics.optionGap),
                    VIcon(VIcons.check, color: colors.accent),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
