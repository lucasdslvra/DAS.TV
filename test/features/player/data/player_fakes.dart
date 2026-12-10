import 'dart:async';

import 'package:dastv/features/player/data/engine_player_service.dart';
import 'package:dastv/features/player/data/player_engine.dart';
import 'package:dastv/features/player/data/wakelock.dart';
import 'package:dastv/features/player/domain/player_service.dart';

/// Ouverture demandée au moteur.
typedef EngineOpen = ({PlayableMedia media, bool play, Duration? start});

/// Moteur factice : les tests pilotent ses flux à la main.
final class FakePlayerEngine implements PlayerEngine {
  final _playing = StreamController<bool>.broadcast(sync: true);
  final _buffering = StreamController<bool>.broadcast(sync: true);
  final _completed = StreamController<bool>.broadcast(sync: true);
  final _errors = StreamController<PlayerFailureKind>.broadcast(sync: true);
  final _fatalErrors = StreamController<PlayerFailureKind>.broadcast(
    sync: true,
  );
  final _position = StreamController<Duration>.broadcast(sync: true);
  final _duration = StreamController<Duration?>.broadcast(sync: true);
  final _tracks = StreamController<MediaTracks>.broadcast(sync: true);

  final List<EngineOpen> opens = [];
  int stops = 0;
  int disposes = 0;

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
  Stream<Duration?> get duration => _duration.stream;
  @override
  Stream<Duration> get buffer => const Stream.empty();
  @override
  Stream<MediaTracks> get tracks => _tracks.stream;

  /// Simule un flux qui démarre : lecture, données reçues, image qui avance.
  void startPlayback({Duration from = Duration.zero}) {
    _playing.add(true);
    _buffering.add(false);
    _position.add(from);
    _position.add(from + const Duration(seconds: 1));
  }

  void emitPosition(Duration value) => _position.add(value);
  void emitBuffering(bool value) => _buffering.add(value);
  void emitPlaying(bool value) => _playing.add(value);
  void emitError([PlayerFailureKind kind = PlayerFailureKind.network]) =>
      _errors.add(kind);
  void emitFatalError([
    PlayerFailureKind kind = PlayerFailureKind.unsupported,
  ]) => _fatalErrors.add(kind);
  void emitCompleted() => _completed.add(true);
  void emitTracks(MediaTracks value) => _tracks.add(value);

  /// Pistes demandées par `selectAudioTrack` et `selectSubtitleTrack`.
  final List<String> audioSelections = [];
  final List<String?> subtitleSelections = [];

  @override
  Future<void> open(
    PlayableMedia media, {
    required bool play,
    Duration? start,
  }) async {
    opens.add((media: media, play: play, start: start));
    if (play) _playing.add(true);
    _buffering.add(true);
  }

  @override
  Future<void> play() async => _playing.add(true);
  @override
  Future<void> pause() async => _playing.add(false);
  @override
  Future<void> stop() async {
    stops++;
    _playing.add(false);
    _buffering.add(false);
  }

  @override
  Future<void> seek(Duration position) async => _position.add(position);
  @override
  Future<void> selectAudioTrack(String trackId) async =>
      audioSelections.add(trackId);
  @override
  Future<void> selectSubtitleTrack(String? trackId) async =>
      subtitleSelections.add(trackId);
  final List<double> volumes = [];
  @override
  Future<void> setVolume(double volume) async => volumes.add(volume);
  @override
  Future<void> dispose() async => disposes++;
}

/// Wakelock factice : enregistre chaque appel.
final class FakeWakelock implements Wakelock {
  final List<bool> calls = [];

  bool get enabled => calls.isNotEmpty && calls.last;

  @override
  Future<void> setEnabled({required bool enabled}) async => calls.add(enabled);
}

/// Horloge simulée : chaque attente reste en suspens jusqu'à [release].
final class FakeDelays {
  final List<(Duration, Completer<void>)> _pending = [];

  /// Toutes les attentes demandées, dans l'ordre.
  final List<Duration> requested = [];

  Future<void> call(Duration duration) {
    final completer = Completer<void>();
    requested.add(duration);
    _pending.add((duration, completer));
    return completer.future;
  }

  List<Duration> get pending => [for (final (d, _) in _pending) d];

  /// Termine toutes les attentes de [duration] en cours.
  Future<void> release(Duration duration) async {
    final due = [
      for (final entry in _pending)
        if (entry.$1 == duration) entry,
    ];
    if (due.isEmpty) throw StateError('Aucune attente de $duration en cours');
    for (final entry in due) {
      _pending.remove(entry);
      entry.$2.complete();
    }
    await flush();
  }
}

/// Laisse s'exécuter les microtâches et futures en attente.
Future<void> flush() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

/// Erreur du moteur confirmée : émise, puis délai de grâce écoulé sans image.
Future<void> failAndConfirm(
  FakePlayerEngine engine,
  FakeDelays delays, [
  PlayerFailureKind kind = PlayerFailureKind.network,
]) async {
  engine.emitError(kind);
  await flush();
  await delays.release(EnginePlayerService.defaultErrorGrace);
}
