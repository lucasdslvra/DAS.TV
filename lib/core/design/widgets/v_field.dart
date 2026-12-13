import 'package:material_ui/material_ui.dart';

import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'src/v_tv_text_keys.dart';

/// Champ de formulaire (fiche Champ) : libellé, saisie, aide ou erreur.
///
/// Saisie active : liseré et halo `accent`. Erreur : liseré `danger` et
/// message en `danger` à la place de l'aide, annoncé aux lecteurs d'écran.
///
/// Sur TV (`.v-tv .v-field`) : saisie de 76 px, texte de 28 px, coins de
/// 18 px ; au focus, liseré `text-primary` et halo blanc de 4 px.
class VField extends StatefulWidget {
  const VField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.error,
    this.placeholder,
    this.obscureText = false,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.autocorrect = true,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.autofocus = false,
    this.raised = false,
  });

  final String label;
  final TextEditingController? controller;

  /// Aide sous le champ, remplacée par [error] s'il y en a une.
  final String? hint;

  /// Message d'erreur : ce qui s'est passé, puis quoi faire.
  final String? error;

  /// Texte d'exemple dans le champ vide.
  final String? placeholder;

  /// Mot de passe (Xtream, US05).
  final bool obscureText;
  final bool enabled;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final bool autocorrect;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final bool autofocus;

  /// Champ posé sur une carte `surface-1` (options avancées) : fond
  /// `surface-2` pour rester visible.
  final bool raised;

  @override
  State<VField> createState() => _VFieldState();
}

class _VFieldState extends State<VField> {
  FocusNode? _ownFocusNode;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(VField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocusNode)?.removeListener(_onFocusChange);
      _focusNode.addListener(_onFocusChange);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _ownFocusNode?.dispose();
    super.dispose();
  }

  void _onFocusChange() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final error = widget.error;
    final hasError = error != null && error.isNotEmpty;
    final focused = _focusNode.hasFocus;
    final tv = FormFactor.of(context) == FormFactor.tv;
    final radius = BorderRadius.circular(
      tv ? VerreMetrics.fieldInputRadiusTv : verre.radius.md,
    );
    final fill = widget.raised ? colors.surface2 : colors.surface1;
    final borderColor = hasError
        ? colors.danger
        : focused
        ? (tv ? colors.textPrimary : colors.accent)
        // Liseré invisible au repos : même couleur que le fond du champ.
        : fill;
    final inputStyle = verre.text.body.copyWith(
      fontSize: tv
          ? VerreMetrics.fieldInputFontSizeTv
          : VerreMetrics.fieldInputFontSize,
      color: colors.textPrimary,
    );
    final focusRing = tv
        ? const BoxShadow(
            color: VerreMetrics.fieldFocusRingColorTv,
            spreadRadius: VerreMetrics.fieldFocusRingWidthTv,
          )
        : BoxShadow(
            color: colors.accent.withValues(
              alpha: VerreMetrics.fieldFocusRingOpacity,
            ),
            spreadRadius: VerreMetrics.fieldFocusRingWidth,
          );
    final message = hasError ? error : widget.hint;

    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.label,
            style: verre.text.footnote.copyWith(
              fontWeight: VerreMetrics.fieldLabelWeight,
              color: colors.textSecondary,
              fontSize: tv ? VerreMetrics.fieldLabelFontSizeTv : null,
              height: tv ? VerreMetrics.fieldLabelLineHeightTv : null,
            ),
          ),
          const SizedBox(height: VerreMetrics.fieldGap),
          AnimatedContainer(
            duration: verre.effects.durationFocus,
            constraints: BoxConstraints(
              minHeight: tv
                  ? VerreMetrics.fieldInputHeightTv
                  : VerreMetrics.fieldInputHeight,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: tv
                  ? VerreMetrics.fieldInputPaddingXTv
                  : VerreMetrics.fieldInputPaddingX,
            ),
            alignment: AlignmentDirectional.centerStart,
            decoration: BoxDecoration(
              color: fill,
              borderRadius: radius,
              border: Border.all(
                color: borderColor,
                width: VerreMetrics.fieldBorderWidth,
              ),
              boxShadow: focused && !hasError ? [focusRing] : null,
            ),
            child: VTvTextKeys(
              controller: widget.controller,
              child: TextField(
                controller: widget.controller,
                focusNode: _focusNode,
                autofocus: widget.autofocus,
                enabled: widget.enabled,
                obscureText: widget.obscureText,
                keyboardType: widget.keyboardType,
                textInputAction: widget.textInputAction,
                autofillHints: widget.autofillHints,
                autocorrect: widget.autocorrect && !widget.obscureText,
                enableSuggestions: !widget.obscureText,
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
                style: inputStyle,
                cursorColor: colors.accent,
                decoration: InputDecoration.collapsed(
                  hintText: widget.placeholder,
                  hintStyle: inputStyle.copyWith(color: colors.textTertiary),
                ),
              ),
            ),
          ),
          if (message != null && message.isNotEmpty) ...[
            const SizedBox(height: VerreMetrics.fieldGap),
            Semantics(
              liveRegion: hasError,
              child: Text(
                message,
                style: verre.text.footnote.copyWith(
                  color: hasError ? colors.danger : colors.textTertiary,
                  fontSize: tv ? VerreMetrics.fieldHintFontSizeTv : null,
                  height: tv ? VerreMetrics.fieldHintLineHeightTv : null,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
