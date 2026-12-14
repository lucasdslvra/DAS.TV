import 'package:material_ui/material_ui.dart';

/// Point de départ du focus d'un écran TV (T10) : le premier élément
/// focalisable de [child] prend le focus une fois, dès qu'il est affiché.
///
/// Sans lui, `VTvFocusKeeper` focalise le premier élément dans l'ordre de
/// lecture, souvent la pilule ; et `autofocus` ne sert plus quand le
/// contenu arrive après la première image (données lues en base), car un
/// autre élément a déjà le focus.
///
/// La demande n'est faite qu'une fois par écran : au retour d'un écran
/// empilé, la route rend le focus au dernier élément focalisé.
class VTvInitialFocus extends StatefulWidget {
  const VTvInitialFocus({super.key, required this.child, this.enabled = true});

  final Widget child;

  /// Faux : aucun effet (hors TV).
  final bool enabled;

  @override
  State<VTvInitialFocus> createState() => _VTvInitialFocusState();
}

class _VTvInitialFocusState extends State<VTvInitialFocus> {
  /// Images attendues au plus pour voir apparaître un élément focalisable.
  static const _maxAttempts = 20;

  final _node = FocusNode(
    debugLabel: 'VTvInitialFocus',
    canRequestFocus: false,
    skipTraversal: true,
  );
  bool _done = false;
  int _attempts = 0;

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  void _schedule() {
    if (_done || !widget.enabled) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryFocus());
  }

  void _tryFocus() {
    if (_done || !mounted) return;
    final target = _node.traversalDescendants
        .where((node) => node.canRequestFocus && node.context != null)
        .firstOrNull;
    if (target != null) {
      _done = true;
      target.requestFocus();
      return;
    }
    if (++_attempts < _maxAttempts) {
      _schedule();
      WidgetsBinding.instance.scheduleFrame();
    }
  }

  @override
  Widget build(BuildContext context) {
    _schedule();
    return Focus(
      focusNode: _node,
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      child: widget.child,
    );
  }
}
