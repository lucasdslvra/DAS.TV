import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import '../tokens/verre_tokens.g.dart';
import 'v_badge.dart';
import 'v_focusable.dart';

/// Taille d'une affiche (fiche Poster).
enum VPosterSize {
  /// 160 px (PC), 220 px (TV).
  regular,

  /// `--sm` : 120 px, rangées et grille mobiles.
  small,
}

/// Signe que l'utilisateur s'intéresse à une affiche, avant de l'ouvrir.
enum VPosterIntent {
  /// Pointeur au-dessus (PC).
  hover,

  /// Focus clavier ou télécommande.
  focus,

  /// Doigt ou bouton posé, sans glisser : l'ouverture est imminente.
  press,
}

/// Affiche 2:3 de film ou de série (fiche Poster, US06).
///
/// L'image se charge à l'affichage (RG11) ; en attendant, ou si elle
/// manque, le titre est écrit en bas sur un fond sombre. [progress] pose la
/// barre de reprise en bas, [badge] un badge en haut à droite (NOUVEAU).
///
/// [fluid] : la largeur suit la colonne de la grille (`--fluid`) ; sinon
/// 160 px (120 px en [VPosterSize.small], 220 px sur TV). Au focus,
/// l'affiche grandit et se soulève (`focus-scale`, `shadow-focus`). Sur
/// TV (`.v-tv .v-poster`), tailles agrandies et liseré blanc de 4 px au
/// focus.
///
/// [caption] et [subtitle] ajoutent la légende sous l'affiche
/// (`.v-poster-caption` : titre, puis « 2024 · 1 h 52 »).
class VPoster extends StatelessWidget {
  const VPoster({
    super.key,
    required this.title,
    required this.onPressed,
    this.image,
    this.size = VPosterSize.regular,
    this.fluid = false,
    this.progress,
    this.badge,
    this.caption = false,
    this.subtitle,
    this.semanticLabel,
    this.onIntent,
  });

  final String title;
  final VoidCallback? onPressed;

  /// Affiche, chargée à l'affichage.
  final ImageProvider? image;
  final VPosterSize size;
  final bool fluid;

  /// Reprise, de 0 à 1 ; `null` : pas de barre.
  final double? progress;

  /// Texte du badge du coin (« Nouveau ») ; `null` : pas de badge.
  final String? badge;

  /// Légende sous l'affiche : [title], puis [subtitle].
  final bool caption;
  final String? subtitle;

  /// Annoncé à la place du titre (titre, année, « nouveau »).
  final String? semanticLabel;

  /// Survol, focus ou appui : de quoi précharger ce que l'ouverture
  /// affichera.
  final ValueChanged<VPosterIntent>? onIntent;

  /// Largeur d'une affiche non fluide selon le format.
  static double widthOf(BuildContext context, VPosterSize size) {
    final tv = FormFactor.of(context).posterWidth;
    if (size == VPosterSize.small) return VerreMetrics.posterWidthSm;
    return tv ?? VerreMetrics.posterWidth;
  }

  /// Hauteur de la légende ([caption]) : titre, puis sous-titre si
  /// [withSubtitle], au texte agrandi courant. Les grilles s'en servent pour
  /// la hauteur de leurs cases.
  static double captionExtent(
    BuildContext context, {
    bool withSubtitle = true,
  }) {
    final text = context.verre.text;
    final scaler = MediaQuery.textScalerOf(context);
    final tv = FormFactor.of(context) == FormFactor.tv;
    double line(TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: 'Ag', style: style),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        strutStyle: captionStrut(style),
        maxLines: 1,
      )..layout();
      final height = painter.height;
      painter.dispose();
      return height;
    }

    var extent =
        VerreMetrics.posterCaptionTop +
        line(text.callout.copyWith(fontSize: _captionFontSize(tv)));
    if (withSubtitle) {
      extent +=
          VerreMetrics.posterCaptionGap +
          line(text.footnote.copyWith(fontSize: _subtitleFontSize(tv)));
    }
    return extent;
  }

  /// Hauteur de ligne imposée à la légende : un titre dans une autre
  /// écriture (coréen, arabe…) est dessiné par une police de secours plus
  /// haute qu'Inter et ne doit pas agrandir la case.
  @visibleForTesting
  static StrutStyle captionStrut(TextStyle style) =>
      StrutStyle.fromTextStyle(style, forceStrutHeight: true);

  static double _captionFontSize(bool tv) => tv
      ? VerreMetrics.posterCaptionFontSizeTv
      : VerreMetrics.posterCaptionFontSize;

  static double _subtitleFontSize(bool tv) => tv
      ? VerreMetrics.posterCaptionSecondaryFontSizeTv
      : VerreMetrics.posterCaptionSubFontSize;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final small = size == VPosterSize.small;
    final tv = FormFactor.of(context) == FormFactor.tv;
    final titleStyle = verre.text.callout.copyWith(
      fontSize: _captionFontSize(tv),
    );
    final subtitleStyle = verre.text.footnote.copyWith(
      fontSize: _subtitleFontSize(tv),
    );
    final radius = BorderRadius.circular(
      small
          ? VerreMetrics.posterRadiusSm
          : tv
          ? VerreMetrics.posterRadiusTv
          : verre.radius.md,
    );
    final label =
        semanticLabel ??
        [title, ?subtitle, ?badge].where((part) => part.isNotEmpty).join(', ');

    Widget art(BuildContext context, VFocusState state) => AnimatedContainer(
      duration: verre.effects.durationFocus,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: state.highlighted ? verre.shadows.focus : null,
      ),
      foregroundDecoration: tv && state.highlighted
          ? BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: VerreMetrics.tvFocusRingColor,
                width: VerreMetrics.tvFocusRingWidth,
                strokeAlign: BorderSide.strokeAlignOutside,
              ),
            )
          : null,
      child: ClipRRect(
        borderRadius: radius,
        child: AspectRatio(
          aspectRatio: VerreMetrics.posterAspectRatio,
          child: LayoutBuilder(
            builder: (context, constraints) => _PosterArt(
              title: title,
              image: image,
              small: small,
              tv: tv && !small,
              width: constraints.maxWidth,
              progress: progress,
              badge: badge,
            ),
          ),
        ),
      ),
    );

    final Widget body = caption
        ? VFocusable(
            onPressed: onPressed,
            borderRadius: radius,
            semanticLabel: label,
            showShadow: false,
            builder: (context, state) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                art(context, state),
                const SizedBox(height: VerreMetrics.posterCaptionTop),
                ExcludeSemantics(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    strutStyle: captionStrut(titleStyle),
                    style: titleStyle.copyWith(color: colors.textPrimary),
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: VerreMetrics.posterCaptionGap),
                  ExcludeSemantics(
                    child: Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      strutStyle: captionStrut(subtitleStyle),
                      style: subtitleStyle.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          )
        : VFocusable(
            onPressed: onPressed,
            borderRadius: radius,
            semanticLabel: label,
            showShadow: false,
            builder: art,
          );
    final watched = onIntent == null
        ? body
        : _IntentWatcher(onIntent: onIntent!, child: body);
    if (fluid) return watched;
    return SizedBox(width: widthOf(context, size), child: watched);
  }
}

/// Signale [VPosterIntent] : survol, focus, et appui sans glissement
/// (après [kPressTimeout], ou au relâcher pour un tap bref). Un défilement
/// au doigt ne compte pas.
class _IntentWatcher extends StatefulWidget {
  const _IntentWatcher({required this.onIntent, required this.child});

  final ValueChanged<VPosterIntent> onIntent;
  final Widget child;

  @override
  State<_IntentWatcher> createState() => _IntentWatcherState();
}

class _IntentWatcherState extends State<_IntentWatcher> {
  Timer? _press;
  Offset? _down;

  void _cancel() {
    _press?.cancel();
    _press = null;
    _down = null;
  }

  void _fire() {
    if (_down == null) return;
    _cancel();
    widget.onIntent(VPosterIntent.press);
  }

  @override
  void dispose() {
    _press?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onFocusChange: (focused) {
      if (focused) widget.onIntent(VPosterIntent.focus);
    },
    child: MouseRegion(
      onEnter: (_) => widget.onIntent(VPosterIntent.hover),
      child: Listener(
        onPointerDown: (event) {
          _cancel();
          _down = event.position;
          _press = Timer(kPressTimeout, _fire);
        },
        onPointerMove: (event) {
          final down = _down;
          if (down != null && (event.position - down).distance > kTouchSlop) {
            _cancel();
          }
        },
        onPointerUp: (_) => _fire(),
        onPointerCancel: (_) => _cancel(),
        child: widget.child,
      ),
    ),
  );
}

/// Image de l'affiche, ou titre sur fond sombre en attendant.
class _PosterArt extends StatelessWidget {
  const _PosterArt({
    required this.title,
    required this.image,
    required this.small,
    required this.tv,
    required this.width,
    required this.progress,
    required this.badge,
  });

  final String title;
  final ImageProvider? image;
  final bool small;

  /// Tailles TV (`.v-tv .v-poster`).
  final bool tv;
  final double width;
  final double? progress;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final fontSize = small
        ? VerreMetrics.posterTitleFontSizeSm
        : tv
        ? VerreMetrics.posterTitleFontSizeTv
        : VerreMetrics.posterTitleFontSize;
    // Titre `on-media` : le fond reste sombre quel que soit le thème.
    final placeholder = ColoredBox(
      color: VerreColors.dark.surface2,
      child: Padding(
        padding: small
            ? VerreMetrics.posterPaddingSm
            : tv
            ? VerreMetrics.posterPaddingTv
            : VerreMetrics.posterPadding,
        child: Align(
          alignment: AlignmentDirectional.bottomStart,
          child: ExcludeSemantics(
            child: Text(
              title,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: verre.text.headline.copyWith(
                fontSize: fontSize,
                height: VerreMetrics.posterTitleLineHeight,
                fontWeight: VerreMetrics.posterTitleWeight,
                letterSpacing:
                    fontSize * VerreMetrics.posterTitleLetterSpacingEm,
                color: colors.onMedia,
              ),
            ),
          ),
        ),
      ),
    );
    final image = this.image;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final progress = this.progress;
    return Stack(
      fit: StackFit.expand,
      children: [
        placeholder,
        if (image != null && width.isFinite && width > 0)
          Image(
            // Décodée à la taille affichée : une grille de milliers
            // d'affiches reste légère en mémoire.
            image: ResizeImage(
              image,
              width: (width * ratio).round(),
              policy: ResizeImagePolicy.fit,
            ),
            fit: BoxFit.cover,
            gaplessPlayback: true,
            frameBuilder: (context, child, frame, synchronous) =>
                AnimatedOpacity(
                  opacity: frame == null ? 0 : 1,
                  duration: verre.effects.durationFocus,
                  child: child,
                ),
            errorBuilder: (context, error, stackTrace) =>
                const SizedBox.shrink(),
          ),
        if (progress != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: VerreMetrics.posterBarHeight,
            child: ColoredBox(
              color: colors.mediaTrack,
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: progress.clamp(0.0, 1.0),
                child: ColoredBox(color: colors.onMedia),
              ),
            ),
          ),
        if (badge != null)
          PositionedDirectional(
            top: VerreMetrics.posterBadgeInset,
            end: VerreMetrics.posterBadgeInset,
            child: ExcludeSemantics(child: VBadge(label: badge!)),
          ),
      ],
    );
  }
}
