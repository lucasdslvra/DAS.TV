import 'package:material_ui/material_ui.dart';

import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'src/v_glass.dart';
import 'v_focusable.dart';
import 'v_icon.dart';

/// Pilule de navigation en verre, PC et TV (fiche Navigation PC).
///
/// L'entrée courante passe en blanc inversé.
class VNavPill extends StatelessWidget {
  const VNavPill({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.semanticLabel,
  });

  /// Libellés, dans l'ordre : Accueil, Direct, Guide, Films, Séries.
  final List<String> items;

  /// Entrée courante ; `null` hors des sections (écran Recherche).
  final int? selectedIndex;
  final ValueChanged<int> onSelected;

  /// Nom de la zone de navigation pour les lecteurs d'écran.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final radius = BorderRadius.circular(verre.radius.full);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: FocusTraversalGroup(
        child: VGlass(
          borderRadius: radius,
          // Défile horizontalement si la fenêtre est trop étroite (texte
          // agrandi, petite fenêtre PC).
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(VerreMetrics.navPadding),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) const SizedBox(width: VerreMetrics.navGap),
                  _NavItem(
                    label: items[i],
                    selected: i == selectedIndex,
                    onPressed: () => onSelected(i),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final radius = BorderRadius.circular(verre.radius.full);
    return VFocusable(
      onPressed: onPressed,
      borderRadius: radius,
      selected: selected,
      builder: (context, state) {
        return DecoratedBox(
          decoration: BoxDecoration(
            color: selected ? colors.inverseBg : null,
            borderRadius: radius,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: VerreMetrics.navItemPaddingX,
              vertical: VerreMetrics.navItemPaddingY,
            ),
            child: Text(
              label,
              maxLines: 1,
              style: verre.text.callout.copyWith(
                color: selected ? colors.inverseText : colors.textPrimary,
                fontWeight: selected ? VerreMetrics.navSelectedWeight : null,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Barre du haut PC et TV : logo, pilule de navigation, actions (fiche
/// Navigation PC). Passe à la ligne si la fenêtre est étroite.
///
/// Sans [navigation] : barre réduite au logo et aux actions (écran
/// Bienvenue, PC-01).
class VTopBar extends StatelessWidget {
  const VTopBar({
    super.key,
    required this.brand,
    this.navigation,
    this.actions = const [],
  });

  final Widget brand;
  final Widget? navigation;

  /// Boutons icône Recherche et Réglages.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final margin = FormFactor.of(context).pageMargin(verre.space);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        margin,
        VerreMetrics.topBarPaddingTop,
        margin,
        0,
      ),
      child: FocusTraversalGroup(
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: VerreMetrics.topBarGap,
          runSpacing: VerreMetrics.topBarGap,
          children: [
            brand,
            ?navigation,
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0)
                    const SizedBox(width: VerreMetrics.topBarActionsGap),
                  actions[i],
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Logo de l'application : pastille inversée avec l'icône lecture, et nom.
class VBrand extends StatelessWidget {
  const VBrand({super.key, required this.name, this.color});

  final String name;

  /// `on-media` quand la barre est posée sur le hero.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.inverseBg,
            borderRadius: BorderRadius.circular(VerreMetrics.brandMarkRadius),
          ),
          child: SizedBox.square(
            dimension: VerreMetrics.brandMarkSize,
            child: Center(
              child: VIcon(
                VIcons.play,
                size: VIcon.sm,
                color: colors.inverseText,
              ),
            ),
          ),
        ),
        const SizedBox(width: VerreMetrics.brandGap),
        Flexible(
          child: Text(
            name,
            style: verre.text.title3.copyWith(
              fontSize: VerreMetrics.brandFontSize,
              fontWeight: VerreMetrics.brandWeight,
              letterSpacing: VerreMetrics.brandLetterSpacing,
              color: color ?? colors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
