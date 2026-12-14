import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'v_focusable.dart';
import 'v_icon.dart';
import 'v_icon_button.dart';

/// Rangée horizontale (fiche Rangée) : titre `title-3`, lien « Tout voir »,
/// puis les cartes, qui défilent sans barre visible.
///
/// Les cartes sont construites à la demande (`ListView.builder`). La hauteur
/// de la rangée est celle de [prototypeItem], posé invisible sous la liste :
/// elle suit donc le texte agrandi.
///
/// Marges latérales du format (`space-12` sur PC, `space-5` sur mobile,
/// `space-tv` sur TV). Sur PC, des flèches apparaissent au survol quand la
/// rangée peut défiler. Sur TV, la rangée se cale sur la carte focalisée,
/// posée contre la marge (charte : pas de défilement libre).
///
/// ← sur la première carte et → sur la dernière ne font rien : le focus ne
/// saute pas dans la rangée voisine (↑ et ↓ y mènent).
class VRail extends StatefulWidget {
  const VRail({
    super.key,
    required this.title,
    required this.itemCount,
    required this.itemBuilder,
    required this.prototypeItem,
    this.moreLabel,
    this.onMore,
    this.previousLabel,
    this.nextLabel,
    this.gap,
  });

  final String title;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  /// Carte représentative, qui donne la hauteur de la rangée.
  final Widget prototypeItem;

  /// Libellé du lien de droite (« Tout voir ») ; sans lui, pas de lien.
  final String? moreLabel;
  final VoidCallback? onMore;

  /// Libellés des flèches de défilement (PC), pour les lecteurs d'écran.
  final String? previousLabel;
  final String? nextLabel;

  /// Écart entre les cartes ; par défaut `space-6` (cartes 16:9) sur PC et
  /// `space-3` sur mobile. Sur TV, toujours 36 px (`.v-tv .v-rail`).
  final double? gap;

  @override
  State<VRail> createState() => _VRailState();
}

class _VRailState extends State<VRail> {
  final _scroll = ScrollController();
  bool _hovered = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _step(int direction) {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    final target =
        (position.pixels +
                direction *
                    position.viewportDimension *
                    VerreMetrics.railArrowStep)
            .clamp(position.minScrollExtent, position.maxScrollExtent);
    unawaited(
      _scroll.animateTo(
        target,
        duration: context.verre.effects.durationFocus,
        curve: Curves.easeOut,
      ),
    );
  }

  /// Cale la rangée pour que la carte [item] touche la marge de gauche
  /// [margin] (TV).
  void _alignOn(BuildContext item, double margin) {
    if (!_scroll.hasClients) return;
    final box = item.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final free = _scroll.position.viewportDimension - box.size.width;
    final alignment = free <= 0 ? 0.0 : (margin / free).clamp(0.0, 1.0);
    // La rangée seule : la page qui la contient se cale à part
    // (`VTvRowSnap`).
    unawaited(
      _scroll.position.ensureVisible(
        box,
        alignment: alignment,
        duration: context.verre.effects.durationFocus,
        curve: Curves.easeOut,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final formFactor = FormFactor.of(context);
    final tv = formFactor == FormFactor.tv;
    final mobile = formFactor == FormFactor.mobile;
    final margin = formFactor.pageMargin(verre.space);
    final gap = tv
        ? VerreMetrics.railGapTv
        : widget.gap ?? (mobile ? verre.space.s3 : verre.space.s6);
    final padding =
        (tv
                ? VerreMetrics.railPaddingTv
                : mobile
                ? VerreMetrics.railPaddingMobile
                : VerreMetrics.railPadding)
            .copyWith(left: margin, right: margin);

    final list = ListView.separated(
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      // Les cartes grandissent au focus : rien n'est rogné sur les bords.
      clipBehavior: Clip.none,
      padding: padding,
      itemCount: widget.itemCount,
      separatorBuilder: (context, index) => SizedBox(width: gap),
      itemBuilder: (context, index) {
        Widget item = Align(
          alignment: Alignment.topCenter,
          child: widget.itemBuilder(context, index),
        );
        // Aux deux bouts, ← et → restent dans la rangée : seuls ↑ et ↓ en
        // sortent (demande du 14/12/2026).
        final first = index == 0;
        final last = index == widget.itemCount - 1;
        if (first || last) {
          item = Focus(
            canRequestFocus: false,
            skipTraversal: true,
            includeSemantics: false,
            onKeyEvent: (node, event) {
              if (event is KeyUpEvent) return KeyEventResult.ignored;
              final key = event.logicalKey;
              final blocked =
                  (last && key == LogicalKeyboardKey.arrowRight) ||
                  (first && key == LogicalKeyboardKey.arrowLeft);
              return blocked ? KeyEventResult.handled : KeyEventResult.ignored;
            },
            child: item,
          );
        }
        if (tv) {
          item = Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onFocusChange: (focused) {
              if (focused) _alignOn(context, margin);
            },
            child: item,
          );
        }
        return item;
      },
    );

    final rail = Stack(
      children: [
        // Donne sa hauteur à la rangée, sans être vu, touché ni focalisé.
        ExcludeFocus(
          child: Visibility(
            visible: false,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: Padding(
              padding: padding,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: widget.prototypeItem,
              ),
            ),
          ),
        ),
        Positioned.fill(child: list),
        if (!mobile && _hovered) ...[
          _Arrow(
            controller: _scroll,
            direction: -1,
            icon: VIcons.left,
            label: widget.previousLabel,
            onPressed: () => _step(-1),
          ),
          _Arrow(
            controller: _scroll,
            direction: 1,
            icon: VIcons.right,
            label: widget.nextLabel,
            onPressed: () => _step(1),
          ),
        ],
      ],
    );

    return FocusTraversalGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: margin),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      widget.title,
                      style: tv
                          ? verre.text.tvTitle
                          : mobile
                          ? verre.text.title3.copyWith(
                              fontSize: VerreMetrics.sectionTitleFontSizeMobile,
                            )
                          : verre.text.title3,
                    ),
                  ),
                ),
                if (widget.moreLabel case final label?) ...[
                  const SizedBox(width: VerreMetrics.sectionHeadGap),
                  _MoreLink(label: label, onPressed: widget.onMore),
                ],
              ],
            ),
          ),
          SizedBox(
            height: tv ? VerreMetrics.sectionGapTv : VerreMetrics.sectionGap,
          ),
          MouseRegion(
            onEnter: (_) => setState(() => _hovered = true),
            onExit: (_) => setState(() => _hovered = false),
            child: rail,
          ),
        ],
      ),
    );
  }
}

/// Lien « Tout voir » (`.v-section__more`).
class _MoreLink extends StatelessWidget {
  const _MoreLink({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final tv = FormFactor.of(context) == FormFactor.tv;
    final radius = BorderRadius.circular(verre.radius.xs);
    return VFocusable(
      onPressed: onPressed,
      borderRadius: radius,
      showShadow: false,
      builder: (context, state) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          border: vInsetFocusBorder(verre, state),
        ),
        child: Text(
          label,
          style: verre.text.callout.copyWith(
            fontSize: tv
                ? VerreMetrics.sectionMoreFontSizeTv
                : VerreMetrics.sectionMoreFontSize,
            color: state.hovered
                ? verre.colors.textPrimary
                : verre.colors.textSecondary,
          ),
        ),
      ),
    );
  }
}

/// Flèche de défilement d'une rangée, au survol sur PC ; masquée au bout.
class _Arrow extends StatelessWidget {
  const _Arrow({
    required this.controller,
    required this.direction,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final ScrollController controller;
  final int direction;
  final VIcons icon;
  final String? label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    return PositionedDirectional(
      top: 0,
      bottom: 0,
      start: direction < 0 ? verre.space.s3 : null,
      end: direction > 0 ? verre.space.s3 : null,
      child: Center(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            if (!controller.hasClients) return const SizedBox.shrink();
            final position = controller.position;
            if (!position.hasContentDimensions) return const SizedBox.shrink();
            final canScroll = direction < 0
                ? position.pixels > position.minScrollExtent
                : position.pixels < position.maxScrollExtent;
            if (!canScroll) return const SizedBox.shrink();
            // Les flèches ne servent qu'à la souris : le clavier parcourt
            // les cartes, qui font défiler la rangée.
            return ExcludeFocus(
              child: VIconButton(
                icon: icon,
                semanticLabel: label ?? '',
                onPressed: onPressed,
              ),
            );
          },
        ),
      ),
    );
  }
}
