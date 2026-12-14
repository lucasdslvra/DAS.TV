import 'package:material_ui/material_ui.dart';

import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'v_focusable.dart';

/// Taille des touches.
enum VTvKeyboardSize {
  /// Fiche Clavier : 64 × 64 px, 10 px entre les touches.
  regular,

  /// TV-02 : 84 × 76 px, 12 px entre les touches.
  large,
}

/// Disposition des touches.
enum VTvKeyboardLayout {
  /// Adresses (fiche, TV-02) : `.com`, `http://`, MAJ et ↵.
  url,

  /// Recherche (TV-13) : lettres, ⌫, 123, Espace, Effacer et apostrophe.
  search,
}

/// Textes du clavier, déjà traduits.
@immutable
class VTvKeyboardLabels {
  const VTvKeyboardLabels({
    required this.keyboard,
    required this.backspace,
    required this.enter,
    required this.shift,
    required this.shiftKey,
    required this.symbols,
    required this.letters,
    required this.space,
    this.clear = '',
  });

  /// Nom du groupe de touches.
  final String keyboard;
  final String backspace;
  final String enter;

  /// Nom lu de la touche majuscules, et son libellé (« MAJ »).
  final String shift;
  final String shiftKey;

  /// Touche « 123 » et touche « ABC ».
  final String symbols;
  final String letters;
  final String space;

  /// Touche « Effacer » de la disposition [VTvKeyboardLayout.search].
  final String clear;
}

/// Clavier à l'écran (fiche TvKeyboard, `.v-keyboard`) : grille de 7
/// colonnes pilotée à la croix, pour les saisies courtes sur TV.
///
/// Les touches écrivent dans [controller], à la place de la sélection ;
/// ⌫ efface, MAJ passe les lettres en capitales, 123 et ABC changent de
/// page, ↵ appelle [onEnter]. La touche focalisée passe en blanc inversé et
/// grandit (`.v-key.is-focused`). Sur Android TV et Fire TV, le clavier du
/// système reste préféré quand il est disponible : celui-ci sert de repli.
class VTvKeyboard extends StatefulWidget {
  const VTvKeyboard({
    super.key,
    required this.controller,
    required this.labels,
    this.onEnter,
    this.onChanged,
    this.size = VTvKeyboardSize.regular,
    this.layout = VTvKeyboardLayout.url,
  });

  /// Champ qui reçoit la saisie ; `null` : les touches ne font rien.
  final TextEditingController? controller;
  final VTvKeyboardLabels labels;
  final VoidCallback? onEnter;

  /// Texte du champ après chaque touche.
  final ValueChanged<String>? onChanged;
  final VTvKeyboardSize size;
  final VTvKeyboardLayout layout;

  @override
  State<VTvKeyboard> createState() => _VTvKeyboardState();
}

enum _KeyAction { insert, backspace, shift, symbols, letters, enter, clear }

@immutable
class _Key {
  const _Key(this.label, {this.span = 1}) : action = _KeyAction.insert;

  const _Key.action(this.action, {this.span = 1}) : label = '';

  final String label;
  final _KeyAction action;
  final int span;
}

class _VTvKeyboardState extends State<VTvKeyboard> {
  bool _shift = false;
  bool _symbols = false;

  static List<_Key> _row(String keys) => [
    for (final key in keys.split('')) _Key(key),
  ];

  static final List<List<_Key>> _letters = [
    _row('abcdefg'),
    _row('hijklmn'),
    _row('opqrstu'),
    _row('vwxyz.:'),
    [
      ..._row('/-_'),
      const _Key('.com', span: 2),
      const _Key.action(_KeyAction.backspace, span: 2),
    ],
    [
      const _Key.action(_KeyAction.symbols, span: 2),
      const _Key('http://', span: 2),
      const _Key.action(_KeyAction.shift, span: 2),
      const _Key.action(_KeyAction.enter),
    ],
  ];

  static final List<List<_Key>> _symbolRows = [
    _row('1234567'),
    _row('890@#&?'),
    _row("=+%!~*'"),
    _row(r'()[],;$'),
    [
      ..._row('/-_'),
      const _Key('.com', span: 2),
      const _Key.action(_KeyAction.backspace, span: 2),
    ],
    [
      const _Key.action(_KeyAction.letters, span: 2),
      const _Key('https://', span: 2),
      const _Key(' ', span: 2),
      const _Key.action(_KeyAction.enter),
    ],
  ];

  static final List<List<_Key>> _searchLetters = [
    _row('abcdefg'),
    _row('hijklmn'),
    _row('opqrstu'),
    [..._row('vwxyz'), const _Key.action(_KeyAction.backspace, span: 2)],
    [
      const _Key.action(_KeyAction.symbols, span: 2),
      const _Key(' ', span: 2),
      const _Key.action(_KeyAction.clear, span: 2),
      const _Key("'"),
    ],
  ];

  static final List<List<_Key>> _searchSymbols = [
    _row('1234567'),
    _row('890&-:.'),
    _row('!?,()+*'),
    [..._row(r'#@/%$'), const _Key.action(_KeyAction.backspace, span: 2)],
    [
      const _Key.action(_KeyAction.letters, span: 2),
      const _Key(' ', span: 2),
      const _Key.action(_KeyAction.clear, span: 2),
      const _Key("'"),
    ],
  ];

  void _press(_Key key) {
    switch (key.action) {
      case _KeyAction.insert:
        final single = key.label.length == 1;
        _insert(single && _shift ? key.label.toUpperCase() : key.label);
      case _KeyAction.backspace:
        _backspace();
      case _KeyAction.shift:
        setState(() => _shift = !_shift);
      case _KeyAction.symbols:
        setState(() => _symbols = true);
      case _KeyAction.letters:
        setState(() => _symbols = false);
      case _KeyAction.enter:
        widget.onEnter?.call();
      case _KeyAction.clear:
        _clear();
    }
  }

  void _clear() {
    final controller = widget.controller;
    if (controller == null || controller.text.isEmpty) return;
    controller.value = TextEditingValue.empty;
    widget.onChanged?.call('');
  }

  void _insert(String text) {
    final controller = widget.controller;
    if (controller == null) return;
    final value = controller.value;
    final selection = value.selection;
    final start = selection.isValid ? selection.start : value.text.length;
    final end = selection.isValid ? selection.end : value.text.length;
    final updated = value.text.replaceRange(start, end, text);
    controller.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: start + text.length),
    );
    widget.onChanged?.call(updated);
  }

  void _backspace() {
    final controller = widget.controller;
    if (controller == null) return;
    final value = controller.value;
    final text = value.text;
    final selection = value.selection;
    var start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : text.length;
    if (start == end) {
      if (start == 0) return;
      start = start - 1;
    }
    final updated = text.replaceRange(start, end, '');
    controller.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: start),
    );
    widget.onChanged?.call(updated);
  }

  String _labelOf(_Key key) {
    final labels = widget.labels;
    return switch (key.action) {
      _KeyAction.insert when key.label == ' ' => labels.space,
      _KeyAction.insert =>
        key.label.length == 1 && _shift ? key.label.toUpperCase() : key.label,
      _KeyAction.backspace => '⌫',
      _KeyAction.shift => labels.shiftKey,
      _KeyAction.symbols => '123',
      _KeyAction.letters => 'ABC',
      _KeyAction.enter => '↵',
      _KeyAction.clear => labels.clear,
    };
  }

  String? _semanticOf(_Key key) {
    final labels = widget.labels;
    return switch (key.action) {
      _KeyAction.insert when key.label == ' ' => labels.space,
      _KeyAction.insert => null,
      _KeyAction.backspace => labels.backspace,
      _KeyAction.shift => labels.shift,
      _KeyAction.symbols => labels.symbols,
      _KeyAction.letters => labels.letters,
      _KeyAction.enter => labels.enter,
      _KeyAction.clear => labels.clear,
    };
  }

  @override
  Widget build(BuildContext context) {
    final large = widget.size == VTvKeyboardSize.large;
    final width = large
        ? VerreMetrics.keyboardKeyWidthLarge
        : VerreMetrics.keyboardKeyWidth;
    final height = large
        ? VerreMetrics.keyboardKeyHeightLarge
        : VerreMetrics.keyboardKeyHeight;
    final gap = large
        ? VerreMetrics.keyboardGapLarge
        : VerreMetrics.keyboardGap;
    final rows = switch (widget.layout) {
      VTvKeyboardLayout.url => _symbols ? _symbolRows : _letters,
      VTvKeyboardLayout.search => _symbols ? _searchSymbols : _searchLetters,
    };

    return Semantics(
      container: true,
      label: widget.labels.keyboard,
      child: FocusTraversalGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (index, row) in rows.indexed) ...[
              if (index > 0) SizedBox(height: gap),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (column, key) in row.indexed) ...[
                    if (column > 0) SizedBox(width: gap),
                    SizedBox(
                      width: key.span * width + (key.span - 1) * gap,
                      height: height,
                      child: _KeyButton(
                        label: _labelOf(key),
                        semanticLabel: _semanticOf(key),
                        wide: key.span > 1 || key.label.length > 1,
                        selected: key.action == _KeyAction.shift
                            ? _shift
                            : null,
                        onPressed: () => _press(key),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({
    required this.label,
    required this.semanticLabel,
    required this.wide,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final String? semanticLabel;
  final bool wide;
  final bool? selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final radius = BorderRadius.circular(VerreMetrics.keyboardKeyRadius);
    return VFocusable(
      onPressed: onPressed,
      borderRadius: radius,
      focusScale: VerreMetrics.keyboardKeyFocusScale,
      semanticLabel: semanticLabel ?? label,
      selected: selected,
      builder: (context, state) {
        final inverse = state.highlighted;
        // MAJ active, hors focus : voile blanc de l'élément courant (T09).
        final veil = colors.inverseBg.withValues(
          alpha: VerreMetrics.tvSelectedVeilOpacity,
        );
        return DecoratedBox(
          decoration: BoxDecoration(
            color: inverse
                ? colors.inverseBg
                : (selected ?? false)
                ? Color.alphaBlend(veil, colors.surface1)
                : colors.surface1,
            borderRadius: radius,
          ),
          child: Center(
            child: ExcludeSemantics(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.fade,
                softWrap: false,
                style: verre.text.body.copyWith(
                  fontSize: wide
                      ? VerreMetrics.keyboardKeyWideFontSize
                      : VerreMetrics.keyboardKeyFontSize,
                  fontWeight: VerreMetrics.keyboardKeyWeight,
                  color: inverse ? colors.inverseText : colors.textPrimary,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
