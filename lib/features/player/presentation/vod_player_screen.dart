import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/layout/form_factor.dart';
import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/theme/verre_metrics.dart';
import '../../../core/design/theme/verre_theme_data.dart';
import '../../../core/design/widgets/v_button.dart';
import '../../../core/design/widgets/v_icon.dart';
import '../../../core/design/widgets/v_icon_button.dart';
import '../../../core/design/widgets/v_options_panel.dart';
import '../../../core/design/widgets/v_player_controls.dart';
import '../../../core/design/widgets/v_toast.dart';
import '../../../core/design/widgets/v_up_next.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../settings/presentation/settings_providers.dart';
import '../../vod/domain/series.dart';
import '../../vod/presentation/movie_labels.dart';
import '../../vod/presentation/series_labels.dart';
import '../../vod/presentation/vod_providers.dart';
import '../domain/player_service.dart';
import '../domain/screen_mode.dart';
import 'playback_status_view.dart';
import 'player_picture_in_picture.dart';
import 'player_providers.dart';
import 'remote_keys.dart';
import 'track_labels.dart';
import 'vod_player_controller.dart';

/// Compte à rebours de la carte « Épisode suivant » (US07).
const int upNextCountdownSeconds = 10;

/// Lecteur des films et épisodes plein écran (US06, US07 ; maquettes PC-12
/// et MO-12).
///
/// Lance le film [movieId], ou l'épisode [episodeId] de la série
/// [seriesId], à l'ouverture et l'arrête à la fermeture. Toujours en thème
/// sombre.
///
/// - PC : la fenêtre passe en plein écran ; Espace met en pause, ← et →
///   reculent ou avancent de 10 s, Échap ferme.
/// - Mobile : paysage forcé ; −10 s, Pause et +10 s au centre de l'image.
///
/// Barre de temps : glisser ou toucher pour se déplacer, mémoire tampon en
/// clair. Les commandes disparaissent après 4 s sans interaction pendant
/// la lecture. À la fin du film, retour à la fiche.
///
/// TV (TV-12, T10) : ni bouton de fermeture ni boutons de transport. ←/→
/// reculent ou avancent de 10 s, OK met en pause, ↑ donne le focus aux
/// boutons du haut (« Audio et sous-titres », « Épisodes ») ; une aide
/// rappelle les touches sous la barre de temps.
///
/// Épisode : « Épisodes » ouvre la liste de la saison en cours. La carte
/// « Épisode suivant » apparaît [upNextCountdownSeconds] s avant la fin de
/// l'épisode, avec les secondes qui restent ; à la fin, le suivant démarre
/// aussitôt. « Annuler » (ou Échap) la retire : à la fin, retour à la
/// fiche. Durée inconnue : la carte attend la fin, puis compte
/// [upNextCountdownSeconds] s. Sans épisode suivant, ou si le réglage
/// « Épisode suivant automatique » est éteint, retour à la fiche.
class VodPlayerScreen extends ConsumerStatefulWidget {
  const VodPlayerScreen({
    super.key,
    required int this.movieId,
    required this.onClose,
    this.start,
  }) : seriesId = null,
       episodeId = null;

  /// Lecteur de l'épisode [episodeId] de la série [seriesId] (US07).
  const VodPlayerScreen.episode({
    super.key,
    required int this.seriesId,
    required int this.episodeId,
    required this.onClose,
    this.start,
  }) : movieId = null;

  final int? movieId;
  final int? seriesId;
  final int? episodeId;

  /// Position de départ (« Reprendre à 42:10 », US08) ; `null` : le début.
  final Duration? start;

  /// Ferme la route (retour à la fiche).
  final VoidCallback onClose;

  @override
  ConsumerState<VodPlayerScreen> createState() => _VodPlayerScreenState();
}

class _VodPlayerScreenState extends ConsumerState<VodPlayerScreen>
    with PlayerPictureInPicture {
  late final VodPlayerController _controller;
  late final ScreenMode _screenMode;
  final FocusNode _focus = FocusNode(debugLabel: 'lecteur VOD');

  /// Commandes : ↑ donne le focus à leur premier bouton (TV).
  final FocusNode _controlsNode = FocusNode(
    debugLabel: 'commandes VOD',
    canRequestFocus: false,
    skipTraversal: true,
  );

  /// « Lire maintenant » de la carte « Épisode suivant » (TV).
  final FocusNode _upNextNode = FocusNode(debugLabel: 'épisode suivant');

  bool _controlsVisible = true;
  _Panel _panel = _Panel.none;

  /// Film ou épisode attendu à l'écran : l'état d'un contenu précédent
  /// n'est pas affiché.
  late int _currentId;

  /// Épisode suivant annoncé par la carte, et secondes restantes.
  Episode? _upNext;
  int _countdown = upNextCountdownSeconds;

  /// Compte à rebours après la fin, quand la durée était inconnue.
  Timer? _countdownTimer;

  /// Carte annulée pour l'épisode en cours : pas d'enchaînement.
  bool _upNextCancelled = false;
  bool _windowFullscreen = true;
  Timer? _hideTimer;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _controller = ref.read(vodPlayerProvider.notifier);
    _currentId = widget.movieId ?? widget.episodeId ?? -1;
    _screenMode = ref.read(screenModeProvider);
    unawaited(_screenMode.enterFullscreen());
    initPictureInPicture();
    // Après la construction : Riverpod refuse une modification pendant le
    // build.
    scheduleMicrotask(() => unawaited(_start()));
  }

  Future<void> _start() async {
    final VodPlayable? item;
    var episodes = const <Episode>[];
    if (widget.movieId case final movieId?) {
      item = await ref.read(vodRepositoryProvider).watchMovie(movieId).first;
    } else {
      episodes = await ref
          .read(seriesRepositoryProvider)
          .watchEpisodes(widget.seriesId ?? -1)
          .first;
      item = episodes.where((e) => e.id == widget.episodeId).firstOrNull;
    }
    if (!mounted) return;
    if (item == null) {
      _close();
      return;
    }
    final appLanguage = Localizations.localeOf(context).languageCode;
    await _controller.start(
      item,
      appLanguage: appLanguage,
      episodes: episodes,
      start: widget.start,
    );
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _countdownTimer?.cancel();
    disposePictureInPicture();
    if (_windowFullscreen) unawaited(_screenMode.exitFullscreen());
    _controlsNode.dispose();
    _upNextNode.dispose();
    _focus.dispose();
    // Après le démontage : Riverpod refuse une modification pendant le
    // build.
    final controller = _controller;
    scheduleMicrotask(() => unawaited(controller.close()));
    super.dispose();
  }

  bool get _playing =>
      ref.read(vodPlayerProvider).playback.status == PlaybackStatus.playing;

  /// Vignette fermée : la lecture se met en pause, la position est gardée.
  @override
  void onPictureInPictureDismissed() {
    if (_playing) unawaited(_controller.togglePause());
  }

  void _showControls() {
    if (!_controlsVisible) setState(() => _controlsVisible = true);
    _scheduleHide();
  }

  bool get _panelOpen => _panel != _Panel.none;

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

  /// Cache les commandes tout de suite ; le focus revient à la vidéo.
  void _hideControls() {
    _hideTimer?.cancel();
    if (_controlsNode.hasFocus) _focus.requestFocus();
    setState(() => _controlsVisible = false);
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

  void _togglePanel([_Panel panel = _Panel.tracks]) {
    setState(() => _panel = _panel == panel ? _Panel.none : panel);
    _showControls();
  }

  bool get _autoNext => ref.read(settingsControllerProvider).autoNextEpisode;

  /// Dernières secondes d'un épisode : carte « Épisode suivant » avec le
  /// temps qui reste ; retirée si l'on revient en arrière.
  void _onProgress() {
    final state = ref.read(vodPlayerProvider);
    final next = state.nextEpisode;
    final duration = state.duration;
    // Changement d'épisode en cours : l'ancien ne rouvre pas la carte.
    if (state.episode?.id != _currentId ||
        next == null ||
        duration == null ||
        duration <= Duration.zero ||
        !_autoNext ||
        _countdownTimer != null ||
        state.playback.status == PlaybackStatus.ended) {
      return;
    }
    final remaining = duration - state.position;
    if (remaining > const Duration(seconds: upNextCountdownSeconds)) {
      _upNextCancelled = false;
      if (_upNext != null) {
        _focusVideo();
        setState(() => _upNext = null);
      }
      return;
    }
    if (_upNextCancelled) return;
    final seconds = (remaining.inMilliseconds / 1000).ceil().clamp(
      1,
      upNextCountdownSeconds,
    );
    if (_upNext?.id == next.id && _countdown == seconds) return;
    if (_upNext == null) _focusUpNext();
    setState(() {
      if (_upNext == null) _panel = _Panel.none;
      _upNext = next;
      _countdown = seconds;
    });
  }

  /// Fin d'un épisode. Carte déjà affichée : le suivant démarre aussitôt.
  /// Durée inconnue : la carte compte [upNextCountdownSeconds] s. Sans
  /// suivant, réglage éteint ou carte annulée : retour à la fiche.
  void _onEnded() {
    final next = ref.read(vodPlayerProvider).nextEpisode;
    if (next == null || !_autoNext || _upNextCancelled) {
      _close();
      return;
    }
    if (_upNext != null && _countdownTimer == null) {
      _playEpisode(next);
      return;
    }
    _countdownTimer?.cancel();
    _focusUpNext();
    setState(() {
      _upNext = next;
      _countdown = upNextCountdownSeconds;
      _panel = _Panel.none;
    });
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_countdown <= 1) {
        _playUpNext();
      } else {
        setState(() => _countdown--);
      }
    });
  }

  /// TV : la carte prend le focus, sinon la vidéo le garde, ←/→ continuent
  /// d'avancer et ses boutons restent hors d'atteinte de la télécommande.
  void _focusUpNext() {
    if (!_tv) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _upNext != null) _upNextNode.requestFocus();
    });
  }

  /// Carte retirée : le focus revient à la vidéo.
  void _focusVideo() {
    if (_tv) _focus.requestFocus();
  }

  void _playUpNext() {
    final next = _upNext;
    if (next != null) _playEpisode(next);
  }

  void _cancelUpNext() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    _upNextCancelled = true;
    _focusVideo();
    setState(() => _upNext = null);
    _showControls();
  }

  void _playEpisode(Episode episode) {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    _upNextCancelled = false;
    if (_upNext != null) _focusVideo();
    setState(() {
      _upNext = null;
      _panel = _Panel.none;
      _currentId = episode.id;
    });
    unawaited(_controller.playEpisode(episode));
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

  bool get _tv => FormFactor.of(context) == FormFactor.tv;

  /// TV : ↑ montre les commandes et donne le focus à leur premier bouton.
  void _focusControls() {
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

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    // Une touche maintenue avance ou recule en continu ; les autres ne
    // répètent pas.
    // Avance et retour rapides de la télécommande (T09), quel que soit le
    // focus.
    if (!_panelOpen) {
      if (isMediaRewindKey(key)) {
        _seekBy(forward: false);
        return KeyEventResult.handled;
      }
      if (isMediaFastForwardKey(key)) {
        _seekBy(forward: true);
        return KeyEventResult.handled;
      }
    }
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
    // ↓ cache les commandes (demande du 14/12/2026), ou les montre si elles
    // sont cachées. Sur TV, ↓ depuis un bouton rend aussi la main à la vidéo.
    if (key == LogicalKeyboardKey.arrowDown && !_panelOpen && _upNext == null) {
      final onVideo = FocusManager.instance.primaryFocus == _focus;
      if (onVideo || (_tv && _controlsNode.hasFocus)) {
        if (_controlsVisible) {
          _hideControls();
        } else {
          _showControls();
        }
        return KeyEventResult.handled;
      }
    }
    if (_tv &&
        !_panelOpen &&
        _upNext == null &&
        FocusManager.instance.primaryFocus == _focus) {
      if (isRemoteOkKey(key)) {
        _togglePause();
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowUp) {
        _focusControls();
        return KeyEventResult.handled;
      }
    }
    if (key == LogicalKeyboardKey.escape) {
      if (_panelOpen) {
        _togglePanel(_panel);
      } else if (_upNext != null) {
        _cancelUpNext();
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
    if (isMediaPauseKey(key)) {
      _togglePause();
      return KeyEventResult.handled;
    }
    _showControls();
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      vodPlayerProvider.select((s) => (s.position, s.duration)),
      (_, _) => _onProgress(),
    );
    ref.listen(vodPlayerProvider.select((s) => s.playback.status), (_, status) {
      // Fin du film : retour à la fiche ; fin d'un épisode : épisode
      // suivant (US07).
      if (status == PlaybackStatus.ended) {
        if (ref.read(vodPlayerProvider).episode == null) {
          _close();
        } else {
          _onEnded();
        }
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
    final tv = FormFactor.of(context) == FormFactor.tv;
    // TV-12 : les boutons de transport laissent la place à ←/→ et OK.
    final transportButtons = desktop && !tv;
    final state = ref.watch(vodPlayerProvider);
    final service = ref.watch(playerServiceProvider);
    final videoView = ref.watch(playerVideoViewProvider);
    armPictureInPicture(
      playing: state.playback.status == PlaybackStatus.playing,
    );
    // Vignette : la vidéo seule, sans commandes.
    if (inPictureInPicture) {
      return ColoredBox(
        color: verre.colors.bg,
        child: videoView(context, service),
      );
    }
    final item = state.item;
    if (item == null || item.id != _currentId) {
      // Ouverture en cours : fond noir le temps de lire le film.
      return ColoredBox(color: verre.colors.bg);
    }
    final episode = state.episode;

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
    final seasonEpisodes = episode == null
        ? const <Episode>[]
        : state.episodes.ofSeason(episode.season);
    final episodesPanel = episode == null
        ? null
        : ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight:
                  MediaQuery.sizeOf(context).height *
                  VerreMetrics.playerEpisodesMaxHeightFraction,
            ),
            child: SingleChildScrollView(
              child: VOptionsPanel(
                title: l10n.seriesSeason(episode.season),
                options: [
                  for (final e in seasonEpisodes) episodeLabel(l10n, e),
                ],
                selectedIndex: seasonEpisodes.indexWhere(
                  (e) => e.id == episode.id,
                ),
                onSelected: (index) => _playEpisode(seasonEpisodes[index]),
              ),
            ),
          );
    final panel = _panel == _Panel.episodes
        ? episodesPanel
        : _panel == _Panel.tracks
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
      title: switch (item) {
        final Episode episode => episodeTitle(l10n, episode),
        _ => item.title,
      },
      kicker: switch (item) {
        final Episode episode => episodeKicker(l10n, episode),
        final Movie movie => [
          l10n.movieKind,
          if (movie.year case final year?) '$year',
        ].join(' · '),
        _ => '',
      },
      // TV : Retour ferme le lecteur.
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
            variant: state.muted
                ? VIconButtonVariant.primary
                : VIconButtonVariant.glass,
            size: iconSize,
            onPressed: () {
              unawaited(_controller.toggleMute());
              _showControls();
            },
          ),
        // TV-12 : bouton texte en verre.
        if (tv)
          VButton(
            label: l10n.playerAudioAndSubtitles,
            variant: _panel == _Panel.tracks
                ? VButtonVariant.primary
                : VButtonVariant.glass,
            size: VButtonSize.small,
            onPressed: _togglePanel,
          )
        else
          VIconButton(
            icon: VIcons.cc,
            semanticLabel: l10n.playerAudioAndSubtitles,
            variant: _panel == _Panel.tracks
                ? VIconButtonVariant.primary
                : VIconButtonVariant.glass,
            size: iconSize,
            onPressed: _togglePanel,
          ),
        if (episode != null)
          VButton(
            label: l10n.playerEpisodes,
            variant: _panel == _Panel.episodes
                ? VButtonVariant.primary
                : VButtonVariant.glass,
            size: VButtonSize.small,
            onPressed: () => _togglePanel(_Panel.episodes),
          ),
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
      transportActions: transportButtons
          ? [back(VIconButtonSize.regular)]
          : const [],
      primaryAction: transportButtons ? pause(VIconButtonSize.large) : null,
      trailingTransportActions: transportButtons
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
      caption: tv ? l10n.playerTvSeekHint : null,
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

    // Retour (télécommande, Android) ferme d'abord le panneau, puis la
    // carte « Épisode suivant » (T09).
    return PopScope(
      canPop: !_panelOpen && _upNext == null,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_panelOpen) {
          _togglePanel(_panel);
        } else if (_upNext != null) {
          _cancelUpNext();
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
                    label: item.title,
                    image: true,
                    child: videoView(context, service),
                  ),
                  Focus(
                    focusNode: _controlsNode,
                    includeSemantics: false,
                    child: controls,
                  ),
                  if (_upNext case final next?)
                    PositionedDirectional(
                      end: tv
                          ? verre.space.tv
                          : desktop
                          ? VerreMetrics.playerInsetsDesktop.right
                          : VerreMetrics.playerInsetsMobile.right,
                      bottom: tv
                          ? VerreMetrics.upNextBottomTv
                          : desktop
                          ? VerreMetrics.upNextBottomDesktop
                          : VerreMetrics.upNextBottomMobile,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: VUpNext.maxWidthOf(context),
                        ),
                        child: VUpNext(
                          countdownLabel: l10n.upNextCountdown(_countdown),
                          title: upNextTitle(l10n, next),
                          image: ref.watch(posterImageProvider)(next.thumbnail),
                          playLabel: l10n.upNextPlayNow,
                          cancelLabel: l10n.actionCancel,
                          autofocus: true,
                          playFocusNode: _upNextNode,
                          onPlay: _playUpNext,
                          onCancel: _cancelUpNext,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Panneau ouvert au-dessus des commandes.
enum _Panel { none, tracks, episodes }
