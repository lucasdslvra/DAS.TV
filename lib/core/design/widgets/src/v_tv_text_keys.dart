import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../layout/form_factor.dart';

/// Sur TV, laisse la croix sortir d'un champ texte d'une ligne (T09).
///
/// Un champ focalisé garde sinon les flèches pour son curseur, et la
/// télécommande ne peut plus en sortir. ↑ et ↓ passent toujours à
/// l'élément voisin ; ← et → aussi, quand le curseur est au début ou à la
/// fin du texte (sans [controller], ↑ et ↓ seulement). Hors TV, le champ
/// garde toutes ses touches.
class VTvTextKeys extends StatelessWidget {
  const VTvTextKeys({super.key, required this.controller, required this.child});

  final TextEditingController? controller;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (FormFactor.of(context) != FormFactor.tv) return child;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (node, event) {
        if (event is KeyUpEvent) return KeyEventResult.ignored;
        final direction = _directionOf(event.logicalKey);
        if (direction == null || !_leaves(direction)) {
          return KeyEventResult.ignored;
        }
        final focused = FocusManager.instance.primaryFocus;
        if (focused == null) return KeyEventResult.ignored;
        focused.focusInDirection(direction);
        return KeyEventResult.handled;
      },
      child: child,
    );
  }

  bool _leaves(TraversalDirection direction) {
    final controller = this.controller;
    if (controller == null) {
      return direction == TraversalDirection.up ||
          direction == TraversalDirection.down;
    }
    final selection = controller.selection;
    return switch (direction) {
      TraversalDirection.up || TraversalDirection.down => true,
      TraversalDirection.left =>
        !selection.isValid ||
            (selection.isCollapsed && selection.baseOffset == 0),
      TraversalDirection.right =>
        !selection.isValid ||
            (selection.isCollapsed &&
                selection.baseOffset >= controller.text.length),
    };
  }

  static TraversalDirection? _directionOf(LogicalKeyboardKey key) =>
      switch (key) {
        LogicalKeyboardKey.arrowUp => TraversalDirection.up,
        LogicalKeyboardKey.arrowDown => TraversalDirection.down,
        LogicalKeyboardKey.arrowLeft => TraversalDirection.left,
        LogicalKeyboardKey.arrowRight => TraversalDirection.right,
        _ => null,
      };
}
