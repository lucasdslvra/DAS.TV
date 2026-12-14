import 'package:material_ui/material_ui.dart';

import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';

/// En-tête des écrans mobiles (fiche En-tête mobile).
///
/// - [VMobileHeader.new] : grand titre (`title-1`) avec des boutons icône à
///   droite, suivi éventuellement de la recherche et des filtres
///   ([bottom]).
/// - [VMobileHeader.navbar] : écran de second niveau, avec une action à
///   gauche (Annuler, retour), un titre compact centré et une action à
///   droite (Ajouter).
///
/// Tient compte de la zone système (barre d'état, encoche).
class VMobileHeader extends StatelessWidget {
  const VMobileHeader({
    super.key,
    required String this.title,
    this.actions = const [],
    this.bottom = const [],
  }) : leading = null,
       trailing = null,
       _navbar = false;

  const VMobileHeader.navbar({
    super.key,
    this.title,
    this.leading,
    this.trailing,
  }) : actions = const [],
       bottom = const [],
       _navbar = true;

  final String? title;

  /// Boutons icône à droite du grand titre (`--solid --sm`).
  final List<Widget> actions;

  /// Sous le titre : recherche, chips.
  final List<Widget> bottom;

  /// Barre de second niveau : action de gauche.
  final Widget? leading;

  /// Barre de second niveau : action de droite.
  final Widget? trailing;

  final bool _navbar;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final top = MediaQuery.paddingOf(context).top;
    if (_navbar) return _buildNavbar(context, top);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        verre.space.s5,
        top + VerreMetrics.mobileHeaderPaddingTop,
        verre.space.s5,
        VerreMetrics.mobileHeaderPaddingBottom,
      ),
      child: FocusTraversalGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(title!, style: verre.text.title1),
                  ),
                ),
                for (final action in actions) ...[
                  const SizedBox(width: VerreMetrics.mobileHeaderActionsGap),
                  action,
                ],
              ],
            ),
            for (final child in bottom) ...[
              const SizedBox(height: VerreMetrics.mobileHeaderGap),
              child,
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNavbar(BuildContext context, double top) {
    final verre = context.verre;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        verre.space.s4,
        top + VerreMetrics.navBarPaddingTop,
        verre.space.s4,
        VerreMetrics.mobileHeaderPaddingBottom,
      ),
      child: FocusTraversalGroup(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: VerreMetrics.navBarMinHeight,
          ),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: leading,
                ),
              ),
              if (title != null)
                Flexible(
                  flex: 2,
                  child: Semantics(
                    header: true,
                    child: Text(
                      title!,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: verre.text.headline.copyWith(
                        color: verre.colors.textPrimary,
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: trailing,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
