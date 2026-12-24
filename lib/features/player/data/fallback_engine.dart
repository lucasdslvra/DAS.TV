import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/utils/app_log.dart';
import '../domain/player_service.dart';
import 'player_engine.dart';

/// [PlayerEngine] qui lit avec [primary], et passe à un second moteur quand
/// [primary] ne sait pas lire le format (T12, ADR 0035).
///
/// Le second moteur n'est créé qu'au premier besoin. Un flux déjà refusé
/// par [primary] s'ouvre ensuite directement avec le second, jusqu'à la
/// fermeture de l'app.
final class FallbackEngine implements PlayerEngine {
  FallbackEngine({required this.primary, required this._createSecondary}) {
    _attach(primary);
  }

  final PlayerEngine primary;
  final PlayerEngine Function() _createSecondary;
  PlayerEngine? _secondary;

  /// Second moteur, s'il a déjà servi.
  PlayerEngine? get secondary => _secondary;

  late final ValueNotifier<PlayerEngine> _active = ValueNotifier(primary);

  /// Moteur en cours, pour choisir la surface vidéo.
  ValueListenable<PlayerEngine> get active => _active;

  final Set<Uri> _refused = {};

  /// Tout lire avec le second moteur (comparaison des deux lecteurs).
  bool get forceSecondary => _forceSecondary;
  bool _forceSecondary = false;

  PlayableMedia? _media;
  bool _play = true;
  Duration _lastPosition = Duration.zero;
  double _volume = 1;

  final List<StreamSubscription<Object?>> _subscriptions = [];
  final _playing = StreamController<bool>.broadcast();
  final _buffering = StreamController<bool>.broadcast();
  final _completed = StreamController<bool>.broadcast();
  final _errors = StreamController<PlayerFailureKind>.broadcast();
  final _fatalErrors = StreamController<PlayerFailureKind>.broadcast();
  final _position = StreamController<Duration>.broadcast();
  final _buffer = StreamController<Duration>.broadcast();
  final _duration = StreamController<Duration?>.broadcast();
  final _tracks = StreamController<MediaTracks>.broadcast();

  @override
  Stream<bool> get playing => _playing.stream;
  @override
  Stream<bool> get buffering => _buffering.stream;
  @override
  Stream<bool> get completed => _completed.stream;
  @override
  Stream<PlayerFailureKind> get errors => _errors.stream;
  @override
  Stream<PlayerFailureKind> get fatalErrors => _fatalErrors.stream;
  @override
  Stream<Duration> get position => _position.stream;
  @override
  Stream<Duration> get buffer => _buffer.stream;
  @override
  Stream<Duration?> get duration => _duration.stream;
  @override
  Stream<MediaTracks> get tracks => _tracks.stream;

  /// Relaie les événements de [engine] tant qu'il est le moteur en cours.
  void _attach(PlayerEngine engine) {
    void relay<T>(Stream<T> source, void Function(T value) add) {
      _subscriptions.add(
        source.listen((value) {
          if (identical(_active.value, engine)) add(value);
        }),
      );
    }

    relay(engine.playing, _playing.add);
    relay(engine.buffering, _buffering.add);
    relay(engine.completed, _completed.add);
    relay(engine.errors, (kind) => _onError(engine, kind, _errors));
    relay(engine.fatalErrors, (kind) => _onError(engine, kind, _fatalErrors));
    relay(engine.position, (value) {
      _lastPosition = value;
      _position.add(value);
    });
    relay(engine.buffer, _buffer.add);
    relay(engine.duration, _duration.add);
    relay(engine.tracks, _tracks.add);
  }

  void _onError(
    PlayerEngine engine,
    PlayerFailureKind kind,
    StreamController<PlayerFailureKind> out,
  ) {
    final media = _media;
    if (identical(engine, primary) &&
        kind == PlayerFailureKind.unsupported &&
        media != null) {
      AppLog.info('Lecteur : format refusé, passage au second moteur');
      _refused.add(media.url);
      unawaited(_reopen(media, out));
      return;
    }
    out.add(kind);
  }

  /// Rouvre [media] là où il en était, avec le moteur qui convient.
  Future<void> _reopen(
    PlayableMedia media,
    StreamController<PlayerFailureKind> out,
  ) async {
    try {
      await open(
        media,
        play: _play,
        start: media.isLive || _lastPosition == Duration.zero
            ? null
            : _lastPosition,
      );
    } on Object {
      if (!out.isClosed) out.add(PlayerFailureKind.unsupported);
    }
  }

  /// Force ou non le second moteur, et rouvre le flux en cours.
  Future<void> setForceSecondary(bool value) async {
    if (_forceSecondary == value) return;
    _forceSecondary = value;
    final media = _media;
    if (media != null) await _reopen(media, _errors);
  }

  @override
  Future<void> open(
    PlayableMedia media, {
    required bool play,
    Duration? start,
  }) async {
    _media = media;
    _play = play;
    _lastPosition = start ?? Duration.zero;
    final useSecondary = _forceSecondary || _refused.contains(media.url);
    final PlayerEngine next;
    if (useSecondary) {
      var engine = _secondary;
      if (engine == null) {
        engine = _secondary = _createSecondary();
        _attach(engine);
        await engine.setVolume(_volume);
      }
      next = engine;
    } else {
      next = primary;
    }
    final previous = _active.value;
    if (!identical(previous, next)) {
      // Changé avant l'arrêt : la fin du précédent n'est pas relayée.
      _active.value = next;
      await previous.stop();
      // Une autre ouverture ou un arrêt a eu lieu entre temps.
      if (!identical(_media, media) || !identical(_active.value, next)) return;
    }
    await next.open(media, play: _play, start: start);
  }

  @override
  Future<void> play() {
    _play = true;
    return _active.value.play();
  }

  @override
  Future<void> pause() {
    _play = false;
    return _active.value.pause();
  }

  @override
  Future<void> stop() {
    _media = null;
    return _active.value.stop();
  }

  @override
  Future<void> seek(Duration position) => _active.value.seek(position);

  @override
  Future<void> selectAudioTrack(String trackId) =>
      _active.value.selectAudioTrack(trackId);

  @override
  Future<void> selectSubtitleTrack(String? trackId) =>
      _active.value.selectSubtitleTrack(trackId);

  @override
  Future<void> setVolume(double volume) async {
    _volume = volume;
    await primary.setVolume(volume);
    await _secondary?.setVolume(volume);
  }

  @override
  Future<void> dispose() async {
    _media = null;
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await primary.dispose();
    await _secondary?.dispose();
    _active.dispose();
    await Future.wait([
      _playing.close(),
      _buffering.close(),
      _completed.close(),
      _errors.close(),
      _fatalErrors.close(),
      _position.close(),
      _buffer.close(),
      _duration.close(),
      _tracks.close(),
    ]);
  }
}
