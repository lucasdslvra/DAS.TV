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
    this.status,
    this.caption,
    this.previous,
    this.next,
    this.panel,
    this.notice,
    this.center,
  });

  final bool visible;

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

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final desktop = FormFactor.of(context) != FormFactor.mobile;
    final base = desktop
        ? VerreMetrics.playerInsetsDesktop
        : VerreMetrics.playerInsetsMobile;
    final safe = MediaQuery.paddingOf(context);
    final insets = EdgeInsets.fromLTRB(
      math.max(base.left, safe.left),
      math.max(base.top, safe.top),
      math.max(base.right, safe.right),
      math.max(base.bottom, safe.bottom),
    );

    Widget fade(Widget child) => IgnorePointer(
      ignoring: !visible,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: VerreMetrics.playerControlsFade,
        child: child,
      ),
    );

    final zaps = [?previous, ?next];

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
            if (center != null) Center(child: center),
            Positioned(
              top: insets.top,
              left: insets.left,
              right: insets.right,
              child: fade(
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
                left: insets.left + VerreMetrics.iconButtonSizeLg,
                right: insets.right + VerreMetrics.iconButtonSizeLg,
                child: Center(child: notice),
              ),
            Positioned(
              left: insets.left,
              right: insets.right,
              bottom: insets.bottom,
              child: fade(
                FocusTraversalGroup(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(child: _transport(context, desktop)),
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
            if (panel != null)
              Positioned(
                top: insets.top + VerreMetrics.playerPanelTop,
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

  Widget _transport(BuildContext context, bool desktop) {
    final verre = context.verre;
    final colors = verre.colors;
    final secondary = colors.onMedia.withValues(
      alpha: VerreMetrics.onMediaSecondaryOpacity,
    );
    final titleSize = desktop
        ? VerreMetrics.transportTitleFontSizeDesktop
        : VerreMetrics.transportTitleFontSize;
    final controls = [...transportActions, ?primaryAction];

    return VGlass(
      borderRadius: BorderRadius.circular(verre.radius.xl),
      blur: verre.effects.blurBar,
      saturation: VerreMetrics.barSaturation,
      child: Padding(
        padding: desktop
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
                            fontSize: VerreMetrics.transportKickerFontSize,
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
                            height: desktop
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
              const SizedBox(height: VerreMetrics.transportGap),
              DefaultTextStyle.merge(
                style: verre.text.caption.tabular.copyWith(
                  fontWeight: VerreMetrics.transportKickerWeight,
                  color: secondary,
                ),
                child: status!,
              ),
            ],
            if (caption != null) ...[
              const SizedBox(height: VerreMetrics.transportGap),
              Text(
                caption!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: verre.text.caption.copyWith(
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
    return Semantics(
      label: semanticLabel,
      child: Row(
        children: [
          ExcludeSemantics(
            excluding: semanticLabel != null,
            child: Text(start),
          ),
          const SizedBox(width: VerreMetrics.scrubberGap),
          Expanded(
            child: ClipRRect(
              borderRadius: radius,
              child: SizedBox(
                height: VerreMetrics.scrubberTrackHeight,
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
          const SizedBox(width: VerreMetrics.scrubberGap),
          ExcludeSemantics(excluding: semanticLabel != null, child: Text(end)),
          if (trailing != null) ...[
            const SizedBox(width: VerreMetrics.scrubberGap),
            trailing!,
          ],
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
