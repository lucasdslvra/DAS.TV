import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/verre_context.dart';

/// Cale verticalement un bloc (rangée, hero, section) quand le focus y
/// entre, sur TV (charte : « pas de défilement libre : chaque rangée se
/// cale sur son premier élément focalisé », T10).
///
/// Le défilement vertical le plus proche amène le haut du bloc à [inset]
/// du haut de la zone visible (marge de sécurité de 54 px par défaut des
/// écrans TV), sans dépasser les bords de la liste. Hors TV, l'écran ne
/// pose pas ce widget.
class VTvRowSnap extends StatelessWidget {
  const VTvRowSnap({super.key, required this.child, this.inset = 0});

  final Widget child;

  /// Distance entre le haut de la zone visible et le haut du bloc calé.
  final double inset;

  void _snap(BuildContext context) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached) return;
    final scrollable = Scrollable.maybeOf(context, axis: Axis.vertical);
    if (scrollable == null) return;
    final position = scrollable.position;
    final viewport = RenderAbstractViewport.maybeOf(box);
    if (viewport == null) return;
    final target = (viewport.getOffsetToReveal(box, 0).offset - inset).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if ((target - position.pixels).abs() < 1) return;
    unawaited(
      position.animateTo(
        target,
        duration: context.verre.effects.durationFocus,
        curve: Curves.easeOut,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onFocusChange: (focused) {
      if (focused) _snap(context);
    },
    child: child,
  );
}
