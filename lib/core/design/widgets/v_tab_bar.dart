import 'package:material_ui/material_ui.dart';

import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'src/v_glass.dart';
import 'v_focusable.dart';
import 'v_icon.dart';

/// Entrée de la barre d'onglets.
@immutable
class VTabItem {
  const VTabItem({required this.icon, required this.label});

  final VIcons icon;
  final String label;
}

/// Barre d'onglets flottante en verre, en bas des écrans mobiles (fiche
/// Barre d'onglets).
///
/// Le placement est à la charge de l'écran : [VTabBar.sideInset] des bords
/// et [VTabBar.bottomInset] du bas, le contenu défilant dessous.
class VTabBar extends StatelessWidget {
  const VTabBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.semanticLabel,
  });

  /// Distance du bas de l'écran.
  static const double bottomInset = VerreMetrics.tabBarBottom;

  /// Distance des bords latéraux (`space-5`).
  static double sideInset(BuildContext context) => context.verre.space.s5;

  /// Accueil, Direct, Guide, Vidéothèque.
  final List<VTabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Nom de la zone de navigation pour les lecteurs d'écran.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: FocusTraversalGroup(
        child: VGlass(
          borderRadius: BorderRadius.circular(verre.radius.full),
          blur: verre.effects.blurBar,
          saturation: VerreMetrics.barSaturation,
          shadows: verre.shadows.float,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: VerreMetrics.tabBarHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: VerreMetrics.tabBarPaddingX,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (var i = 0; i < items.length; i++)
                    Flexible(
                      child: _TabItem(
                        item: items[i],
                        selected: i == selectedIndex,
                        onPressed: () => onSelected(i),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.item,
    required this.selected,
    required this.onPressed,
  });

  final VTabItem item;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final radius = BorderRadius.circular(verre.radius.full);
    final foreground = selected ? colors.inverseText : colors.textTertiary;
    return VFocusable(
      onPressed: onPressed,
      borderRadius: radius,
      selected: selected,
      builder: (context, state) => DecoratedBox(
        decoration: BoxDecoration(
          color: selected ? colors.inverseBg : null,
          borderRadius: radius,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: selected
                ? VerreMetrics.tabItemPaddingXSelected
                : VerreMetrics.tabItemPaddingX,
            vertical: VerreMetrics.tabItemPaddingY,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              VIcon(
                item.icon,
                size: VerreMetrics.tabIconSize,
                color: foreground,
              ),
              const SizedBox(height: VerreMetrics.tabItemGap),
              // Texte agrandi : le libellé est réduit plutôt que de déborder
              // (décision T02).
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.label,
                  maxLines: 1,
                  style: verre.text.tab.copyWith(
                    color: foreground,
                    fontWeight: selected
                        ? VerreMetrics.tabSelectedWeight
                        : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
