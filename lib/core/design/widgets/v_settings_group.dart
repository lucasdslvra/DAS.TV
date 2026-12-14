import 'package:material_ui/material_ui.dart';

import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'v_focusable.dart';
import 'v_icon.dart';
import 'v_toggle.dart';

/// Groupe de réglages façon iOS (fiche Groupe de réglages) : un titre en
/// capitales, puis des [VSettingsRow] sur une carte `surface-1` séparées
/// d'un filet. Réglages (US15), options d'une source.
///
/// [footer] : note sous le groupe (« DAStv ne fournit aucun contenu. »).
class VSettingsGroup extends StatelessWidget {
  const VSettingsGroup({
    super.key,
    this.title,
    required this.children,
    this.footer,
  });

  final String? title;
  final List<Widget> children;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final tv = FormFactor.of(context) == FormFactor.tv;
    final radius = tv ? VerreMetrics.settingsGroupRadiusTv : verre.radius.lg;
    final titleStyle = verre.text.footnote.copyWith(
      fontWeight: VerreMetrics.settingsTitleWeight,
      color: colors.textSecondary,
      fontSize: tv ? VerreMetrics.settingsTitleFontSizeTv : null,
      letterSpacing:
          (tv
              ? VerreMetrics.settingsTitleFontSizeTv
              : verre.text.footnote.fontSize!) *
          VerreMetrics.settingsTitleLetterSpacingEm,
    );
    final rows = <Widget>[
      for (final (index, child) in children.indexed) ...[
        if (index > 0)
          Divider(height: 1, thickness: 1, color: colors.separator),
        _RowPosition(
          first: index == 0,
          last: index == children.length - 1,
          radius: radius,
          child: child,
        ),
      ],
    ];
    return FocusTraversalGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null)
            Padding(
              padding: tv
                  ? VerreMetrics.settingsTitlePaddingTv
                  : VerreMetrics.settingsTitlePadding,
              child: Semantics(
                header: true,
                child: Text(title!.toUpperCase(), style: titleStyle),
              ),
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface1,
              borderRadius: BorderRadius.circular(radius),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: rows,
            ),
          ),
          if (footer != null)
            Padding(
              padding: EdgeInsets.fromLTRB(
                verre.space.s4,
                verre.space.s3,
                verre.space.s4,
                0,
              ),
              child: Text(
                footer!,
                style: verre.text.footnote.copyWith(color: colors.textTertiary),
              ),
            ),
        ],
      ),
    );
  }
}

/// Place d'une ligne dans son groupe : ses coins suivent ceux du groupe.
class _RowPosition extends InheritedWidget {
  const _RowPosition({
    required this.first,
    required this.last,
    required this.radius,
    required super.child,
  });

  final bool first;
  final bool last;
  final double radius;

  static BorderRadius borderRadiusOf(BuildContext context) {
    final position = context.dependOnInheritedWidgetOfExactType<_RowPosition>();
    if (position == null) return BorderRadius.zero;
    final corner = Radius.circular(position.radius);
    return BorderRadius.vertical(
      top: position.first ? corner : Radius.zero,
      bottom: position.last ? corner : Radius.zero,
    );
  }

  @override
  bool updateShouldNotify(_RowPosition oldWidget) =>
      first != oldWidget.first ||
      last != oldWidget.last ||
      radius != oldWidget.radius;
}

enum _RowKind { link, toggle, value, action, choice, custom }

/// Ligne d'un [VSettingsGroup] : icône facultative, libellé et sous-titre
/// (`small`), puis selon la variante :
///
/// - [VSettingsRow.link] : valeur et chevron, ouvre un détail ou un choix ;
/// - [VSettingsRow.toggle] : interrupteur, effet immédiat ;
/// - [VSettingsRow.value] : valeur seule, non cliquable (Version) ;
/// - [VSettingsRow.action] : bouton, en `danger` s'il est destructeur
///   (Vider le cache) ;
/// - [VSettingsRow.choice] : option d'une liste exclusive, coche `accent`
///   sur l'option choisie ;
/// - [VSettingsRow.custom] : contrôle libre à droite ([trailing], contrôle
///   segmenté du thème) et contenu pleine largeur dessous ([below], jauge du
///   cache).
///
/// Focus Verre sur les lignes cliquables ; sur TV, la ligne focalisée passe
/// en blanc inversé. Texte agrandi à 150 % ou plus : la valeur et le
/// contrôle de droite passent sous le libellé.
class VSettingsRow extends StatelessWidget {
  const VSettingsRow.link({
    super.key,
    required this.label,
    this.subtitle,
    this.icon,
    this.value,
    required VoidCallback this.onPressed,
    this.current = false,
    this.autofocus = false,
  }) : _kind = _RowKind.link,
       toggled = false,
       onChanged = null,
       danger = false,
       selected = false,
       trailing = null,
       below = null;

  const VSettingsRow.toggle({
    super.key,
    required this.label,
    this.subtitle,
    this.icon,
    required this.toggled,
    required this.onChanged,
  }) : _kind = _RowKind.toggle,
       current = false,
       autofocus = false,
       value = null,
       onPressed = null,
       danger = false,
       selected = false,
       trailing = null,
       below = null;

  const VSettingsRow.value({
    super.key,
    required this.label,
    this.subtitle,
    this.icon,
    required String this.value,
  }) : _kind = _RowKind.value,
       current = false,
       autofocus = false,
       onPressed = null,
       toggled = false,
       onChanged = null,
       danger = false,
       selected = false,
       trailing = null,
       below = null;

  const VSettingsRow.action({
    super.key,
    required this.label,
    this.subtitle,
    this.icon,
    this.value,
    required this.onPressed,
    this.danger = false,
  }) : _kind = _RowKind.action,
       current = false,
       autofocus = false,
       toggled = false,
       onChanged = null,
       selected = false,
       trailing = null,
       below = null;

  const VSettingsRow.choice({
    super.key,
    required this.label,
    this.subtitle,
    required this.selected,
    required VoidCallback this.onPressed,
  }) : _kind = _RowKind.choice,
       current = false,
       autofocus = false,
       icon = null,
       value = null,
       toggled = false,
       onChanged = null,
       danger = false,
       trailing = null,
       below = null;

  const VSettingsRow.custom({
    super.key,
    required this.label,
    this.subtitle,
    this.icon,
    this.value,
    this.trailing,
    this.below,
  }) : _kind = _RowKind.custom,
       current = false,
       autofocus = false,
       onPressed = null,
       toggled = false,
       onChanged = null,
       danger = false,
       selected = false;

  final _RowKind _kind;
  final String label;
  final String? subtitle;
  final VIcons? icon;

  /// Valeur courante, à droite (`3 s`, `Français`).
  final String? value;

  /// Ligne cliquable (lien, action, choix) ; `null` : action désactivée.
  final VoidCallback? onPressed;

  /// Interrupteur : état et changement (`null` : désactivé).
  final bool toggled;
  final ValueChanged<bool>? onChanged;

  /// Action destructrice, en `danger`.
  final bool danger;

  /// Option choisie (variante choix).
  final bool selected;

  /// Contrôle à droite (variante libre).
  final Widget? trailing;

  /// Contenu pleine largeur sous la ligne (variante libre).
  final Widget? below;

  /// Lien vers le volet affiché (catégories des Réglages TV, TV-14) : voile
  /// blanc à 20 % tant qu'il n'a pas le focus (fiche Focus TV).
  final bool current;

  /// Prend le focus à l'ouverture de l'écran (TV).
  final bool autofocus;

  bool get _pressable =>
      _kind == _RowKind.link ||
      _kind == _RowKind.action ||
      _kind == _RowKind.choice;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final tv = FormFactor.of(context) == FormFactor.tv;
    final borderRadius = tv
        ? BorderRadius.circular(VerreMetrics.settingsRowRadiusTv)
        : _RowPosition.borderRadiusOf(context);

    if (_pressable) {
      return VFocusable(
        onPressed: onPressed,
        borderRadius: borderRadius,
        focusScale: tv ? VerreMetrics.settingsRowFocusScaleTv : 1,
        showShadow: tv,
        selected: _kind == _RowKind.choice
            ? selected
            : current
            ? true
            : null,
        semanticLabel: _semanticLabel,
        autofocus: autofocus,
        builder: (context, state) {
          final inverse = state.tv && state.highlighted;
          return DecoratedBox(
            decoration: BoxDecoration(
              color: inverse
                  ? verre.colors.inverseBg
                  : current && state.tv
                  ? verre.colors.onMedia.withValues(
                      alpha: VerreMetrics.tvSelectedVeilOpacity,
                    )
                  : state.highlighted
                  ? verre.colors.surface2.withValues(
                      alpha: VerreMetrics.settingsRowHoverOpacity,
                    )
                  : null,
              borderRadius: borderRadius,
              border: tv ? null : vInsetFocusBorder(verre, state),
            ),
            child: ExcludeSemantics(
              child: _content(context, tv: tv, inverse: inverse),
            ),
          );
        },
      );
    }

    final content = _content(context, tv: tv, inverse: false);
    if (_kind == _RowKind.toggle && onChanged != null) {
      // Toute la ligne bascule au toucher ; le focus et la sémantique
      // restent sur l'interrupteur.
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: () => onChanged!(!toggled),
        child: content,
      );
    }
    return MergeSemantics(child: content);
  }

  /// Libellé lu par les lecteurs d'écran : libellé, sous-titre, valeur.
  String get _semanticLabel =>
      [label, ?subtitle, ?value].where((part) => part.isNotEmpty).join(', ');

  Widget _content(
    BuildContext context, {
    required bool tv,
    required bool inverse,
  }) {
    final verre = context.verre;
    final colors = verre.colors;
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) >=
        VerreMetrics.settingsStackedTextScale;
    final primary = inverse
        ? colors.inverseText
        : danger
        ? colors.danger
        : colors.textPrimary;
    Color secondary(Color color) => inverse
        ? colors.inverseText.withValues(
            alpha: VerreMetrics.settingsRowFocusedSecondaryOpacity,
          )
        : color;

    final labelStyle = verre.text.body.copyWith(
      fontSize: tv
          ? VerreMetrics.settingsRowFontSizeTv
          : VerreMetrics.settingsRowFontSize,
      height: verre.text.headline.height,
      color: primary,
    );
    final subtitleStyle = verre.text.footnote.copyWith(
      fontSize: tv ? VerreMetrics.settingsSubtitleFontSizeTv : null,
      color: secondary(colors.textTertiary),
    );
    final valueStyle = verre.text.callout.copyWith(
      fontSize: tv
          ? VerreMetrics.settingsValueFontSizeTv
          : VerreMetrics.settingsValueFontSize,
      fontWeight: FontWeight.normal,
      color: secondary(colors.textSecondary),
    );
    final iconSize = tv ? VIcon.md : VIcon.sm;
    final gap = tv
        ? VerreMetrics.settingsRowGapTv
        : VerreMetrics.settingsRowGap;

    final valueText = value == null
        ? null
        : Text(
            value!,
            style: valueStyle,
            maxLines: stacked ? null : 1,
            softWrap: stacked,
            overflow: stacked ? null : TextOverflow.ellipsis,
          );

    // Valeur à sa largeur naturelle, calée à droite ; le libellé prend le
    // reste (`.v-group__label { flex: 1 }`). Un `Flexible` partagerait la
    // ligne en deux moitiés et poserait la valeur au milieu.
    Widget cappedValue(double rowWidth) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: rowWidth * VerreMetrics.settingsValueMaxWidthFraction,
      ),
      child: valueText,
    );

    List<Widget> end(double rowWidth) => [
      if (!stacked && valueText != null) cappedValue(rowWidth),
      if (_kind == _RowKind.link)
        VIcon(
          VIcons.right,
          size: iconSize,
          color: secondary(colors.textTertiary),
        ),
      if (_kind == _RowKind.choice && selected)
        VIcon(
          VIcons.check,
          size: iconSize,
          color: inverse ? colors.inverseText : colors.accent,
        ),
      if (_kind == _RowKind.toggle)
        VToggle(value: toggled, onChanged: onChanged, semanticLabel: label),
      if (!stacked && trailing != null) trailing!,
    ];

    final labelColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: labelStyle),
        if (subtitle != null) ...[
          const SizedBox(height: VerreMetrics.settingsLabelGap),
          Text(subtitle!, style: subtitleStyle),
        ],
        if (stacked && valueText != null) ...[
          const SizedBox(height: VerreMetrics.settingsLabelGap),
          valueText,
        ],
      ],
    );

    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: tv
            ? VerreMetrics.settingsRowMinHeightTv
            : VerreMetrics.settingsRowMinHeight,
      ),
      child: Padding(
        padding: tv
            ? VerreMetrics.settingsRowPaddingTv
            : VerreMetrics.settingsRowPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LayoutBuilder(
              builder: (context, constraints) => Row(
                children: [
                  if (icon != null) ...[
                    _RowIcon(icon: icon!, tv: tv),
                    SizedBox(width: gap),
                  ],
                  Expanded(child: labelColumn),
                  for (final widget in end(constraints.maxWidth)) ...[
                    SizedBox(width: gap),
                    widget,
                  ],
                ],
              ),
            ),
            if (stacked && trailing != null) ...[
              SizedBox(height: verre.space.s2),
              // Contrôle plus large que la ligne (texte agrandi) : réduit
              // plutôt que de déborder.
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: trailing,
              ),
            ],
            if (below != null) ...[SizedBox(height: verre.space.s2), below!],
          ],
        ),
      ),
    );
  }
}

class _RowIcon extends StatelessWidget {
  const _RowIcon({required this.icon, required this.tv});

  final VIcons icon;
  final bool tv;

  @override
  Widget build(BuildContext context) {
    final colors = context.verre.colors;
    return Container(
      width: VerreMetrics.settingsIconBox,
      height: VerreMetrics.settingsIconBox,
      decoration: BoxDecoration(
        color: colors.surface2,
        borderRadius: BorderRadius.circular(VerreMetrics.settingsIconRadius),
      ),
      alignment: Alignment.center,
      child: VIcon(
        icon,
        size: tv ? VIcon.md : VIcon.sm,
        color: colors.textPrimary,
      ),
    );
  }
}
