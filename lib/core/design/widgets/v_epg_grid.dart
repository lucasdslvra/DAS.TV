import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerScrollEvent;
import 'package:material_ui/material_ui.dart';

import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'src/v_glass.dart';
import 'v_focusable.dart';

/// Place d'un programme par rapport à l'heure courante (`.v-epg__cell`).
enum VEpgCellState {
  /// Fini : fond transparent, contour, textes `text-tertiary` (`--past`).
  past,

  /// En cours : fond `surface-2` (`--now`).
  now,

  /// À venir : fond `surface-1`.
  upcoming,
}

/// Programme d'une ligne du guide.
@immutable
class VEpgCell {
  const VEpgCell({
    required this.start,
    required this.end,
    required this.title,
    required this.time,
    this.compactTime,
    this.state = VEpgCellState.upcoming,
    this.selected = false,
    this.onPressed,
    this.onDoublePressed,
    this.onSubmitted,
    this.semanticLabel,
    this.onFocused,
    this.focusNode,
  });

  final DateTime start;
  final DateTime end;
  final String title;

  /// Horaires (« 20:50 – 21:45 »).
  final String time;

  /// Horaires d'une cellule étroite (« 20:50 ») ; [time] à défaut.
  final String? compactTime;

  final VEpgCellState state;

  /// Programme choisi (PC : panneau du bas) : blanc inversé, `shadow-focus`
  /// (`.is-focused`).
  final bool selected;
  final VoidCallback? onPressed;
  final VoidCallback? onDoublePressed;

  /// Entrée, si elle agit autrement que le clic (PC : lancer la chaîne).
  final VoidCallback? onSubmitted;
  final String? semanticLabel;

  /// La cellule vient de prendre le focus (TV-06 : l'aperçu la suit).
  final VoidCallback? onFocused;

  /// Nœud de focus fourni par l'écran, pour donner le focus à la cellule.
  final FocusNode? focusNode;
}

/// Grille du guide (fiche EpgGrid ; PC-06, MO-06) : chaînes en lignes,
/// temps en colonnes par demi-heure, cellules proportionnelles à la durée,
/// ligne rouge « maintenant ».
///
/// - La colonne des chaînes et la ligne des heures restent en place ; les
///   programmes défilent dans les deux sens, sur toute la journée
///   [`start`, `end`[.
/// - La fenêtre visible couvre 3 h sur PC, 1 h 30 sur mobile, 2 h sur TV
///   (TV-06).
/// - [visibleRows] : nombre de chaînes visibles à la fois ; les lignes se
///   partagent alors la hauteur (TV-06 : 6 chaînes), sans descendre sous
///   la hauteur de leur texte.
/// - Lignes construites à la demande ([rowCount], [channelBuilder],
///   [rowBuilder] qui rend en général une [VEpgRow]).
/// - [controller] ramène la grille sur une heure (« Maintenant »).
///
/// Texte agrandi : lignes et heures grandissent avec lui.
class VEpgGrid extends StatefulWidget {
  const VEpgGrid({
    super.key,
    required this.start,
    required this.end,
    required this.rowCount,
    required this.channelBuilder,
    required this.rowBuilder,
    required this.timeLabel,
    this.now,
    this.initialTime,
    this.controller,
    this.visibleRows,
  });

  /// Début et fin de la journée affichée.
  final DateTime start;
  final DateTime end;

  final int rowCount;

  /// Tête de ligne, en général une [VEpgChannel].
  final IndexedWidgetBuilder channelBuilder;

  /// Programmes de la ligne, en général une [VEpgRow].
  final IndexedWidgetBuilder rowBuilder;

  /// Heure affichée en tête de colonne (« 20:30 »).
  final String Function(DateTime time) timeLabel;

  /// Heure courante ; ligne « maintenant » si elle tombe dans la journée.
  final DateTime? now;

  /// Heure amenée près du bord gauche à l'ouverture ; [now] à défaut.
  final DateTime? initialTime;

  final VEpgGridController? controller;

  /// Chaînes visibles à la fois ; `null` : hauteur de ligne de la fiche.
  final int? visibleRows;

  @override
  State<VEpgGrid> createState() => _VEpgGridState();
}

/// Commande une [VEpgGrid] : [showTime] la fait défiler jusqu'à une heure.
class VEpgGridController extends ChangeNotifier {
  DateTime? _target;

  /// Amène [time] près du bord gauche (15 % de la fenêtre avant elle).
  void showTime(DateTime time) {
    _target = time;
    notifyListeners();
  }
}

class _VEpgGridState extends State<VEpgGrid> {
  final _headerScroll = ScrollController();
  final _bodyScroll = ScrollController();
  final _channelsScroll = ScrollController();
  final _rowsScroll = ScrollController();

  /// Pixels par minute de la dernière mise en page.
  double _pixelsPerMinute = 1;
  double _viewportWidth = 0;
  bool _positioned = false;

  @override
  void initState() {
    super.initState();
    _bodyScroll.addListener(_syncHeader);
    _rowsScroll.addListener(_syncChannels);
    widget.controller?.addListener(_onControllerTarget);
  }

  @override
  void didUpdateWidget(VEpgGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onControllerTarget);
      widget.controller?.addListener(_onControllerTarget);
    }
    if (oldWidget.start != widget.start) _positioned = false;
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onControllerTarget);
    _headerScroll.dispose();
    _bodyScroll.dispose();
    _channelsScroll.dispose();
    _rowsScroll.dispose();
    super.dispose();
  }

  void _syncHeader() {
    if (_headerScroll.hasClients &&
        _headerScroll.offset != _bodyScroll.offset) {
      _headerScroll.jumpTo(_bodyScroll.offset);
    }
  }

  void _syncChannels() {
    if (_channelsScroll.hasClients &&
        _channelsScroll.offset != _rowsScroll.offset) {
      _channelsScroll.jumpTo(_rowsScroll.offset);
    }
  }

  void _onControllerTarget() {
    final target = widget.controller?._target;
    if (target != null) _scrollTo(target, animate: true);
  }

  void _scrollTo(DateTime time, {bool animate = false}) {
    if (!_bodyScroll.hasClients) return;
    final lead = _viewportWidth * VerreMetrics.epgNowLead;
    final minutes = time.difference(widget.start).inSeconds / 60;
    final offset = (minutes * _pixelsPerMinute - lead).clamp(
      0.0,
      _bodyScroll.position.maxScrollExtent,
    );
    if (animate) {
      _bodyScroll.animateTo(
        offset,
        duration: context.verre.effects.durationFocus,
        curve: Curves.easeOut,
      );
    } else {
      _bodyScroll.jumpTo(offset);
    }
  }

  /// Molette ou glisser sur la colonne des chaînes : fait défiler les
  /// lignes, qu'elle suit.
  void _scrollRowsBy(double delta) {
    if (!_rowsScroll.hasClients) return;
    final position = _rowsScroll.position;
    _rowsScroll.jumpTo(
      (position.pixels + delta).clamp(0.0, position.maxScrollExtent),
    );
  }

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final formFactor = FormFactor.of(context);
    final mobile = formFactor == FormFactor.mobile;
    final tv = formFactor == FormFactor.tv;
    final scaler = MediaQuery.textScalerOf(context);
    double grown(double base, double text) =>
        base + math.max(0, scaler.scale(text) - text);

    // TV : `.v-tv .v-epg` (colonne de 320 px, lignes de 104 px).
    final channelWidth = tv
        ? VerreMetrics.epgChannelWidthTv
        : mobile
        ? VerreMetrics.epgChannelWidthMobile
        : VerreMetrics.epgChannelWidthDesktop;
    final timesFont = tv
        ? VerreMetrics.epgTimesFontSizeTv
        : mobile
        ? VerreMetrics.epgTimesFontSizeMobile
        : VerreMetrics.epgTimesFontSizeDesktop;
    final timesHeight = grown(
      tv
          ? VerreMetrics.epgTimesHeightTv
          : mobile
          ? VerreMetrics.epgTimesHeightMobile
          : VerreMetrics.epgTimesHeightDesktop,
      timesFont,
    );
    final textHeight = tv
        ? VerreMetrics.epgCellTitleFontSizeTv *
                  VerreMetrics.epgCellTitleLineHeightTv +
              VerreMetrics.epgCellTimeFontSizeTv *
                  VerreMetrics.epgCellTimeLineHeightTv
        : VerreMetrics.epgCellTitleFontSize *
                  VerreMetrics.epgCellTitleLineHeight +
              VerreMetrics.epgCellTimeFontSize *
                  VerreMetrics.epgCellTimeLineHeight;
    final baseRowHeight = grown(
      tv
          ? VerreMetrics.epgRowHeightTv
          : mobile
          ? VerreMetrics.epgRowHeightMobile
          : VerreMetrics.epgRowHeightDesktop,
      textHeight,
    );
    // Hauteur minimale d'une ligne : son texte et ses marges.
    final minRowHeight =
        scaler.scale(textHeight) +
        VerreMetrics.epgCellTextGap +
        2 *
            ((tv
                    ? VerreMetrics.epgRowPaddingYTv
                    : VerreMetrics.epgRowPaddingY) +
                VerreMetrics.epgCellMinPaddingY);
    final nowLineWidth = tv
        ? VerreMetrics.epgNowLineWidthTv
        : VerreMetrics.epgNowLineWidth;
    final span = tv
        ? VerreMetrics.tvGuideVisibleSpan
        : mobile
        ? VerreMetrics.epgVisibleSpanMobile
        : VerreMetrics.epgVisibleSpanDesktop;
    final totalMinutes = widget.end.difference(widget.start).inMinutes;
    final separator = BorderSide(
      color: colors.separator,
      width: VerreMetrics.separatorWidth,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final rows = widget.visibleRows;
        final rowHeight = rows == null || !constraints.hasBoundedHeight
            ? baseRowHeight
            : math.max(
                minRowHeight,
                (constraints.maxHeight - timesHeight - 2) / rows,
              );
        final viewport = math.max(0.0, constraints.maxWidth - channelWidth);
        _viewportWidth = viewport;
        _pixelsPerMinute = viewport / span.inMinutes;
        final totalWidth = totalMinutes * _pixelsPerMinute;
        if (!_positioned) {
          _positioned = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            final time = widget.initialTime ?? widget.now;
            if (time != null) _scrollTo(time);
          });
        }
        final now = widget.now;
        final nowX =
            now != null &&
                !now.isBefore(widget.start) &&
                now.isBefore(widget.end)
            ? now.difference(widget.start).inSeconds / 60 * _pixelsPerMinute
            : null;

        final header = Row(
          children: [
            SizedBox(width: channelWidth, height: timesHeight),
            Expanded(
              child: SingleChildScrollView(
                controller: _headerScroll,
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                child: SizedBox(
                  width: totalWidth,
                  height: timesHeight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      for (var minute = 0; minute < totalMinutes; minute += 30)
                        Positioned(
                          left: minute * _pixelsPerMinute,
                          top: 0,
                          bottom: 0,
                          child: Padding(
                            padding: EdgeInsetsDirectional.only(
                              start: tv
                                  ? VerreMetrics.epgTimesPaddingStartTv
                                  : VerreMetrics.epgTimesPaddingStart,
                            ),
                            child: Center(
                              child: Text(
                                widget.timeLabel(
                                  widget.start.add(Duration(minutes: minute)),
                                ),
                                style: verre.text.footnote.tabular.copyWith(
                                  fontSize: timesFont,
                                  fontWeight: FontWeight.w600,
                                  color: colors.textTertiary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      if (nowX != null)
                        Positioned(
                          left: nowX - VerreMetrics.epgNowDot / 2,
                          bottom: -VerreMetrics.epgNowDot / 2,
                          child: Container(
                            width: VerreMetrics.epgNowDot,
                            height: VerreMetrics.epgNowDot,
                            decoration: BoxDecoration(
                              color: colors.live,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );

        final channels = Listener(
          onPointerSignal: (event) {
            if (event is PointerScrollEvent) {
              _scrollRowsBy(event.scrollDelta.dy);
            }
          },
          child: GestureDetector(
            onVerticalDragUpdate: (details) => _scrollRowsBy(-details.delta.dy),
            child: SizedBox(
              width: channelWidth,
              child: ListView.builder(
                controller: _channelsScroll,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.only(
                  bottom: MediaQuery.paddingOf(context).bottom,
                ),
                itemExtent: rowHeight,
                itemCount: widget.rowCount,
                itemBuilder: (context, index) => DecoratedBox(
                  decoration: BoxDecoration(border: Border(bottom: separator)),
                  child: widget.channelBuilder(context, index),
                ),
              ),
            ),
          ),
        );

        final body = SingleChildScrollView(
          controller: _bodyScroll,
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: totalWidth,
            child: Stack(
              children: [
                _EpgLayout(
                  start: widget.start,
                  end: widget.end,
                  pixelsPerMinute: _pixelsPerMinute,
                  child: FocusTraversalGroup(
                    child: ListView.builder(
                      controller: _rowsScroll,
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.paddingOf(context).bottom,
                      ),
                      itemExtent: rowHeight,
                      itemCount: widget.rowCount,
                      itemBuilder: (context, index) => DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border(bottom: separator),
                        ),
                        child: widget.rowBuilder(context, index),
                      ),
                    ),
                  ),
                ),
                if (nowX != null)
                  Positioned(
                    left: nowX - nowLineWidth / 2,
                    top: 0,
                    bottom: 0,
                    width: nowLineWidth,
                    child: IgnorePointer(child: ColoredBox(color: colors.live)),
                  ),
              ],
            ),
          ),
        );

        return DecoratedBox(
          decoration: BoxDecoration(border: Border(top: separator)),
          child: Column(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(border: Border(bottom: separator)),
                child: header,
              ),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    channels,
                    Expanded(child: body),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Mise en page transmise aux [VEpgRow] d'une [VEpgGrid].
class _EpgLayout extends InheritedWidget {
  const _EpgLayout({
    required this.start,
    required this.end,
    required this.pixelsPerMinute,
    required super.child,
  });

  final DateTime start;
  final DateTime end;
  final double pixelsPerMinute;

  static _EpgLayout of(BuildContext context) {
    final layout = context.dependOnInheritedWidgetOfExactType<_EpgLayout>();
    assert(layout != null, 'VEpgRow hors d\'une VEpgGrid');
    return layout!;
  }

  @override
  bool updateShouldNotify(_EpgLayout old) =>
      old.start != start ||
      old.end != end ||
      old.pixelsPerMinute != pixelsPerMinute;
}

/// Tête de ligne du guide (`.v-epg__channel`) : logo, et nom sur PC.
class VEpgChannel extends StatelessWidget {
  const VEpgChannel({super.key, required this.logo, required this.name});

  /// En général un `VChannelLogo` de petite taille.
  final Widget logo;
  final String name;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final formFactor = FormFactor.of(context);
    final tv = formFactor == FormFactor.tv;
    if (formFactor == FormFactor.mobile) {
      return Semantics(
        label: name,
        child: Align(alignment: AlignmentDirectional.centerStart, child: logo),
      );
    }
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        end: VerreMetrics.epgChannelPaddingEnd,
      ),
      child: Row(
        children: [
          logo,
          SizedBox(
            width: tv
                ? VerreMetrics.epgChannelGapTv
                : VerreMetrics.epgChannelGap,
          ),
          Expanded(
            child: Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: verre.text.headline.copyWith(
                fontSize: tv
                    ? VerreMetrics.epgChannelFontSizeTv
                    : VerreMetrics.epgChannelFontSize,
                fontWeight: FontWeight.w600,
                color: verre.colors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Programmes d'une ligne de [VEpgGrid] (`.v-epg__row`), placés selon leurs
/// horaires. Sans programme : une cellule [emptyLabel] sur toute la ligne
/// (« Aucune information de programme »).
class VEpgRow extends StatelessWidget {
  const VEpgRow({super.key, required this.cells, required this.emptyLabel});

  final List<VEpgCell> cells;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final layout = _EpgLayout.of(context);
    final tv = FormFactor.of(context) == FormFactor.tv;
    final padding = EdgeInsets.symmetric(
      vertical: tv
          ? VerreMetrics.epgRowPaddingYTv
          : VerreMetrics.epgRowPaddingY,
    );
    final gap = tv ? VerreMetrics.epgCellGapTv : VerreMetrics.epgCellGap;
    if (cells.isEmpty) {
      return Padding(
        padding: padding,
        child: _EpgCellBox(
          state: VEpgCellState.past,
          selected: false,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: _CellText(emptyLabel, time: true, past: true),
          ),
        ),
      );
    }
    double x(DateTime time) {
      final clamped = time.isBefore(layout.start)
          ? layout.start
          : time.isAfter(layout.end)
          ? layout.end
          : time;
      return clamped.difference(layout.start).inSeconds /
          60 *
          layout.pixelsPerMinute;
    }

    return Padding(
      padding: padding,
      child: Stack(
        children: [
          for (final cell in cells)
            if (x(cell.end) - x(cell.start) > gap)
              Positioned(
                left: x(cell.start),
                width: x(cell.end) - x(cell.start) - gap,
                top: 0,
                bottom: 0,
                child: _EpgCellView(cell: cell),
              ),
        ],
      ),
    );
  }
}

class _EpgCellView extends StatelessWidget {
  const _EpgCellView({required this.cell});

  final VEpgCell cell;

  @override
  Widget build(BuildContext context) {
    final tv = FormFactor.of(context) == FormFactor.tv;
    final radius = BorderRadius.circular(
      tv ? VerreMetrics.epgCellRadiusTv : VerreMetrics.epgCellRadius,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < VerreMetrics.epgCellCompactWidth;
        final focusable = VFocusable(
          onPressed: cell.onPressed,
          onDoublePressed: cell.onDoublePressed,
          onSubmitted: cell.onSubmitted,
          focusNode: cell.focusNode,
          borderRadius: radius,
          // TV : agrandie au focus (`.v-tv .v-epg__cell.is-focused`).
          focusScale: tv ? VerreMetrics.epgCellFocusScaleTv : 1,
          selected: cell.selected,
          semanticLabel: cell.semanticLabel ?? cell.title,
          builder: (context, state) {
            // TV : seul le focus passe en blanc inversé ; la cellule
            // choisie mais non focalisée prend le voile à 20 % (fiche
            // Focus TV).
            final selected = state.tv
                ? state.highlighted
                : cell.selected || state.highlighted;
            final veiled = state.tv && cell.selected && !state.highlighted;
            final past = cell.state == VEpgCellState.past;
            return _EpgCellBox(
              state: cell.state,
              selected: selected,
              veiled: veiled,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _CellText(cell.title, past: past, selected: selected),
                  const SizedBox(height: VerreMetrics.epgCellTextGap),
                  _CellText(
                    compact ? cell.compactTime ?? cell.time : cell.time,
                    time: true,
                    past: past,
                    selected: selected,
                  ),
                ],
              ),
            );
          },
        );
        final onFocused = cell.onFocused;
        if (onFocused == null) return focusable;
        return Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onFocusChange: (focused) {
            if (focused) onFocused();
          },
          child: focusable,
        );
      },
    );
  }
}

class _EpgCellBox extends StatelessWidget {
  const _EpgCellBox({
    required this.state,
    required this.selected,
    required this.child,
    this.veiled = false,
  });

  final VEpgCellState state;
  final bool selected;

  /// Choisie mais non focalisée, sur TV : voile blanc à 20 %.
  final bool veiled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final formFactor = FormFactor.of(context);
    final mobile = formFactor == FormFactor.mobile;
    final tv = formFactor == FormFactor.tv;
    final radius = BorderRadius.circular(
      tv ? VerreMetrics.epgCellRadiusTv : VerreMetrics.epgCellRadius,
    );
    final background = selected
        ? colors.inverseBg
        : veiled
        ? colors.onMedia.withValues(alpha: VerreMetrics.tvSelectedVeilOpacity)
        : switch (state) {
            VEpgCellState.past => null,
            VEpgCellState.now => colors.surface2,
            VEpgCellState.upcoming => colors.surface1,
          };
    final padding = tv
        ? VerreMetrics.epgCellPaddingTv
        : mobile
        ? VerreMetrics.epgCellPaddingMobile
        : VerreMetrics.epgCellPaddingDesktop;
    // Marge verticale prise sur la hauteur libre : le texte reste centré
    // et ne déborde pas d'une ligne plus basse (TV-06, six chaînes).
    return Container(
      clipBehavior: Clip.antiAlias,
      alignment: AlignmentDirectional.centerStart,
      padding: padding.copyWith(top: 0, bottom: 0),
      decoration: BoxDecoration(
        color: background,
        borderRadius: radius,
        boxShadow: selected ? verre.shadows.focus : null,
      ),
      // Filet des programmes passés par-dessus : en décoration, il
      // s'ajouterait au padding et ferait déborder le texte.
      foregroundDecoration: state == VEpgCellState.past && !selected && !veiled
          ? BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: colors.separator,
                width: VerreMetrics.separatorWidth,
              ),
            )
          : null,
      child: child,
    );
  }
}

class _CellText extends StatelessWidget {
  const _CellText(
    this.text, {
    this.time = false,
    this.past = false,
    this.selected = false,
  });

  final String text;
  final bool time;
  final bool past;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final tv = FormFactor.of(context) == FormFactor.tv;
    final color = selected
        ? colors.inverseText.withValues(
            alpha: time ? VerreMetrics.epgSelectedTimeOpacity : 1,
          )
        : past
        ? colors.textTertiary
        : time
        ? colors.textSecondary
        : colors.textPrimary;
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      softWrap: false,
      style: time
          ? verre.text.caption.tabular.copyWith(
              fontSize: tv
                  ? VerreMetrics.epgCellTimeFontSizeTv
                  : VerreMetrics.epgCellTimeFontSize,
              height: tv
                  ? VerreMetrics.epgCellTimeLineHeightTv
                  : VerreMetrics.epgCellTimeLineHeight,
              color: color,
            )
          : verre.text.callout.copyWith(
              fontSize: tv
                  ? VerreMetrics.epgCellTitleFontSizeTv
                  : VerreMetrics.epgCellTitleFontSize,
              height: tv
                  ? VerreMetrics.epgCellTitleLineHeightTv
                  : VerreMetrics.epgCellTitleLineHeight,
              fontWeight: FontWeight.w600,
              color: color,
            ),
    );
  }
}

/// Panneau du programme choisi sous la grille (PC-06) : verre, logo,
/// chaîne et horaires, titre, description sur une ligne, puis [action]
/// (« Regarder »).
class VEpgDetails extends StatelessWidget {
  const VEpgDetails({
    super.key,
    required this.logo,
    required this.kicker,
    required this.title,
    this.description,
    this.action,
  });

  final Widget logo;

  /// « Découverte HD · 20:50 – 21:45 · Documentaire ».
  final String kicker;
  final String title;
  final String? description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final muted = verre.text.footnote.copyWith(color: colors.textSecondary);
    final description = this.description;
    return VGlass(
      borderRadius: BorderRadius.circular(verre.radius.xl),
      blur: verre.effects.blurBar,
      child: Padding(
        padding: VerreMetrics.epgDetailsPadding,
        child: Row(
          children: [
            logo,
            const SizedBox(width: VerreMetrics.epgDetailsGap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    kicker,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                  SizedBox(height: verre.space.s1),
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: verre.text.headline,
                    ),
                  ),
                  if (description != null) ...[
                    SizedBox(height: verre.space.s1),
                    Text(
                      description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: muted,
                    ),
                  ],
                ],
              ),
            ),
            if (action != null) ...[
              const SizedBox(width: VerreMetrics.epgDetailsGap),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
