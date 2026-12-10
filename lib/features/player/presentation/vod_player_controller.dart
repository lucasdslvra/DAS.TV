import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/network_provider.dart';
import '../../../core/network/source_headers.dart';
import '../../../core/utils/app_log.dart';
import '../../channels/domain/stream_locator.dart';
import '../../channels/presentation/channels_providers.dart';
import '../../settings/presentation/settings_providers.dart';
import '../../vod/domain/playback_progress.dart';
import '../../vod/domain/series.dart';
import '../../vod/presentation/vod_providers.dart';
import '../domain/audio_language.dart';
import '../domain/player_service.dart';
import 'live_player_controller.dart';
import 'player_providers.dart';

/// Saut des boutons −10 s / +10 s et des flèches ← → (PC-12, MO-12).
const Duration vodSeekStep = Duration(seconds: 10);

/// État du lecteur des films (US06) et des épisodes (US07).
final class VodPlayerState {
  const VodPlayerState({
    this.item,
    this.episodes = const [],
    this.playback = PlaybackState.idle,
    this.tracks = MediaTracks.empty,
    this.muted = false,
    this.position = Duration.zero,
    this.duration,
    this.buffered = Duration.zero,
  });

  /// Film ou épisode en lecture ; `null` : rien en lecture.
  final VodPlayable? item;

  /// Épisodes de la série de l'épisode en lecture, dans l'ordre ; vide pour
  /// un film.
  final List<Episode> episodes;
  final PlaybackState playback;
  final MediaTracks tracks;
  final bool muted;
  final Duration position;

  /// `null` tant que le moteur ne la connaît pas.
  final Duration? duration;
  final Duration buffered;

  /// Épisode en lecture ; `null` pour un film.
  Episode? get episode => switch (item) {
    final Episode episode => episode,
    _ => null,
  };

  /// Épisode qui suit celui en lecture ; `null` pour un film ou après le
  /// dernier épisode.
  Episode? get nextEpisode {
    final current = episode;
    return current == null ? null : episodes.after(current);
  }

  VodPlayerState copyWith({
    PlaybackState? playback,
    MediaTracks? tracks,
    bool? muted,
    Duration? position,
    Duration? Function()? duration,
    Duration? buffered,
  }) => VodPlayerState(
    item: item,
    episodes: episodes,
    playback: playback ?? this.playback,
    tracks: tracks ?? this.tracks,
    muted: muted ?? this.muted,
    position: position ?? this.position,
    duration: duration == null ? this.duration : duration(),
    buffered: buffered ?? this.buffered,
  );
}

/// Lecteur des films, sur le lecteur unique de l'app ([playerServiceProvider]).
final vodPlayerProvider = NotifierProvider<VodPlayerController, VodPlayerState>(
  VodPlayerController.new,
);

/// Lance un film ou un épisode, avance, recule et applique la langue audio
/// préférée (US06, US07).
///
/// Le lecteur est partagé avec le direct : lancer un film arrête d'abord la
/// chaîne en cours (aperçu PC compris).
///
/// La position est enregistrée toutes les 10 s, à la fin de la lecture et à
/// la fermeture (RG9). [start] reprend un contenu entamé à sa position
/// (US08).
class VodPlayerController extends Notifier<VodPlayerState> {
  late PlayerService _service;

  /// La langue audio préférée reste à appliquer au film courant.
  bool _audioPending = false;

  /// Échec constaté sans le lecteur (URL illisible) : les états du lecteur,
  /// arrêté, ne le remplacent pas.
  bool _localFailure = false;
  String? _preferredLanguage;
  int _generation = 0;
  Timer? _progressTimer;

  /// Dernière position enregistrée, pour ne pas réécrire la même.
  Duration? _savedPosition;

  @override
  VodPlayerState build() {
    _service = ref.watch(playerServiceProvider);
    final subscriptions = [
      _service.states.listen(_onPlayback),
      _service.trackChanges.listen(_onTracks),
      _service.positions.listen((value) {
        if (_owns) state = state.copyWith(position: value);
      }),
      _service.durations.listen((value) {
        if (_owns) state = state.copyWith(duration: () => value);
      }),
      _service.bufferedPositions.listen((value) {
        if (_owns) state = state.copyWith(buffered: value);
      }),
    ];
    ref.onDispose(() {
      _progressTimer?.cancel();
      for (final subscription in subscriptions) {
        unawaited(subscription.cancel());
      }
    });
    return VodPlayerState(muted: _service.muted);
  }

  /// Un film ou un épisode est en lecture : les événements du lecteur
  /// partagé le concernent.
  bool get _owns => ref.mounted && state.item != null;

  /// Lance [item] à [start], ou depuis le début. [episodes] : épisodes de
  /// sa série, dans l'ordre (épisode suivant, liste « Épisodes »).
  ///
  /// [appLanguage] : langue de l'app, langue audio préférée par défaut
  /// (US15).
  Future<void> start(
    VodPlayable item, {
    required String appLanguage,
    List<Episode> episodes = const [],
    Duration? start,
  }) async {
    _preferredLanguage =
        ref.read(settingsControllerProvider).audioLanguage ?? appLanguage;
    // Le direct cède le lecteur.
    if (ref.read(livePlayerProvider).queue != null) {
      await ref.read(livePlayerProvider.notifier).close();
    }
    if (!ref.mounted) return;
    await _open(
      item,
      episodes: episodes,
      start: start != null && start > Duration.zero ? start : null,
    );
  }

  /// Passe à [episode] de la même série (épisode suivant, liste
  /// « Épisodes ») ; la position de l'épisode quitté est enregistrée.
  Future<void> playEpisode(Episode episode) async {
    if (state.item == null) return;
    await _saveProgress();
    if (!ref.mounted) return;
    await _open(episode, episodes: state.episodes);
  }

  /// Pause pendant la lecture, sinon reprise (ou relance après un échec).
  Future<void> togglePause() {
    final playback = state.playback;
    if (playback.status == PlaybackStatus.failed) return retry();
    return playback.isActive ? _service.pause() : _service.play();
  }

  /// Relance le film ou l'épisode courant (bouton « Réessayer »), à la
  /// dernière position.
  Future<void> retry() async {
    final item = state.item;
    if (item == null) return;
    final position = state.position;
    await _open(
      item,
      episodes: state.episodes,
      start: position > Duration.zero ? position : null,
    );
  }

  /// Va à [position], bornée au film.
  Future<void> seekTo(Duration position) async {
    if (state.item == null) return;
    final duration = state.duration;
    var target = position < Duration.zero ? Duration.zero : position;
    if (duration != null && target > duration) target = duration;
    state = state.copyWith(position: target);
    await _service.seek(target);
  }

  /// Avance ([forward]) ou recule de [vodSeekStep].
  Future<void> seekBy({required bool forward}) => seekTo(
    forward ? state.position + vodSeekStep : state.position - vodSeekStep,
  );

  Future<void> selectAudioTrack(String trackId) =>
      _service.selectAudioTrack(trackId);

  /// Sous-titres [trackId], ou désactivés si `null`.
  Future<void> selectSubtitleTrack(String? trackId) =>
      _service.selectSubtitleTrack(trackId);

  Future<void> toggleMute() async {
    final muted = !state.muted;
    state = state.copyWith(muted: muted);
    await _service.setMuted(muted);
  }

  /// Enregistre la position, arrête la lecture et oublie le film ou
  /// l'épisode. Sans effet si le conteneur est déjà libéré (fermeture de
  /// l'app).
  Future<void> close() async {
    if (!ref.mounted) return;
    await _saveProgress();
    if (!ref.mounted) return;
    _generation++;
    _audioPending = false;
    _localFailure = false;
    _progressTimer?.cancel();
    _progressTimer = null;
    final hadItem = state.item != null;
    state = VodPlayerState(muted: state.muted);
    if (hadItem) await _service.stop();
  }

  /// Enregistre la position courante (RG9), si elle a changé depuis le
  /// dernier enregistrement. Une fin de lecture compte comme vue jusqu'au
  /// bout. Un échec est journalisé, sans gêner la lecture.
  Future<void> _saveProgress() async {
    final item = state.item;
    if (item == null || _localFailure) return;
    final duration = state.duration;
    final ended = state.playback.status == PlaybackStatus.ended;
    final position = ended && duration != null ? duration : state.position;
    if (position <= Duration.zero || position == _savedPosition) return;
    _savedPosition = position;
    try {
      await ref
          .read(playbackProgressRepositoryProvider)
          .save(item.key, position: position, duration: duration);
    } on Object catch (error) {
      AppLog.warning('Progression non enregistrée', error: error);
    }
  }

  Future<void> _open(
    VodPlayable item, {
    List<Episode> episodes = const [],
    Duration? start,
  }) async {
    _audioPending = true;
    _localFailure = false;
    _savedPosition = null;
    _progressTimer?.cancel();
    _progressTimer = Timer.periodic(
      progressSaveInterval,
      (_) => unawaited(_saveProgress()),
    );
    state = VodPlayerState(
      item: item,
      episodes: episodes,
      playback: const PlaybackState(status: PlaybackStatus.opening),
      muted: state.muted,
      position: start ?? Duration.zero,
      duration: item.duration,
    );
    final generation = ++_generation;
    final LocatedStream located;
    try {
      // URL Xtream reconstruite avec les identifiants du coffre (US05).
      located = await ref.read(streamLocatorProvider).locate(item.key);
    } on StreamLocateException catch (error) {
      if (generation != _generation || !ref.mounted) return;
      _localFailure = true;
      state = state.copyWith(
        playback: PlaybackState(
          status: PlaybackStatus.failed,
          failure: PlayerFailure(switch (error.failure) {
            StreamLocateFailure.unsupported => PlayerFailureKind.unsupported,
            StreamLocateFailure.credentialsMissing =>
              PlayerFailureKind.credentialsMissing,
          }),
        ),
      );
      await _service.stop();
      return;
    }
    if (generation != _generation || !ref.mounted) return;
    final headers = ref
        .read(defaultHeadersProvider)
        .overriddenBy(
          SourceHeaders(userAgent: item.userAgent, referer: item.referer),
        );
    final bufferSeconds = ref.read(settingsControllerProvider).bufferSeconds;
    await _service.open(
      PlayableMedia(
        url: located.url,
        userAgent: headers.userAgent,
        referer: headers.referer,
        isLive: false,
        buffer: Duration(seconds: bufferSeconds),
      ),
      start: start,
    );
  }

  void _onPlayback(PlaybackState playback) {
    if (!_owns || _localFailure) return;
    state = state.copyWith(playback: playback);
    // Fin de lecture : vue jusqu'au bout (RG9).
    if (playback.status == PlaybackStatus.ended) unawaited(_saveProgress());
  }

  Future<void> _onTracks(MediaTracks tracks) async {
    if (!_owns) return;
    state = state.copyWith(tracks: tracks);
    if (!_audioPending || tracks.audio.isEmpty) return;
    _audioPending = false;
    final track = preferredAudioTrack(tracks.audio, _preferredLanguage);
    if (track != null && track.id != tracks.selectedAudioId) {
      await _service.selectAudioTrack(track.id);
    }
  }
}
