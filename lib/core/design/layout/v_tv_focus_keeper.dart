import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Garde toujours un élément focalisé sur TV (fiche Focus TV, T09).
///
/// Quand le focus retombe sur une portée sans élément focalisé (écran
/// ouvert, élément retiré de l'arbre), il est rendu après l'image en cours :
/// - à l'élément le plus proche de celui qui vient de disparaître, s'il
///   était dans la même portée ;
/// - sinon au premier élément de la portée, dans l'ordre de lecture.
///
/// Le retour sur un écran rend déjà le focus à son dernier élément
/// focalisé : chaque route garde le sien (`FocusScopeNode`).
class VTvFocusKeeper extends StatefulWidget {
  const VTvFocusKeeper({super.key, required this.child});

  final Widget child;

  @override
  State<VTvFocusKeeper> createState() => _VTvFocusKeeperState();
}

class _VTvFocusKeeperState extends State<VTvFocusKeeper> {
  static final _policy = ReadingOrderTraversalPolicy();

  /// Centre du dernier élément focalisé, et portées qui le contenaient.
  Offset? _lastCenter;
  Set<FocusScopeNode> _lastScopes = const {};
  bool _scheduled = false;

  FocusManager get _manager => FocusManager.instance;

  @override
  void initState() {
    super.initState();
    _manager.addListener(_onFocusChanged);
    _onFocusChanged();
  }

  @override
  void dispose() {
    _manager.removeListener(_onFocusChanged);
    super.dispose();
  }

  void _onFocusChanged() {
    final primary = _manager.primaryFocus;
    if (primary != null && primary is! FocusScopeNode) {
      if (primary.context != null) {
        _lastCenter = primary.rect.center;
        _lastScopes = primary.ancestors.whereType<FocusScopeNode>().toSet();
      }
      return;
    }
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (mounted) _restore();
    });
  }

  void _restore() {
    final primary = _manager.primaryFocus;
    if (primary != null && primary is! FocusScopeNode) return;
    var scope = primary as FocusScopeNode? ?? _manager.rootScope;
    // Descend jusqu'à la portée la plus profonde déjà focalisée (route
    // courante, dialogue).
    while (scope.focusedChild is FocusScopeNode) {
      scope = scope.focusedChild! as FocusScopeNode;
    }
    final target = _lastScopes.contains(scope)
        ? _nearest(scope) ?? _first(scope)
        : _first(scope);
    target?.requestFocus();
  }

  /// Élément focalisable de [scope] le plus proche du dernier focalisé.
  FocusNode? _nearest(FocusScopeNode scope) {
    final center = _lastCenter;
    if (center == null) return null;
    FocusNode? best;
    var bestDistance = double.infinity;
    for (final node in scope.traversalDescendants) {
      if (node is FocusScopeNode || node.context == null) continue;
      final distance = (node.rect.center - center).distanceSquared;
      if (distance < bestDistance) {
        best = node;
        bestDistance = distance;
      }
    }
    return best;
  }

  /// Premier élément focalisable de [scope], en descendant dans les
  /// portées imbriquées.
  FocusNode? _first(FocusScopeNode scope) {
    FocusNode? node = scope;
    for (var depth = 0; depth < 8 && node is FocusScopeNode; depth++) {
      final next = _policy.findFirstFocus(node, ignoreCurrentFocus: true);
      if (next == null || identical(next, node)) return null;
      node = next;
    }
    return node is FocusScopeNode ? null : node;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// ↑/↓ dans un volet TV (détail des Réglages, des Sources, T10) : le focus
/// passe à l'élément le plus proche dans cette direction, sans quitter
/// [pane] ; aux bords, il reste où il est. Renvoie `handled` pour ↑/↓,
/// `ignored` pour les autres touches.
KeyEventResult keepVerticalFocusIn(FocusNode pane, KeyEvent event) {
  if (event is KeyUpEvent) return KeyEventResult.ignored;
  final down = switch (event.logicalKey) {
    LogicalKeyboardKey.arrowUp => false,
    LogicalKeyboardKey.arrowDown => true,
    _ => null,
  };
  final current = FocusManager.instance.primaryFocus;
  if (down == null || current == null) return KeyEventResult.ignored;
  final from = current.rect.center;
  FocusNode? best;
  var bestScore = double.infinity;
  for (final node in pane.traversalDescendants) {
    if (node == current || !node.canRequestFocus) continue;
    final to = node.rect.center;
    final dy = down ? to.dy - from.dy : from.dy - to.dy;
    if (dy <= 0) continue;
    // La ligne la plus proche d'abord, puis la colonne.
    final score = dy * 1000 + (to.dx - from.dx).abs();
    if (score < bestScore) {
      bestScore = score;
      best = node;
    }
  }
  if (best != null) {
    FocusTraversalPolicy.defaultTraversalRequestFocusCallback(best);
  }
  return KeyEventResult.handled;
}
