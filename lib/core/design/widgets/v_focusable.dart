import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import '../theme/verre_theme.dart';
import 'src/v_glass.dart';

/// État visuel transmis au constructeur d'un [VFocusable].
@immutable
class VFocusState {
  const VFocusState({
    required this.highlighted,
    required this.focused,
    required this.hovered,
    required this.tv,
  });

  /// Effet de focus visible : clavier, télécommande ou survol.
  final bool highlighted;

  /// A le focus clavier (même si l'effet n'est pas affiché, au tactile).
  final bool focused;
  final bool hovered;

  /// Rendu TV : le composant peut passer en blanc inversé (fiche Focus TV).
  final bool tv;
}

typedef VFocusableBuilder = Widget Function(
  BuildContext context,
  VFocusState state,
);

/// Socle du focus Verre (fiche Focus TV) : un élément focalisé grandit
/// (`focus-scale`) et se soulève (`shadow-focus`), sans anneau de couleur.
///
/// - PC : au survol et au focus clavier (`:focus-visible`).
/// - Mobile : seulement si un clavier est utilisé (tactile : aucun effet).
/// - TV : dès que l'élément a le focus, avec un agrandissement de 1.08.
///
/// Entrée, Espace et la touche OK de la télécommande déclenchent
/// [onPressed]. Sans [onPressed], l'élément est désactivé et ne prend pas le
/// focus. [onSubmitted], s'il est donné, prend Entrée à son compte (Espace et
/// OK restent à [onPressed]) ; [onDoublePressed] répond au double-clic.
class VFocusable extends StatefulWidget {
  const VFocusable({
    super.key,
    required this.builder,
    required this.onPressed,
    required this.borderRadius,
    this.focusScale,
    this.showShadow = true,
    this.semanticLabel,
    this.selected,
    this.isButton = true,
    this.focusNode,
    this.autofocus = false,
    this.onDoublePressed,
    this.onSubmitted,
  });

  final VFocusableBuilder builder;
  final VoidCallback? onPressed;

  /// Double-clic ou double tap (écran Direct PC : plein écran).
  final VoidCallback? onDoublePressed;

  /// Touche Entrée, quand elle doit agir autrement qu'Espace.
  final VoidCallback? onSubmitted;

  /// Forme de l'ombre de focus.
  final BorderRadius borderRadius;

  /// Agrandissement au focus ; celui du [FormFactor] par défaut.
  final double? focusScale;
  final bool showShadow;

  final String? semanticLabel;

  /// Élément sélectionné (onglet courant), pour la sémantique.
  final bool? selected;
  final bool isButton;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<VFocusable> createState() => _VFocusableState();
}

class _VFocusableState extends State<VFocusable> {
  bool _focused = false;
  bool _focusHighlight = false;
  bool _hovered = false;

  bool get _enabled => widget.onPressed != null;

  void _activate() => widget.onPressed?.call();

  void _set(VoidCallback change) {
    if (mounted) setState(change);
  }

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final formFactor = FormFactor.of(context);
    final tv = formFactor.alwaysShowsFocus;
    final preview = VFocusPreview.of(context);
    final highlighted =
        _enabled &&
        (preview || (tv ? _focused : (_focusHighlight || _hovered)));
    final state = VFocusState(
      highlighted: highlighted,
      focused: _focused,
      hovered: _hovered,
      tv: tv,
    );
    final targetScale =
        widget.focusScale ?? formFactor.focusScale(verre.effects);

    final animated = TweenAnimationBuilder<double>(
      tween: Tween(end: highlighted ? 1 : 0),
      duration: verre.effects.durationFocus,
      curve: Curves.easeOut,
      builder: (context, t, child) {
        final shadows = widget.showShadow && t > 0
            ? BoxShadow.lerpList(const [], verre.shadows.focus, t)!
            : const <BoxShadow>[];
        return Transform.scale(
          scale: 1 + (targetScale - 1) * t,
          child: CustomPaint(
            painter: VOuterShadowPainter(
              shadows: shadows,
              borderRadius: widget.borderRadius,
            ),
            child: child,
          ),
        );
      },
      child: widget.builder(context, state),
    );

    return MergeSemantics(
      child: Semantics(
        button: widget.isButton,
        enabled: _enabled,
        selected: widget.selected,
        label: widget.semanticLabel,
        child: FocusableActionDetector(
          enabled: _enabled,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          mouseCursor: _enabled
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          shortcuts: widget.onSubmitted == null ? null : _submitShortcuts,
          actions: {
            _SubmitIntent: CallbackAction<_SubmitIntent>(
              onInvoke: (_) => widget.onSubmitted?.call(),
            ),
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) => _activate(),
            ),
            ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
              onInvoke: (_) => _activate(),
            ),
          },
          onFocusChange: (value) => _set(() => _focused = value),
          onShowFocusHighlight: (value) => _set(() => _focusHighlight = value),
          onShowHoverHighlight: (value) => _set(() => _hovered = value),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _enabled ? _activate : null,
            onDoubleTap: _enabled ? widget.onDoublePressed : null,
            excludeFromSemantics: !_enabled,
            child: animated,
          ),
        ),
      ),
    );
  }
}

/// Entrée sur un [VFocusable] qui a un `onSubmitted`.
class _SubmitIntent extends Intent {
  const _SubmitIntent();
}

const Map<ShortcutActivator, Intent> _submitShortcuts = {
  SingleActivator(LogicalKeyboardKey.enter): _SubmitIntent(),
  SingleActivator(LogicalKeyboardKey.numpadEnter): _SubmitIntent(),
};

/// Liseré du focus clavier d'un élément posé dans un conteneur (segment,
/// en-tête de carte), qui ne grandit pas pour ne pas déborder
/// (`focusScale: 1`, `showShadow: false`) : `accent`, que la charte réserve
/// entre autres au focus clavier. Le survol, lui, passe par un fond
/// `surface-2`. Null hors focus clavier visible. À peindre au premier plan
/// (`foregroundDecoration`) ou dans un `DecoratedBox`, pour ne pas changer
/// la taille de l'élément.
BoxBorder? vInsetFocusBorder(VerreTheme verre, VFocusState state) =>
    state.focused && state.highlighted
    ? Border.all(
        color: verre.colors.accent,
        width: VerreMetrics.insetFocusRingWidth,
      )
    : null;

/// Force l'effet de focus des [VFocusable] du sous-arbre, pour montrer
/// l'état « focalisé » dans la galerie (équivalent de `.is-focused`).
class VFocusPreview extends InheritedWidget {
  const VFocusPreview({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<VFocusPreview>() != null;

  @override
  bool updateShouldNotify(VFocusPreview oldWidget) => false;
}
