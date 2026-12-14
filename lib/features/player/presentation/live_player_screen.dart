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
import '../../../core/design/widgets/v_channel_row.dart';
import '../../../core/design/widgets/v_icon.dart';
import '../../../core/design/widgets/v_icon_button.dart';
import '../../../core/design/widgets/v_options_panel.dart';
import '../../../core/design/widgets/v_player_controls.dart';
import '../../../core/design/widgets/v_toast.dart';
import '../../../core/design/widgets/v_tv_channel_panel.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../channels/presentation/channels_providers.dart';
import '../../channels/presentation/favorite_button.dart';
import '../../epg/presentation/channel_schedule_builder.dart';
import '../../epg/presentation/epg_providers.dart';
import '../../epg/presentation/programme_labels.dart';
import '../domain/live_queue.dart';
import '../domain/player_service.dart';
import '../domain/screen_mode.dart';
import 'live_player_controller.dart';
import 'playback_status_view.dart';
import 'player_picture_in_picture.dart';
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
///
/// TV (TV-11, T10) : OK ou → montrent le bandeau et donnent le focus à ses
/// boutons (Audio et sous-titres, Guide, Favori), que ←/→ parcourent. ← sur
/// l'image ouvre la liste des chaînes en surimpression. ↑/↓ zappent
/// toujours, avec un bandeau minimal de 3 s. Retour ferme la liste ou le
/// panneau, puis le lecteur.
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

class _LivePlayerScreenState extends ConsumerState<LivePlayerScreen>
    with PlayerPictureInPicture {
  late final LivePlayerController _controller;
  late final ScreenMode _screenMode;
  final FocusNode _focus = FocusNode(debugLabel: 'lecteur');

  /// Commandes du bandeau : OK donne le focus à leur premier bouton (TV).
  final FocusNode _controlsNode = FocusNode(
    debugLabel: 'bandeau',
    canRequestFocus: false,
    skipTraversal: true,
  );

  /// Liste des chaînes ouverte par ← (TV-11).
  bool _listOpen = false;

  /// Bandeau minimal après un zapping (TV-11).
  bool _zapBanner = false;
  Timer? _zapTimer;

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
    initPictureInPicture();
    _scheduleHide();
  }

  /// Vignette fermée : la lecture s'arrête et le lecteur se ferme.
  @override
  void onPictureInPictureDismissed() {
    unawaited(_controller.close());
    _close();
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _zapTimer?.cancel();
    disposePictureInPicture();
    if (_windowFullscreen) unawaited(_screenMode.exitFullscreen());
    _controlsNode.dispose();
    _focus.dispose();
    super.dispose();
  }

  bool get _playing =>
      ref.read(livePlayerProvider).playback.status == PlaybackStatus.playing;

  bool get _tv => FormFactor.of(context) == FormFactor.tv;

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
        // TV : les boutons masqués ne gardent pas le focus.
        if (_controlsNode.hasFocus) _focus.requestFocus();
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
    if (_tv && !_controlsNode.hasFocus) {
      _showZapBanner();
    } else {
      _showControls();
    }
  }

  /// TV : le transport seul pendant 3 s, sans les boutons (TV-11).
  void _showZapBanner() {
    _hideTimer?.cancel();
    _zapTimer?.cancel();
    setState(() {
      _controlsVisible = false;
      _zapBanner = true;
    });
    _zapTimer = Timer(VerreMetrics.tvZapBannerDuration, () {
      if (!mounted) return;
      setState(() {
        _zapBanner = false;
        // Flux pas encore lancé : le bandeau complet prend le relais.
        if (!_playing) _controlsVisible = true;
      });
      _scheduleHide();
    });
  }

  /// TV : OK montre le bandeau et donne le focus à son premier bouton.
  void _openBanner() {
    _zapTimer?.cancel();
    setState(() => _zapBanner = false);
    _showControls();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final node in _controlsNode.traversalDescendants) {
        if (node.canRequestFocus) {
          node.requestFocus();
          return;
        }
      }
    });
    // Commandes déjà visibles : rien d'autre ne demande d'image.
    WidgetsBinding.instance.scheduleFrame();
  }

  void _openList() {
    _hideTimer?.cancel();
    _zapTimer?.cancel();
    setState(() {
      _listOpen = true;
      _zapBanner = false;
      _controlsVisible = false;
    });
  }

  void _closeList() {
    _focus.requestFocus();
    setState(() => _listOpen = false);
    _showControls();
  }

  /// OK sur une chaîne de la liste : elle se lance, la liste se ferme.
  void _playFromList(int index) {
    unawaited(_controller.playAt(index));
    _focus.requestFocus();
    setState(() => _listOpen = false);
    _showZapBanner();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    // Une touche maintenue ne zappe pas en rafale.
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      if (_listOpen) {
        _closeList();
      } else if (_panelOpen) {
        _togglePanel();
      } else {
        _close();
      }
      return KeyEventResult.handled;
    }
    if (_listOpen) {
      // La liste se parcourt à la croix ; → la ferme (TV-11).
      if (key == LogicalKeyboardKey.arrowRight) {
        _closeList();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    final onImage = FocusManager.instance.primaryFocus == _focus;
    if (_tv && onImage && !_panelOpen) {
      if (key == LogicalKeyboardKey.arrowLeft) {
        _openList();
        return KeyEventResult.handled;
      }
      // OK ou → : focus sur les boutons du bandeau.
      if (isRemoteOkKey(key) || key == LogicalKeyboardKey.arrowRight) {
        _openBanner();
        return KeyEventResult.handled;
      }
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
      // TV : le bandeau minimal du zapping reste seul pendant l'ouverture.
      if (!_playing && !_controlsVisible && !_zapBanner) {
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
    final tv = FormFactor.of(context) == FormFactor.tv;
    final state = ref.watch(livePlayerProvider);
    final service = ref.watch(playerServiceProvider);
    final videoView = ref.watch(playerVideoViewProvider);
    final logoImage = ref.watch(channelLogoImageProvider);
    armPictureInPicture(
      playing: state.playback.status == PlaybackStatus.playing,
    );
    // Vignette : la vidéo seule, sans commandes ni liste.
    if (inPictureInPicture) {
      return ColoredBox(
        color: verre.colors.bg,
        child: videoView(context, service),
      );
    }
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

    final tracksButton = VIconButton(
      icon: VIcons.cc,
      semanticLabel: l10n.playerAudioAndSubtitles,
      variant: _panelOpen
          ? VIconButtonVariant.primary
          : VIconButtonVariant.glass,
      size: iconSize,
      onPressed: _togglePanel,
    );
    final guideButton = VIconButton(
      icon: VIcons.guide,
      semanticLabel: l10n.navGuide,
      size: iconSize,
      onPressed: widget.onOpenGuide,
    );
    final favoriteButton = FavoriteButton(
      channelKey: channel.key,
      size: iconSize,
      onToggled: _showControls,
    );

    final controls = VPlayerControls(
      // TV : bandeau minimal après un zapping ou liste ouverte (TV-11).
      visible: _controlsVisible || (tv && (_zapBanner || _listOpen)),
      minimal: tv && !_controlsVisible,
      transportStart: tv && _listOpen
          ? VerreMetrics.tvChannelListTransportStart
          : null,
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
      // TV : Retour ferme le lecteur ; les boutons tiennent sur une ligne,
      // que ←/→ parcourent (↑/↓ zappent).
      leading: tv
          ? null
          : VIconButton(
              icon: VIcons.down,
              semanticLabel: l10n.actionClosePlayer,
              size: iconSize,
              onPressed: _close,
            ),
      topActions: [
        if (desktop && !tv)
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
        if (!tv) ...[tracksButton, guideButton],
        if (desktop && !tv)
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
        if (tv) ...[tracksButton, guideButton],
        favoriteButton,
      ],
      // TV : pas de Pause à l'écran, la touche lecture/pause suffit.
      primaryAction: tv
          ? null
          : VIconButton(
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
      previous: queue.canZap && !tv
          ? VZapTarget(
              label: desktop
                  ? '${l10n.playerPreviousChannel} · ↑'
                  : l10n.playerPreviousChannel,
              name: queue.previousChannel.name,
              onPressed: () => _zap(next: false),
            )
          : null,
      next: queue.canZap && !tv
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

    // Retour (télécommande, Android) ferme d'abord la liste ou le panneau
    // (T09, TV-11).
    return PopScope(
      canPop: !_panelOpen && !_listOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_listOpen) {
          _closeList();
        } else if (_panelOpen) {
          _togglePanel();
        }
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
                  Focus(
                    focusNode: _controlsNode,
                    includeSemantics: false,
                    child: ExcludeFocus(excluding: _listOpen, child: controls),
                  ),
                  if (tv && _listOpen) ...[
                    const IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: VerreMetrics.tvChannelListScrim,
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      start: verre.space.tv,
                      top: VerreMetrics.tvSafeVertical,
                      bottom: VerreMetrics.tvSafeVertical,
                      width: VerreMetrics.tvChannelListWidth,
                      child: _TvChannelList(
                        queue: queue,
                        onPressed: _playFromList,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Liste des chaînes en surimpression du lecteur TV (TV-11) : la file de
/// zapping, chaîne lancée focalisée et marquée, programme en cours.
class _TvChannelList extends ConsumerStatefulWidget {
  const _TvChannelList({required this.queue, required this.onPressed});

  final LiveQueue queue;
  final ValueChanged<int> onPressed;

  @override
  ConsumerState<_TvChannelList> createState() => _TvChannelListState();
}

class _TvChannelListState extends ConsumerState<_TvChannelList> {
  final _current = FocusNode(debugLabel: 'chaîne lancée');

  /// Ancre de la liste : la chaîne lancée, en haut à l'ouverture.
  final _center = UniqueKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _current.requestFocus();
    });
  }

  @override
  void dispose() {
    _current.dispose();
    super.dispose();
  }

  Widget _row(BuildContext context, int index) {
    final l10n = AppLocalizations.of(context);
    final channel = widget.queue.channels[index];
    final logoImage = ref.watch(channelLogoImageProvider);
    final playing = index == widget.queue.index;
    return Padding(
      padding: const EdgeInsets.only(bottom: VerreMetrics.tvChannelListRowGap),
      child: ChannelScheduleBuilder(
        guideId: channel.guideId,
        builder: (context, schedule, now) {
          final current = schedule.current;
          return VChannelRow(
            name: channel.name,
            card: true,
            showSeparator: false,
            playing: playing,
            focusNode: playing ? _current : null,
            logo: VChannelLogo(
              name: channel.name,
              image: logoImage(channel.logo),
            ),
            subtitle: current?.title,
            endTime: current == null ? null : programmeTime(l10n, current.end),
            progress: current?.progressAt(now),
            onPressed: () => widget.onPressed(index),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final queue = widget.queue;
    return VTvChannelPanel(
      title: l10n.playerChannelsTitle,
      caption: l10n.channelsCount(queue.channels.length),
      hint: l10n.playerTvListHint,
      child: CustomScrollView(
        center: _center,
        slivers: [
          // Chaînes avant la chaîne lancée, en remontant.
          SliverList.builder(
            itemCount: queue.index,
            itemBuilder: (context, i) => _row(context, queue.index - 1 - i),
          ),
          SliverList.builder(
            key: _center,
            itemCount: queue.channels.length - queue.index,
            itemBuilder: (context, i) => _row(context, queue.index + i),
          ),
        ],
      ),
    );
  }
}
