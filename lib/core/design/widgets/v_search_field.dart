import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'src/v_tv_text_keys.dart';
import 'v_focusable.dart';
import 'v_icon.dart';

/// Tailles de la fiche Recherche.
enum VSearchFieldSize {
  /// 40 px, coins de 12 px : listes, écran Direct (`.v-search`).
  compact,

  /// Pilule de 52 px : écran Recherche PC (`.v-search--lg`).
  large,
}

/// Champ de recherche (fiche Recherche) : loupe, saisie, bouton d'effacement.
///
/// [label] est lu par les lecteurs d'écran (`.v-sr` de la fiche) ;
/// [placeholder] s'affiche tant que le champ est vide. Le filtrage (dès le
/// 2e caractère, US03) revient à l'appelant, via [onChanged].
///
/// Focus visible : liseré et halo `accent`, comme `VField`. Échap vide le
/// champ s'il contient du texte.
class VSearchField extends StatefulWidget {
  const VSearchField({
    super.key,
    required this.label,
    required this.clearLabel,
    this.placeholder,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.autofocus = false,
    this.size = VSearchFieldSize.compact,
  });

  final String label;

  /// Libellé et infobulle du bouton d'effacement.
  final String clearLabel;
  final String? placeholder;
  final TextEditingController? controller;

  /// Texte saisi, aussi appelé avec `''` à l'effacement.
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final bool autofocus;
  final VSearchFieldSize size;

  @override
  State<VSearchField> createState() => _VSearchFieldState();
}

class _VSearchFieldState extends State<VSearchField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChange);
    _focusNode.addListener(_onChange);
  }

  @override
  void didUpdateWidget(VSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownController)?.removeListener(_onChange);
      _controller.addListener(_onChange);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocusNode)?.removeListener(_onChange);
      _focusNode.addListener(_onChange);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onChange);
    _focusNode.removeListener(_onChange);
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }

  void _onChange() => setState(() {});

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
    _focusNode.requestFocus();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape &&
        _controller.text.isNotEmpty) {
      _clear();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final large = widget.size == VSearchFieldSize.large;
    final radius = BorderRadius.circular(
      large ? verre.radius.full : VerreMetrics.searchRadius,
    );
    final focused = _focusNode.hasFocus;
    final inputStyle = verre.text.body.copyWith(
      fontSize: large
          ? VerreMetrics.searchFontSizeLg
          : VerreMetrics.searchFontSize,
      color: colors.textPrimary,
    );
    final iconSize = large ? VIcon.md : VIcon.sm;

    return AnimatedContainer(
      duration: verre.effects.durationFocus,
      constraints: BoxConstraints(
        minHeight: large
            ? VerreMetrics.searchHeightLg
            : VerreMetrics.searchHeight,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: large
            ? VerreMetrics.searchPaddingXLg
            : VerreMetrics.searchPaddingX,
      ),
      decoration: BoxDecoration(
        color: colors.surface1,
        borderRadius: radius,
        border: Border.all(
          // Liseré invisible au repos : même couleur que le fond.
          color: focused ? colors.accent : colors.surface1,
          width: VerreMetrics.fieldBorderWidth,
        ),
        boxShadow: focused
            ? [
                BoxShadow(
                  color: colors.accent.withValues(
                    alpha: VerreMetrics.fieldFocusRingOpacity,
                  ),
                  spreadRadius: VerreMetrics.fieldFocusRingWidth,
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          VIcon(VIcons.search, size: iconSize, color: colors.textTertiary),
          SizedBox(
            width: large ? VerreMetrics.searchGapLg : VerreMetrics.searchGap,
          ),
          Expanded(
            child: Focus(
              canRequestFocus: false,
              skipTraversal: true,
              onKeyEvent: _onKey,
              child: MergeSemantics(
                child: Semantics(
                  // Le texte indicatif est déjà lu : pas de libellé en double.
                  label: widget.placeholder == widget.label
                      ? null
                      : widget.label,
                  child: VTvTextKeys(
                    controller: _controller,
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      autofocus: widget.autofocus,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.search,
                      autocorrect: false,
                      onChanged: widget.onChanged,
                      onSubmitted: widget.onSubmitted,
                      style: inputStyle,
                      cursorColor: colors.accent,
                      decoration: InputDecoration.collapsed(
                        hintText: widget.placeholder,
                        hintStyle: inputStyle.copyWith(
                          color: colors.textTertiary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (_controller.text.isNotEmpty) ...[
            SizedBox(
              width: large ? VerreMetrics.searchGapLg : VerreMetrics.searchGap,
            ),
            Tooltip(
              message: widget.clearLabel,
              excludeFromSemantics: true,
              child: VFocusable(
                onPressed: _clear,
                borderRadius: BorderRadius.circular(verre.radius.full),
                semanticLabel: widget.clearLabel,
                builder: (context, state) => Padding(
                  padding: EdgeInsets.all(verre.space.s1),
                  child: VIcon(
                    VIcons.close,
                    size: iconSize,
                    color: state.hovered || state.focused
                        ? colors.textPrimary
                        : colors.textTertiary,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
