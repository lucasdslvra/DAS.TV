import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/network_provider.dart';
import '../../../core/network/source_headers.dart';
import '../../../core/utils/app_log.dart';
import '../../channels/domain/channel.dart';
import '../../channels/domain/stream_locator.dart';
import '../../channels/presentation/channels_providers.dart';
import '../../settings/presentation/settings_providers.dart';
import '../domain/audio_language.dart';
import '../domain/live_queue.dart';
import '../domain/player_service.dart';
import 'player_providers.dart';

/// État du lecteur direct.
final class LivePlayerState {
  const LivePlayerState({
    this.queue,
    this.playback = PlaybackState.idle,
    this.tracks = MediaTracks.empty,
    this.muted = false,
  });

  /// File de zapping ; `null` : rien en lecture.
  final LiveQueue? queue;
  final PlaybackState playback;
  final MediaTracks tracks;
  final bool muted;

  Channel? get channel => queue?.current;

  LivePlayerState copyWith({
    PlaybackState? playback,
    MediaTracks? tracks,
    bool? muted,
  }) => LivePlayerState(
    queue: queue,
    playback: playback ?? this.playback,
    tracks: tracks ?? this.tracks,
    muted: muted ?? this.muted,
  );

  LivePlayerState withQueue(LiveQueue? queue) => LivePlayerState(
    queue: queue,
    playback: playback,
    tracks: queue == null ? MediaTracks.empty : tracks,
    muted: muted,
  );
}

/// Lecteur direct de l'app, partagé par l'aperçu PC et le plein écran.
final livePlayerProvider =
    NotifierProvider<LivePlayerController, LivePlayerState>(
      LivePlayerController.new,
    );

/// Lance les chaînes, zappe dans la liste d'origine, applique la langue
/// audio préférée et écrit l'historique (US02).
///
/// La reconnexion (3 essais à 1 s, 2 s puis 4 s, ADR 0008) est faite par le
/// [PlayerService] : le contrôleur en relaie l'état, et [retry] relance la
/// chaîne après l'échec.
class LivePlayerController extends Notifier<LivePlayerState> {
  late PlayerService _service;

  /// L'historique de la chaîne courante est déjà écrit.
  bool _recorded = false;

  /// La langue audio préférée reste à appliquer à la chaîne courante.
  bool _audioPending = false;

  /// Échec constaté sans le lecteur (URL illisible) : les états du lecteur,
  /// arrêté, ne le remplacent pas.
  bool _localFailure = false;

  /// Langue audio préférée, fixée au lancement d'une liste.
  String? _preferredLanguage;

  /// Numéro de la dernière ouverture : une URL trouvée trop tard (zapping
  /// rapide) n'est pas lancée.
  int _generation = 0;

  @override
  LivePlayerState build() {
    _service = ref.watch(playerServiceProvider);
    final subscriptions = [
      _service.states.listen(_onPlayback),
      _service.trackChanges.listen(_onTracks),
    ];
    ref.onDispose(() {
      for (final subscription in subscriptions) {
        unawaited(subscription.cancel());
      }
    });
    return LivePlayerState(
      playback: _service.state,
      tracks: _service.tracks,
      muted: _service.muted,
    );
  }

  /// Lance `channels[index]`, la liste servant au zapping.
  ///
  /// [appLanguage] : langue de l'app, langue audio préférée par défaut
  /// (US15).
  Future<void> start(
    List<Channel> channels,
    int index, {
    required String appLanguage,
  }) {
    _preferredLanguage =
        ref.read(settingsControllerProvider).audioLanguage ?? appLanguage;
    return _open(LiveQueue(channels, index: index));
  }

  Future<void> next() => _zap((queue) => queue.next());
  Future<void> previous() => _zap((queue) => queue.previous());

  /// Lance `channels[index]` de la file courante (liste des chaînes du
  /// lecteur TV, TV-11). Sans effet sur la chaîne déjà lancée.
  Future<void> playAt(int index) async {
    final queue = state.queue;
    if (queue == null || index == queue.index) return;
    await _open(LiveQueue(queue.channels, index: index));
  }

  /// Pause pendant la lecture, sinon reprise (ou relance après un échec).
  Future<void> togglePause() {
    final playback = state.playback;
    if (playback.status == PlaybackStatus.failed) return retry();
    return playback.isActive ? _service.pause() : _service.play();
  }

  /// Relance la chaîne courante (bouton « Réessayer »).
  Future<void> retry() async {
    final queue = state.queue;
    if (queue != null) await _open(queue);
  }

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

  /// Arrête la lecture et oublie la file. Sans effet si le conteneur est
  /// déjà libéré (fermeture de l'app) : le lecteur l'est avec lui.
  Future<void> close() async {
    if (!ref.mounted) return;
    _generation++;
    _audioPending = false;
    _localFailure = false;
    state = state.withQueue(null);
    await _service.stop();
  }

  Future<void> _zap(LiveQueue Function(LiveQueue queue) move) async {
    final queue = state.queue;
    if (queue == null || !queue.canZap) return;
    await _open(move(queue));
  }

  Future<void> _open(LiveQueue queue) async {
    _recorded = false;
    _audioPending = true;
    _localFailure = false;
    state = LivePlayerState(
      queue: queue,
      playback: state.playback,
      muted: state.muted,
    );
    final channel = queue.current;
    final generation = ++_generation;
    final LocatedStream located;
    try {
      // URL Xtream reconstruite avec les identifiants du coffre (US05).
      located = await ref.read(streamLocatorProvider).locate(channel.key);
    } on StreamLocateException catch (error) {
      if (generation != _generation || !ref.mounted) return;
      // URL illisible ou identifiants manquants : échec affiché, sans
      // plantage.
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
    // Zapping rapide : une chaîne plus récente a été demandée entre temps.
    if (generation != _generation || !ref.mounted) return;
    // En-têtes : chaîne, puis source (déjà fusionnés par le dépôt), puis
    // réglage par défaut (décision US02).
    final headers = ref
        .read(defaultHeadersProvider)
        .overriddenBy(
          SourceHeaders(userAgent: channel.userAgent, referer: channel.referer),
        );
    // Mémoire tampon lue à chaque ouverture : un changement vaut dès la
    // lecture suivante (US15).
    final bufferSeconds = ref.read(settingsControllerProvider).bufferSeconds;
    await _service.open(
      PlayableMedia(
        url: located.url,
        userAgent: headers.userAgent,
        referer: headers.referer,
        buffer: Duration(seconds: bufferSeconds),
      ),
    );
  }

  void _onPlayback(PlaybackState playback) {
    if (!ref.mounted || _localFailure) return;
    state = state.copyWith(playback: playback);
    final channel = state.channel;
    // Historique à la première image : un zapping rapide ou une chaîne
    // morte n'occupent pas les 50 places (décision US02).
    if (playback.status == PlaybackStatus.playing &&
        channel != null &&
        !_recorded) {
      _recorded = true;
      unawaited(_record(channel));
    }
  }

  Future<void> _record(Channel channel) async {
    try {
      await ref
          .read(historyRepositoryProvider)
          .recordView(channel.key, at: DateTime.now().toUtc());
    } on Object catch (error) {
      AppLog.warning(
        'Historique de lecture non enregistré',
        error: error,
        secrets: [channel.streamUrl],
      );
    }
  }

  Future<void> _onTracks(MediaTracks tracks) async {
    if (!ref.mounted) return;
    state = state.copyWith(tracks: tracks);
    if (!_audioPending || tracks.audio.isEmpty) return;
    _audioPending = false;
    final track = preferredAudioTrack(tracks.audio, _preferredLanguage);
    if (track != null && track.id != tracks.selectedAudioId) {
      await _service.selectAudioTrack(track.id);
    }
  }
}
