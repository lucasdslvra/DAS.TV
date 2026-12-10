import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/layout/form_factor.dart';
import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/theme/verre_metrics.dart';
import '../../../core/design/theme/verre_theme_data.dart';
import '../../../core/design/widgets/v_icon.dart';
import '../../../core/design/widgets/v_icon_button.dart';
import '../../../core/design/widgets/v_options_panel.dart';
import '../../../core/design/widgets/v_player_controls.dart';
import '../../../core/design/widgets/v_toast.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../vod/presentation/movie_labels.dart';
import '../../vod/presentation/vod_providers.dart';
import '../domain/player_service.dart';
import '../domain/screen_mode.dart';
import 'playback_status_view.dart';
import 'player_providers.dart';
import 'track_labels.dart';
import 'vod_player_controller.dart';

/// Lecteur des films plein écran (US06 ; maquettes PC-12 et MO-12).
///
/// Lance le film [movieId] à l'ouverture et l'arrête à la fermeture.
/// Toujours en thème sombre.
///
/// - PC : la fenêtre passe en plein écran ; Espace met en pause, ← et →
///   reculent ou avancent de 10 s, Échap ferme.
/// - Mobile : paysage forcé ; −10 s, Pause et +10 s au centre de l'image.
///
/// Barre de temps : glisser ou toucher pour se déplacer, mémoire tampon en
/// clair. Les commandes disparaissent après 4 s sans interaction pendant
/// la lecture. À la fin du film, retour à la fiche.
class VodPlayerScreen extends ConsumerStatefulWidget {
  const VodPlayerScreen({
    super.key,
    required this.movieId,
    required this.onClose,
  });

  final int movieId;

  /// Ferme la route (retour à la fiche).
  final VoidCallback onClose;

  @override
  ConsumerState<VodPlayerScreen> createState() => _VodPlayerScreenState();
}

class _VodPlayerScreenState extends ConsumerState<VodPlayerScreen> {
  late final VodPlayerController _controller;
  late final ScreenMode _screenMode;
  final FocusNode _focus = FocusNode(debugLabel: 'lecteur VOD');

  bool _controlsVisible = true;
  bool _panelOpen = false;
  bool _windowFullscreen = true;
  Timer? _hideTimer;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _controller = ref.read(vodPlayerProvider.notifier);
    _screenMode = ref.read(screenModeProvider);
    unawaited(_screenMode.enterFullscreen());
    // Après la construction : Riverpod refuse une modification pendant le
    // build.
    scheduleMicrotask(() => unawaited(_start()));
  }

  Future<void> _start() async {
    final movie = await ref
        .read(vodRepositoryProvider)
        .watchMovie(widget.movieId)
        .first;
    if (!mounted) return;
    if (movie == null) {
      _close();
      return;
    }
    final appLanguage = Localizations.localeOf(context).languageCode;
    await _controller.start(movie, appLanguage: appLanguage);
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    if (_windowFullscreen) unawaited(_screenMode.exitFullscreen());
    _focus.dispose();
    // Après le démontage : Riverpod refuse une modification pendant le
    // build.
    final controller = _controller;
    scheduleMicrotask(() => unawaited(controller.close()));
    super.dispose();
  }

  bool get _playing =>
      ref.read(vodPlayerProvider).playback.status == PlaybackStatus.playing;

  void _showControls() {
    if (!_controlsVisible) setState(() => _controlsVisible = true);
    _scheduleHide();
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    if (!_playing || _panelOpen) return;
    _hideTimer = Timer(VerreMetrics.playerControlsTimeout, () {
      if (mounted && _playing && !_panelOpen) {
        setState(() => _controlsVisible = false);
      }
    });
  }

  void _toggleControls() {
    if (_controlsVisible && _playing && !_panelOpen) {
      _hideTimer?.cancel();
      setState(() => _controlsVisible = false);
    } else {
      _showControls();
    }
  }

  void _close() {
    if (_closing) return;
    _closing = true;
    widget.onClose();
  }

  void _togglePanel() {
    setState(() => _panelOpen = !_panelOpen);
    _showControls();
  }

  Future<void> _toggleWindowFullscreen() async {
    setState(() => _windowFullscreen = !_windowFullscreen);
    _showControls();
    await (_windowFullscreen
        ? _screenMode.enterFullscreen()
        : _screenMode.exitFullscreen());
  }

  void _seekBy({required bool forward}) {
    unawaited(_controller.seekBy(forward: forward));
    _showControls();
  }

  void _togglePause() {
    unawaited(_controller.togglePause());
    _showControls();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    // Une touche maintenue avance ou recule en continu ; les autres ne
    // répètent pas.
    if (!_panelOpen && FocusManager.instance.primaryFocus == _focus) {
      if (key == LogicalKeyboardKey.arrowLeft) {
        _seekBy(forward: false);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowRight) {
        _seekBy(forward: true);
        return KeyEventResult.handled;
      }
    }
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.escape) {
      if (_panelOpen) {
        _togglePanel();
      } else {
        _close();
      }
      return KeyEventResult.handled;
    }
    // Espace met en pause, sauf sur un bouton focalisé qu'elle active.
    if (key == LogicalKeyboardKey.space &&
        FocusManager.instance.primaryFocus == _focus) {
      _togglePause();
      return KeyEventResult.handled;
    }
    _showControls();
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(vodPlayerProvider.select((s) => s.playback.status), (_, status) {
      // Fin du film : retour à la fiche.
      if (status == PlaybackStatus.ended) {
        _close();
        return;
      }
      _scheduleHide();
      if (!_playing && !_controlsVisible) {
        setState(() => _controlsVisible = true);
      }
    });
    return Theme(
      data: buildVerreTheme(Brightness.dark),
      child: Builder(builder: _build),
    );
  }

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final desktop = FormFactor.of(context) != FormFactor.mobile;
    final state = ref.watch(vodPlayerProvider);
    final service = ref.watch(playerServiceProvider);
    final videoView = ref.watch(playerVideoViewProvider);
    final movie = state.movie;
    if (movie == null || movie.id != widget.movieId) {
      // Ouverture en cours : fond noir le temps de lire le film.
      return ColoredBox(color: verre.colors.bg);
    }

    final playback = state.playback;
    final iconSize = desktop ? VIconButtonSize.regular : VIconButtonSize.small;
    final active = playback.isActive;
    final center = playbackStatusView(
      context,
      playback,
      onRetry: () => unawaited(_controller.retry()),
    );

    final tracks = state.tracks;
    final audioIndex = tracks.audio.indexWhere(
      (t) => t.id == tracks.selectedAudioId,
    );
    final subtitleIndex = tracks.selectedSubtitleId == null
        ? 0
        : tracks.subtitles.indexWhere(
                (t) => t.id == tracks.selectedSubtitleId,
              ) +
              1;
    final panel = _panelOpen
        ? Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              VOptionsPanel(
                title: l10n.playerAudio,
                emptyLabel: l10n.playerNoAudioTracks,
                options: [
                  for (final (i, track) in tracks.audio.indexed)
                    trackLabel(l10n, track, i + 1),
                ],
                selectedIndex: audioIndex < 0 ? null : audioIndex,
                onSelected: (index) {
                  unawaited(
                    _controller.selectAudioTrack(tracks.audio[index].id),
                  );
                  _showControls();
                },
              ),
              const SizedBox(width: VerreMetrics.playerBottomGap),
              VOptionsPanel(
                title: l10n.playerSubtitles,
                options: [
                  l10n.playerSubtitlesOff,
                  for (final (i, track) in tracks.subtitles.indexed)
                    trackLabel(l10n, track, i + 1),
                ],
                selectedIndex: subtitleIndex < 0 ? null : subtitleIndex,
                onSelected: (index) {
                  unawaited(
                    _controller.selectSubtitleTrack(
                      index == 0 ? null : tracks.subtitles[index - 1].id,
                    ),
                  );
                  _showControls();
                },
              ),
            ],
          )
        : null;

    final duration = state.duration ?? Duration.zero;
    final position = state.position;
    final remaining = duration - position;

    /// « 42:10 sur 1:44:00 », bornée au film.
    String positionValue(Duration value) {
      var at = value.isNegative ? Duration.zero : value;
      if (duration > Duration.zero && at > duration) at = duration;
      return l10n.playerPositionValue(playbackTime(at), playbackTime(duration));
    }

    final scrubber = VVodScrubber(
      position: position,
      duration: duration,
      buffered: state.buffered,
      elapsedLabel: playbackTime(position),
      remainingLabel:
          '−${playbackTime(remaining.isNegative ? Duration.zero : remaining)}',
      semanticLabel: l10n.playerPosition,
      semanticValue: positionValue(position),
      semanticIncreasedValue: positionValue(position + vodSeekStep),
      semanticDecreasedValue: positionValue(position - vodSeekStep),
      onChanged: (_) => _showControls(),
      onChangeEnd: (value) {
        unawaited(_controller.seekTo(value));
        _showControls();
      },
      onIncrease: () => _seekBy(forward: true),
      onDecrease: () => _seekBy(forward: false),
    );

    VIconButton back(VIconButtonSize size) => VIconButton(
      icon: VIcons.back10,
      semanticLabel: l10n.playerBack10,
      size: size,
      onPressed: () => _seekBy(forward: false),
    );
    VIconButton forward(VIconButtonSize size) => VIconButton(
      icon: VIcons.fwd10,
      semanticLabel: l10n.playerForward10,
      size: size,
      onPressed: () => _seekBy(forward: true),
    );
    VIconButton pause(VIconButtonSize size) => VIconButton(
      icon: active ? VIcons.pause : VIcons.play,
      semanticLabel: active ? l10n.actionPause : l10n.actionPlay,
      variant: VIconButtonVariant.primary,
      size: size,
      onPressed: _togglePause,
    );

    final controls = VPlayerControls(
      visible: _controlsVisible,
      title: movie.title,
      kicker: [
        l10n.movieKind,
        if (movie.year case final year?) '$year',
      ].join(' · '),
      leading: VIconButton(
        icon: VIcons.down,
        semanticLabel: l10n.actionClosePlayer,
        size: iconSize,
        onPressed: _close,
      ),
      topActions: [
        if (desktop)
          VIconButton(
            icon: VIcons.speaker,
            semanticLabel: state.muted ? l10n.actionUnmute : l10n.actionMute,
            variant: state.muted
                ? VIconButtonVariant.primary
                : VIconButtonVariant.glass,
            size: iconSize,
            onPressed: () {
              unawaited(_controller.toggleMute());
              _showControls();
            },
          ),
        VIconButton(
          icon: VIcons.cc,
          semanticLabel: l10n.playerAudioAndSubtitles,
          variant: _panelOpen
              ? VIconButtonVariant.primary
              : VIconButtonVariant.glass,
          size: iconSize,
          onPressed: _togglePanel,
        ),
        if (desktop)
          VIconButton(
            icon: VIcons.expand,
            semanticLabel: _windowFullscreen
                ? l10n.actionExitFullscreen
                : l10n.actionFullscreen,
            size: iconSize,
            onPressed: _toggleWindowFullscreen,
          ),
      ],
      transportActions: desktop ? [back(VIconButtonSize.regular)] : const [],
      primaryAction: desktop ? pause(VIconButtonSize.large) : null,
      trailingTransportActions: desktop
          ? [forward(VIconButtonSize.regular)]
          : const [],
      centerControls: desktop
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                back(VIconButtonSize.regular),
                const SizedBox(width: VerreMetrics.vodCenterGap),
                pause(VIconButtonSize.large),
                const SizedBox(width: VerreMetrics.vodCenterGap),
                forward(VIconButtonSize.regular),
              ],
            ),
      status: scrubber,
      panel: panel,
      notice: playback.status == PlaybackStatus.reconnecting
          ? VToast(
              tone: VToastTone.error,
              message: l10n.playerReconnecting(
                playback.reconnectAttempt,
                maxReconnectAttempts,
              ),
            )
          : null,
      center: center,
    );

    return Scaffold(
      backgroundColor: verre.colors.bg,
      body: Focus(
        focusNode: _focus,
        autofocus: true,
        onKeyEvent: _onKey,
        child: MouseRegion(
          onHover: (_) => _showControls(),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _toggleControls,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Semantics(
                  label: movie.title,
                  image: true,
                  child: videoView(context, service),
                ),
                controls,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
