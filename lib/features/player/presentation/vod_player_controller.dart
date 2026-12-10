import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/network_provider.dart';
import '../../../core/network/source_headers.dart';
import '../../channels/domain/stream_locator.dart';
import '../../channels/presentation/channels_providers.dart';
import '../../settings/presentation/settings_providers.dart';
import '../../vod/domain/movie.dart';
import '../domain/audio_language.dart';
import '../domain/player_service.dart';
import 'live_player_controller.dart';
import 'player_providers.dart';

/// Saut des boutons −10 s / +10 s et des flèches ← → (PC-12, MO-12).
const Duration vodSeekStep = Duration(seconds: 10);

/// État du lecteur des films (US06).
final class VodPlayerState {
  const VodPlayerState({
    this.movie,
    this.playback = PlaybackState.idle,
    this.tracks = MediaTracks.empty,
    this.muted = false,
    this.position = Duration.zero,
    this.duration,
    this.buffered = Duration.zero,
  });

  /// Film en lecture ; `null` : rien en lecture.
  final Movie? movie;
  final PlaybackState playback;
  final MediaTracks tracks;
  final bool muted;
  final Duration position;

  /// `null` tant que le moteur ne la connaît pas.
  final Duration? duration;
  final Duration buffered;

  VodPlayerState copyWith({
    PlaybackState? playback,
    MediaTracks? tracks,
    bool? muted,
    Duration? position,
    Duration? Function()? duration,
    Duration? buffered,
  }) => VodPlayerState(
    movie: movie,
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

/// Lance un film, avance, recule et applique la langue audio préférée
/// (US06).
///
/// Le lecteur est partagé avec le direct : lancer un film arrête d'abord la
/// chaîne en cours (aperçu PC compris). La progression (« Reprendre »)
/// arrive avec US08.
class VodPlayerController extends Notifier<VodPlayerState> {
  late PlayerService _service;

  /// La langue audio préférée reste à appliquer au film courant.
  bool _audioPending = false;

  /// Échec constaté sans le lecteur (URL illisible) : les états du lecteur,
  /// arrêté, ne le remplacent pas.
  bool _localFailure = false;
  String? _preferredLanguage;
  int _generation = 0;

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
      for (final subscription in subscriptions) {
        unawaited(subscription.cancel());
      }
    });
    return VodPlayerState(muted: _service.muted);
  }

  /// Un film est en lecture : les événements du lecteur partagé le
  /// concernent.
  bool get _owns => ref.mounted && state.movie != null;

  /// Lance [movie] depuis le début.
  ///
  /// [appLanguage] : langue de l'app, langue audio préférée par défaut
  /// (US15).
  Future<void> start(Movie movie, {required String appLanguage}) async {
    _preferredLanguage =
        ref.read(settingsControllerProvider).audioLanguage ?? appLanguage;
    // Le direct cède le lecteur.
    if (ref.read(livePlayerProvider).queue != null) {
      await ref.read(livePlayerProvider.notifier).close();
    }
    if (!ref.mounted) return;
    await _open(movie);
  }

  /// Pause pendant la lecture, sinon reprise (ou relance après un échec).
  Future<void> togglePause() {
    final playback = state.playback;
    if (playback.status == PlaybackStatus.failed) return retry();
    return playback.isActive ? _service.pause() : _service.play();
  }

  /// Relance le film courant (bouton « Réessayer »), à la dernière
  /// position.
  Future<void> retry() async {
    final movie = state.movie;
    if (movie == null) return;
    final position = state.position;
    await _open(movie, start: position > Duration.zero ? position : null);
  }

  /// Va à [position], bornée au film.
  Future<void> seekTo(Duration position) async {
    if (state.movie == null) return;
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

  /// Arrête la lecture et oublie le film. Sans effet si le conteneur est
  /// déjà libéré (fermeture de l'app).
  Future<void> close() async {
    if (!ref.mounted) return;
    _generation++;
    _audioPending = false;
    _localFailure = false;
    final hadMovie = state.movie != null;
    state = VodPlayerState(muted: state.muted);
    if (hadMovie) await _service.stop();
  }

  Future<void> _open(Movie movie, {Duration? start}) async {
    _audioPending = true;
    _localFailure = false;
    state = VodPlayerState(
      movie: movie,
      playback: const PlaybackState(status: PlaybackStatus.opening),
      muted: state.muted,
      position: start ?? Duration.zero,
      duration: movie.duration,
    );
    final generation = ++_generation;
    final LocatedStream located;
    try {
      // URL Xtream reconstruite avec les identifiants du coffre (US05).
      located = await ref.read(streamLocatorProvider).locate(movie.key);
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
          SourceHeaders(userAgent: movie.userAgent, referer: movie.referer),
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
