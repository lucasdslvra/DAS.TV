import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/layout/form_factor.dart';
import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/theme/verre_metrics.dart';
import '../../../core/design/theme/verre_theme_data.dart';
import '../../../core/design/widgets/v_badge.dart';
import '../../../core/design/widgets/v_channel_logo.dart';
import '../../../core/design/widgets/v_icon.dart';
import '../../../core/design/widgets/v_icon_button.dart';
import '../../../core/design/widgets/v_options_panel.dart';
import '../../../core/design/widgets/v_player_controls.dart';
import '../../../core/design/widgets/v_toast.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../channels/presentation/channels_providers.dart';
import '../../channels/presentation/favorite_button.dart';
import '../../epg/presentation/epg_providers.dart';
import '../../epg/presentation/programme_labels.dart';
import '../domain/player_service.dart';
import '../domain/screen_mode.dart';
import 'live_player_controller.dart';
import 'playback_status_view.dart';
import 'player_providers.dart';
import 'remote_keys.dart';
import 'track_labels.dart';

/// Lecteur direct plein écran (US02 ; maquettes PC-11 et MO-11).
///
/// Lit la chaîne courante de [livePlayerProvider] ; l'écran Direct l'a
/// lancée avant d'ouvrir cette route. Toujours en thème sombre : les
/// commandes sont posées sur l'image.
///
/// - Mobile : paysage forcé et mode immersif ; un tap montre ou masque les
///   commandes ; on zappe avec leurs boutons (pas de glisser : décision du
///   06/12/2026).
/// - PC : la fenêtre passe en plein écran ; ↑/↓ zappent, Espace met en
///   pause, Échap ferme. Le bouton plein écran ne bascule que la fenêtre.
///
/// Les commandes disparaissent après 4 s sans interaction pendant la
/// lecture ; le zapping reste disponible.
///
/// Guide (US04) : titre du programme en cours, barre de temps de son début
/// à sa fin, « Ensuite … » ; sans guide, le nom de la chaîne et le badge
/// DIRECT seul.
class LivePlayerScreen extends ConsumerStatefulWidget {
  const LivePlayerScreen({
    super.key,
    required this.onClose,
    required this.onOpenGuide,
  });

  /// Ferme la route ; l'écran Direct décide d'arrêter ou non la lecture.
  final VoidCallback onClose;

  /// Bouton Guide (US04) : ferme le lecteur et ouvre l'écran Guide.
  final VoidCallback onOpenGuide;

  @override
  ConsumerState<LivePlayerScreen> createState() => _LivePlayerScreenState();
}

class _LivePlayerScreenState extends ConsumerState<LivePlayerScreen> {
  late final LivePlayerController _controller;
  late final ScreenMode _screenMode;
  final FocusNode _focus = FocusNode(debugLabel: 'lecteur');

  bool _controlsVisible = true;
  bool _panelOpen = false;
  bool _windowFullscreen = true;
  Timer? _hideTimer;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _controller = ref.read(livePlayerProvider.notifier);
    _screenMode = ref.read(screenModeProvider);
    unawaited(_screenMode.enterFullscreen());
    _scheduleHide();
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    if (_windowFullscreen) unawaited(_screenMode.exitFullscreen());
    _focus.dispose();
    super.dispose();
  }

  bool get _playing =>
      ref.read(livePlayerProvider).playback.status == PlaybackStatus.playing;

  /// Montre les commandes et relance le compte à rebours de 4 s.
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

  void _zap({required bool next}) {
    unawaited(next ? _controller.next() : _controller.previous());
    _showControls();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    // Une touche maintenue ne zappe pas en rafale.
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      if (_panelOpen) {
        _togglePanel();
      } else {
        _close();
      }
      return KeyEventResult.handled;
    }
    if (!_panelOpen) {
      if (key == LogicalKeyboardKey.arrowUp ||
          key == LogicalKeyboardKey.channelUp) {
        _zap(next: false);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowDown ||
          key == LogicalKeyboardKey.channelDown) {
        _zap(next: true);
        return KeyEventResult.handled;
      }
    }
    // Touches lecture/pause de la télécommande (T09), quel que soit le
    // focus.
    if (isMediaPauseKey(key)) {
      unawaited(_controller.togglePause());
      _showControls();
      return KeyEventResult.handled;
    }
    // Espace met en pause, sauf sur un bouton focalisé qu'elle active.
    if (key == LogicalKeyboardKey.space &&
        FocusManager.instance.primaryFocus == _focus) {
      unawaited(_controller.togglePause());
      _showControls();
      return KeyEventResult.handled;
    }
    _showControls();
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(livePlayerProvider.select((s) => s.playback.status), (_, _) {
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
    final state = ref.watch(livePlayerProvider);
    final service = ref.watch(playerServiceProvider);
    final videoView = ref.watch(playerVideoViewProvider);
    final logoImage = ref.watch(channelLogoImageProvider);
    final channel = state.channel;
    final queue = state.queue;

    if (channel == null || queue == null) {
      // Route ouverte sans chaîne (lecture arrêtée) : retour à la liste.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _close();
      });
      return ColoredBox(color: verre.colors.bg);
    }

    final schedule = ref.watch(channelScheduleProvider(channel.guideId));
    final now = ref.watch(minuteProvider).value ?? ref.watch(clockProvider)();
    final current = schedule.current;
    final next = schedule.next;
    final liveBadge = VBadge(label: l10n.playerLive, tone: VBadgeTone.live);

    final playback = state.playback;
    final iconSize = desktop ? VIconButtonSize.regular : VIconButtonSize.small;
    final active = playback.isActive;

    final center = playbackStatusView(
      context,
      playback,
      onRetry: _controller.retry,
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

    final controls = VPlayerControls(
      visible: _controlsVisible,
      title: current?.title ?? channel.name,
      // Avec un programme : la chaîne et sa catégorie (PC-11, MO-11).
      kicker: current == null
          ? channel.group ?? l10n.channelsUngrouped
          : [channel.name, if (desktop) ?current.category].join(' · '),
      logo: VChannelLogo(
        name: channel.name,
        image: logoImage(channel.logo),
        size: desktop ? VChannelLogoSize.regular : VChannelLogoSize.small,
      ),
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
            // Pas d'icône « son coupé » dans la fiche Icônes : le bouton
            // passe en blanc inversé tant que le son est coupé.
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
        VIconButton(
          icon: VIcons.guide,
          semanticLabel: l10n.navGuide,
          size: iconSize,
          onPressed: widget.onOpenGuide,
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
      transportActions: [
        FavoriteButton(
          channelKey: channel.key,
          size: iconSize,
          onToggled: _showControls,
        ),
      ],
      primaryAction: VIconButton(
        icon: active ? VIcons.pause : VIcons.play,
        semanticLabel: active ? l10n.actionPause : l10n.actionPlay,
        variant: VIconButtonVariant.primary,
        size: desktop ? VIconButtonSize.large : VIconButtonSize.regular,
        onPressed: () {
          unawaited(_controller.togglePause());
          _showControls();
        },
      ),
      status: current == null
          ? Row(children: [liveBadge])
          : VLiveScrubber(
              start: programmeTime(l10n, current.start),
              end: programmeTime(l10n, current.end),
              progress: current.progressAt(now),
              trailing: liveBadge,
            ),
      caption: current == null || next == null
          ? null
          : l10n.programmeNext(programmeTime(l10n, next.start), next.title),
      previous: queue.canZap
          ? VZapTarget(
              label: desktop
                  ? '${l10n.playerPreviousChannel} · ↑'
                  : l10n.playerPreviousChannel,
              name: queue.previousChannel.name,
              onPressed: () => _zap(next: false),
            )
          : null,
      next: queue.canZap
          ? VZapTarget(
              label: desktop
                  ? '${l10n.playerNextChannel} · ↓'
                  : l10n.playerNextChannel,
              name: queue.nextChannel.name,
              onPressed: () => _zap(next: true),
            )
          : null,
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

    // Retour (télécommande, Android) ferme d'abord le panneau (T09).
    return PopScope(
      canPop: !_panelOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _panelOpen) _togglePanel();
      },
      child: Scaffold(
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
                    label: channel.name,
                    image: true,
                    child: videoView(context, service),
                  ),
                  controls,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
