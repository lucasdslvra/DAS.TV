import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'src/v_glass.dart';
import 'v_focusable.dart';
import 'v_icon.dart';

/// Chaîne voisine proposée par un bouton de zapping (`.v-zap__btn`).
@immutable
class VZapTarget {
  const VZapTarget({
    required this.label,
    required this.name,
    required this.onPressed,
  });

  /// « Chaîne précédente », éventuellement suivi du raccourci (« · ↑ »).
  final String label;

  /// Nom de la chaîne visée.
  final String name;
  final VoidCallback onPressed;
}

/// Couche de commandes posée sur la vidéo (fiche Commandes du lecteur) :
/// voile, barre du haut, transport en verre et boutons de zapping.
///
/// Le masquage après 4 s sans interaction appartient à l'écran, qui passe
/// [visible] : les commandes s'effacent en fondu et ne captent plus les
/// gestes. [notice] (toast de reconnexion) et [center] (attente, erreur)
/// restent visibles. Marges des maquettes MO-11 et PC-11 selon le
/// [FormFactor], jamais sous les zones système.
class VPlayerControls extends StatelessWidget {
  const VPlayerControls({
    super.key,
    required this.visible,
    required this.title,
    this.kicker,
    this.logo,
    this.leading,
    this.topActions = const [],
    this.primaryAction,
    this.transportActions = const [],
    this.trailingTransportActions = const [],
    this.status,
    this.caption,
    this.previous,
    this.next,
    this.panel,
    this.notice,
    this.center,
    this.centerControls,
    this.minimal = false,
    this.transportStart,
  });

  final bool visible;

  /// Bandeau minimal (zapping TV, TV-11) : le transport seul, sans boutons,
  /// barre du haut, zapping ni panneau.
  final bool minimal;

  /// Bord gauche du transport, à la place de la marge (liste des chaînes
  /// ouverte à gauche, TV-11).
  final double? transportStart;

  /// Titre du transport : programme, ou nom de la chaîne sans guide.
  final String title;

  /// Ligne au-dessus du titre (`__kicker`).
  final String? kicker;

  /// En général un `VChannelLogo` clair.
  final Widget? logo;

  /// Bouton du haut à gauche : fermer le lecteur.
  final Widget? leading;

  /// Boutons du haut à droite.
  final List<Widget> topActions;

  /// Bouton principal du transport : Pause (`VIconButtonVariant.primary`).
  final Widget? primaryAction;

  /// Boutons du transport, avant le bouton principal.
  final List<Widget> transportActions;

  /// Boutons du transport, après le bouton principal (+10 s en VOD, PC-12).
  final List<Widget> trailingTransportActions;

  /// Ligne sous le titre : barre de temps ([VLiveScrubber]), badge EN
  /// DIRECT.
  final Widget? status;

  /// Dernière ligne du transport (`.v-caption`) : « Ensuite 21:45 · … ».
  final String? caption;

  final VZapTarget? previous;
  final VZapTarget? next;

  /// Panneau d'options, sous les boutons du haut à droite.
  final Widget? panel;

  /// Message en haut au centre (toast), toujours visible.
  final Widget? notice;

  /// Contenu centré sur la vidéo (attente, erreur), toujours visible.
  final Widget? center;

  /// Commandes centrées sur la vidéo, masquées avec les autres (−10 s,
  /// Pause, +10 s du lecteur VOD mobile, MO-12). [center] passe devant.
  final Widget? centerControls;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final formFactor = FormFactor.of(context);
    final desktop = formFactor != FormFactor.mobile;
    final tv = formFactor == FormFactor.tv;
    // TV : marges de sécurité de la charte (`space-tv` × 54 px).
    final base = tv
        ? EdgeInsets.symmetric(
            horizontal: verre.space.tv,
            vertical: VerreMetrics.tvSafeVertical,
          )
        : desktop
        ? VerreMetrics.playerInsetsDesktop
        : VerreMetrics.playerInsetsMobile;
    // Bouton icône du haut : 68 px sur TV (`.v-tv .v-icon-btn`).
    final topButton = tv
        ? VerreMetrics.iconButtonSizeTv
        : VerreMetrics.iconButtonSizeLg;
    final safe = MediaQuery.paddingOf(context);
    final insets = EdgeInsets.fromLTRB(
      math.max(base.left, safe.left),
      math.max(base.top, safe.top),
      math.max(base.right, safe.right),
      math.max(base.bottom, safe.bottom),
    );

    // TV : des commandes masquées ne doivent pas prendre le focus de la
    // croix (T10).
    Widget fade(Widget child) => ExcludeFocus(
      excluding: tv && !visible,
      child: IgnorePointer(
        ignoring: !visible,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: VerreMetrics.playerControlsFade,
          child: child,
        ),
      ),
    );
    Widget full(Widget child) => fade(
      ExcludeFocus(
        excluding: minimal,
        child: Offstage(offstage: minimal, child: child),
      ),
    );

    final zaps = minimal ? const <VZapTarget>[] : [?previous, ?next];

    return DefaultTextStyle.merge(
      style: TextStyle(color: colors.onMedia),
      child: IconTheme.merge(
        data: IconThemeData(color: colors.onMedia),
        child: Stack(
          fit: StackFit.expand,
          children: [
            fade(
              const DecoratedBox(
                decoration: BoxDecoration(gradient: VerreMetrics.playerShade),
              ),
            ),
            if (center != null)
              Center(child: center)
            else if (centerControls != null)
              Center(child: fade(FocusTraversalGroup(child: centerControls!))),
            Positioned(
              top: insets.top,
              left: insets.left,
              right: insets.right,
              child: full(
                FocusTraversalGroup(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ?leading,
                      const Spacer(),
                      for (final (index, action) in topActions.indexed) ...[
                        if (index > 0)
                          const SizedBox(width: VerreMetrics.playerTopGap),
                        action,
                      ],
                    ],
                  ),
                ),
              ),
            ),
            if (notice != null)
              Positioned(
                top: insets.top,
                left: insets.left + topButton,
                right: insets.right + topButton,
                child: Center(child: notice),
              ),
            Positioned(
              left: transportStart ?? insets.left,
              right: insets.right,
              bottom: insets.bottom,
              child: fade(
                FocusTraversalGroup(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(child: _transport(context, desktop, tv)),
                      if (zaps.isNotEmpty) ...[
                        const SizedBox(width: VerreMetrics.playerBottomGap),
                        SizedBox(
                          width: desktop
                              ? VerreMetrics.zapWidthDesktop
                              : VerreMetrics.zapWidthMobile,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (previous != null)
                                _ZapButton(target: previous!, icon: VIcons.up),
                              if (previous != null && next != null)
                                const SizedBox(height: VerreMetrics.zapGap),
                              if (next != null)
                                _ZapButton(target: next!, icon: VIcons.down),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            if (panel != null && !minimal)
              Positioned(
                top:
                    insets.top +
                    (tv
                        ? topButton + VerreMetrics.playerTopGap
                        : VerreMetrics.playerPanelTop),
                right: insets.right,
                bottom: insets.bottom,
                child: fade(
                  Align(
                    alignment: Alignment.topRight,
                    child: SingleChildScrollView(child: panel),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Transport (`.v-transport`) ; agrandi sur TV (`.v-tv .v-transport`).
  Widget _transport(BuildContext context, bool desktop, bool tv) {
    final verre = context.verre;
    final colors = verre.colors;
    final secondary = colors.onMedia.withValues(
      alpha: VerreMetrics.onMediaSecondaryOpacity,
    );
    final titleSize = tv
        ? VerreMetrics.transportTitleFontSizeTv
        : desktop
        ? VerreMetrics.transportTitleFontSizeDesktop
        : VerreMetrics.transportTitleFontSize;
    final gap = tv ? VerreMetrics.transportGapTv : VerreMetrics.transportGap;
    // Textes secondaires : 22 px sur TV (`__kicker`, `.v-scrubber`).
    final smallSize = tv ? VerreMetrics.transportKickerFontSizeTv : null;
    final controls = minimal
        ? const <Widget>[]
        : [...transportActions, ?primaryAction, ...trailingTransportActions];

    return VGlass(
      borderRadius: BorderRadius.circular(
        tv ? VerreMetrics.transportRadiusTv : verre.radius.xl,
      ),
      blur: verre.effects.blurBar,
      saturation: VerreMetrics.barSaturation,
      child: Padding(
        padding: tv
            ? VerreMetrics.transportPaddingTv
            : desktop
            ? VerreMetrics.transportPaddingDesktop
            : VerreMetrics.transportPaddingMobile,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (logo != null) ...[
                  logo!,
                  const SizedBox(width: VerreMetrics.transportHeadGap),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (kicker != null)
                        Text(
                          kicker!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: verre.text.caption.copyWith(
                            fontSize:
                                smallSize ??
                                VerreMetrics.transportKickerFontSize,
                            fontWeight: VerreMetrics.transportKickerWeight,
                            color: secondary,
                          ),
                        ),
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: verre.text.headline.copyWith(
                            fontSize: titleSize,
                            height: tv
                                ? VerreMetrics.transportTitleLineHeightTv
                                : desktop
                                ? VerreMetrics.transportTitleLineHeightDesktop
                                : VerreMetrics.transportTitleLineHeight,
                            fontWeight: VerreMetrics.transportTitleWeight,
                            letterSpacing:
                                titleSize *
                                VerreMetrics.transportTitleLetterSpacingEm,
                            color: colors.onMedia,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                for (final control in controls) ...[
                  const SizedBox(width: VerreMetrics.transportControlsGap),
                  control,
                ],
              ],
            ),
            if (status != null) ...[
              SizedBox(height: gap),
              DefaultTextStyle.merge(
                style: verre.text.caption.tabular.copyWith(
                  fontSize: tv ? VerreMetrics.scrubberFontSizeTv : null,
                  fontWeight: VerreMetrics.transportKickerWeight,
                  color: secondary,
                ),
                child: status!,
              ),
            ],
            if (caption != null) ...[
              SizedBox(height: gap),
              Text(
                caption!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: verre.text.caption.copyWith(
                  fontSize: smallSize,
                  color: colors.onMedia.withValues(
                    alpha: VerreMetrics.onMediaTertiaryOpacity,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Barre de temps du direct (`.v-scrubber`, PC-11 et MO-11) : heure de
/// début, piste remplie selon l'avancement du programme, heure de fin, puis
/// [trailing] (badge EN DIRECT). Se pose dans [VPlayerControls.status].
class VLiveScrubber extends StatelessWidget {
  const VLiveScrubber({
    super.key,
    required this.start,
    required this.end,
    required this.progress,
    this.trailing,
    this.semanticLabel,
  });

  final String start;
  final String end;

  /// De 0 à 1.
  final double progress;
  final Widget? trailing;

  /// Lu à la place des heures (« 20:50 à 21:45, 38 % »).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final radius = BorderRadius.circular(verre.radius.full);
    final value = progress.clamp(0.0, 1.0);
    final tv = FormFactor.of(context) == FormFactor.tv;
    final gap = tv ? VerreMetrics.scrubberGapTv : VerreMetrics.scrubberGap;
    return Semantics(
      label: semanticLabel,
      child: Row(
        children: [
          ExcludeSemantics(
            excluding: semanticLabel != null,
            child: Text(start),
          ),
          SizedBox(width: gap),
          Expanded(
            child: ClipRRect(
              borderRadius: radius,
              child: SizedBox(
                height: tv
                    ? VerreMetrics.scrubberTrackHeightTv
                    : VerreMetrics.scrubberTrackHeight,
                child: ColoredBox(
                  color: colors.onMedia.withValues(
                    alpha: VerreMetrics.scrubberTrackOpacity,
                  ),
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: value,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.onMedia,
                        borderRadius: radius,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: gap),
          ExcludeSemantics(excluding: semanticLabel != null, child: Text(end)),
          if (trailing != null) ...[SizedBox(width: gap), trailing!],
        ],
      ),
    );
  }
}

/// Barre de progression d'un contenu à la demande (`.v-scrubber`, PC-12 et
/// MO-12) : temps écoulé, piste avec la mémoire tampon, la part lue et le
/// curseur, puis temps restant.
///
/// Un tap ou un glisser sur la piste déplace le curseur : [onChanged] suit
/// le geste (pour mettre à jour le temps affiché), [onChangeEnd] donne la
/// position choisie. Aux lecteurs d'écran, la barre est un curseur réglable
/// ([onIncrease], [onDecrease] : ±10 s).
class VVodScrubber extends StatefulWidget {
  const VVodScrubber({
    super.key,
    required this.position,
    required this.duration,
    required this.elapsedLabel,
    required this.remainingLabel,
    this.buffered = Duration.zero,
    this.onChanged,
    this.onChangeEnd,
    this.onIncrease,
    this.onDecrease,
    this.semanticLabel,
    this.semanticValue,
    this.semanticIncreasedValue,
    this.semanticDecreasedValue,
  });

  final Duration position;

  /// Durée du contenu ; nulle tant qu'elle est inconnue (curseur au début,
  /// pas de déplacement).
  final Duration duration;

  /// Fin de la mémoire tampon.
  final Duration buffered;

  /// « 42:10 », « −1:01:50 ».
  final String elapsedLabel;
  final String remainingLabel;

  final ValueChanged<Duration>? onChanged;
  final ValueChanged<Duration>? onChangeEnd;
  final VoidCallback? onIncrease;
  final VoidCallback? onDecrease;

  /// « Position de lecture » et « 42:10 sur 1:44:00 ».
  final String? semanticLabel;
  final String? semanticValue;

  /// Valeurs annoncées après [onIncrease] et [onDecrease] (« 42:20 sur
  /// 1:44:00 ») : un curseur qui a une valeur les donne aussi.
  final String? semanticIncreasedValue;
  final String? semanticDecreasedValue;

  @override
  State<VVodScrubber> createState() => _VVodScrubberState();
}

class _VVodScrubberState extends State<VVodScrubber> {
  /// Part choisie pendant un geste ; `null` hors geste.
  double? _drag;

  double _fraction(Duration value) {
    final total = widget.duration.inMilliseconds;
    if (total <= 0) return 0;
    return (value.inMilliseconds / total).clamp(0.0, 1.0);
  }

  Duration _at(double fraction) => Duration(
    milliseconds: (widget.duration.inMilliseconds * fraction).round(),
  );

  bool get _enabled =>
      widget.duration > Duration.zero &&
      (widget.onChanged != null || widget.onChangeEnd != null);

  void _update(double dx, double width) {
    if (!_enabled || width <= 0) return;
    final fraction = (dx / width).clamp(0.0, 1.0);
    setState(() => _drag = fraction);
    widget.onChanged?.call(_at(fraction));
  }

  void _end() {
    final fraction = _drag;
    if (fraction == null) return;
    setState(() => _drag = null);
    widget.onChangeEnd?.call(_at(fraction));
  }

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final radius = BorderRadius.circular(verre.radius.full);
    final played = _drag ?? _fraction(widget.position);
    final tv = FormFactor.of(context) == FormFactor.tv;
    final gap = tv ? VerreMetrics.scrubberGapTv : VerreMetrics.scrubberGap;
    final track = tv
        ? VerreMetrics.scrubberTrackHeightTv
        : VerreMetrics.scrubberTrackHeight;
    final knob = tv
        ? VerreMetrics.scrubberKnobSizeTv
        : VerreMetrics.scrubberKnobSize;
    final buffered = math.max(played, _fraction(widget.buffered));
    return Semantics(
      slider: true,
      label: widget.semanticLabel,
      value: widget.semanticValue,
      increasedValue: widget.onIncrease == null
          ? null
          : widget.semanticIncreasedValue ?? widget.semanticValue,
      decreasedValue: widget.onDecrease == null
          ? null
          : widget.semanticDecreasedValue ?? widget.semanticValue,
      onIncrease: widget.onIncrease,
      onDecrease: widget.onDecrease,
      child: Row(
        children: [
          ExcludeSemantics(child: Text(widget.elapsedLabel)),
          SizedBox(width: gap),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (details) =>
                      _update(details.localPosition.dx, width),
                  onTapUp: (_) => _end(),
                  onTapCancel: _end,
                  onHorizontalDragStart: (details) =>
                      _update(details.localPosition.dx, width),
                  onHorizontalDragUpdate: (details) =>
                      _update(details.localPosition.dx, width),
                  onHorizontalDragEnd: (_) => _end(),
                  onHorizontalDragCancel: _end,
                  child: SizedBox(
                    height: VerreMetrics.scrubberHitHeight,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: AlignmentDirectional.centerStart,
                      children: [
                        Container(
                          height: track,
                          decoration: BoxDecoration(
                            color: colors.onMedia.withValues(
                              alpha: VerreMetrics.scrubberTrackOpacity,
                            ),
                            borderRadius: radius,
                          ),
                        ),
                        Container(
                          width: width * buffered,
                          height: track,
                          decoration: BoxDecoration(
                            color: colors.onMedia.withValues(
                              alpha: VerreMetrics.scrubberBufferOpacity,
                            ),
                            borderRadius: radius,
                          ),
                        ),
                        Container(
                          width: width * played,
                          height: track,
                          decoration: BoxDecoration(
                            color: colors.onMedia,
                            borderRadius: radius,
                          ),
                        ),
                        PositionedDirectional(
                          start: width * played - knob / 2,
                          child: Container(
                            width: knob,
                            height: knob,
                            decoration: BoxDecoration(
                              color: colors.onMedia,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: colors.scrim.withValues(
                                    alpha:
                                        VerreMetrics.scrubberKnobShadowOpacity,
                                  ),
                                  blurRadius:
                                      VerreMetrics.scrubberKnobShadowBlur,
                                  offset: const Offset(
                                    0,
                                    VerreMetrics.scrubberKnobShadowOffset,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(width: gap),
          ExcludeSemantics(child: Text(widget.remainingLabel)),
        ],
      ),
    );
  }
}

/// Bouton de zapping en verre (`.v-zap__btn`).
class _ZapButton extends StatelessWidget {
  const _ZapButton({required this.target, required this.icon});

  final VZapTarget target;
  final VIcons icon;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final radius = BorderRadius.circular(verre.radius.lg);
    return VFocusable(
      onPressed: target.onPressed,
      borderRadius: radius,
      semanticLabel: '${target.label}, ${target.name}',
      builder: (context, state) => VGlass(
        borderRadius: radius,
        blur: verre.effects.blurBar,
        child: Padding(
          padding: VerreMetrics.zapButtonPadding,
          child: Row(
            children: [
              VIcon(icon, size: VIcon.sm, color: colors.onMedia),
              const SizedBox(width: VerreMetrics.zapButtonGap),
              Expanded(
                child: ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        target.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: verre.text.caption.copyWith(
                          fontSize: VerreMetrics.zapLabelFontSize,
                          color: colors.onMedia.withValues(
                            alpha: VerreMetrics.onMediaTertiaryOpacity,
                          ),
                        ),
                      ),
                      Text(
                        target.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: verre.text.footnote.copyWith(
                          fontSize: VerreMetrics.zapNameFontSize,
                          fontWeight: VerreMetrics.zapNameWeight,
                          color: colors.onMedia,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Message posé au centre du lecteur (`center` de [VPlayerControls]) :
/// texte et action, dans un panneau en verre (`.v-panel`).
class VPlayerNotice extends StatelessWidget {
  const VPlayerNotice({super.key, required this.message, this.action});

  final String message;

  /// En général un `VButton` (« Réessayer »).
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: VerreMetrics.toastMaxWidth),
      child: VGlass(
        borderRadius: BorderRadius.circular(verre.radius.xl),
        blur: verre.effects.blurBar,
        color: colors.glassStrong,
        child: Padding(
          padding: EdgeInsets.all(verre.space.s5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                liveRegion: true,
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: verre.text.callout.copyWith(color: colors.onMedia),
                ),
              ),
              if (action != null) ...[
                SizedBox(height: verre.space.s4),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
