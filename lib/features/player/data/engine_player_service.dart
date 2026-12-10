import 'dart:async';

import '../domain/player_service.dart';
import 'player_engine.dart';
import 'wakelock.dart';

/// Attente injectable : `Future.delayed` en production, simulée en test.
typedef Delay = Future<void> Function(Duration duration);

Future<void> _realDelay(Duration duration) => Future<void>.delayed(duration);

/// Phase interne, plus fine que [PlaybackStatus].
enum _Phase { idle, opening, reconnecting, running, paused, ended, failed }

/// [PlayerService] au-dessus d'un [PlayerEngine] : reconnexion, délai de
/// démarrage et wakelock, indépendamment du moteur.
///
/// Reconnexion : comptent comme une coupure la fin d'un direct en cours de
/// lecture, une image figée plus de [stallTimeout], et une erreur (ou une fin
/// de flux avant la première image) suivie de [errorGrace] sans image qui
/// avance. Le délai de grâce écarte les erreurs sans gravité que libmpv
/// signale pendant l'ouverture (tentative IPv6 avant IPv4, par exemple). Le
/// service attend alors [retryDelays] (1 s, 2 s, 4 s) avant chaque nouvelle
/// tentative, puis échoue en [PlayerFailureKind.network]. Une lecture qui
/// repart remet le compteur à zéro. Une erreur pendant une lecture fluide est
/// ignorée.
///
/// Wakelock : actif tant que [PlaybackState.isActive], coupé sinon et à la
/// libération.
class EnginePlayerService implements PlayerService {
  EnginePlayerService({
    required PlayerEngine engine,
    required this._wakelock,
    this._delay = _realDelay,
    this.retryDelays = defaultRetryDelays,
    this.stallTimeout = defaultStallTimeout,
    this.errorGrace = defaultErrorGrace,
  }) : _engine = engine {
    _subscriptions = [
      engine.playing.listen((value) {
        _enginePlaying = value;
        _sync();
      }),
      engine.buffering.listen((value) {
        _engineBuffering = value;
        _sync();
      }),
      engine.completed.listen((value) {
        if (value) _onCompleted();
      }),
      engine.errors.listen(_onError),
      engine.fatalErrors.listen(_onFatalError),
      engine.position.listen(_onPosition),
      engine.buffer.listen((value) {
        if (_disposed) return;
        _buffered = value;
        _bufferedPositions.add(value);
      }),
      engine.duration.listen((value) {
        _duration = value;
        _durations.add(value);
      }),
      engine.tracks.listen((value) {
        _tracks = value;
        _trackChanges.add(value);
      }),
    ];
  }

  /// Délais avant chaque tentative de reconnexion, un par tentative
  /// ([maxReconnectAttempts]).
  static const List<Duration> defaultRetryDelays = [
    Duration(seconds: 1),
    Duration(seconds: 2),
    Duration(seconds: 4),
  ];

  /// Durée sans image au-delà de laquelle le flux est considéré coupé.
  static const Duration defaultStallTimeout = Duration(seconds: 15);

  /// Délai laissé au flux pour montrer une image après une erreur.
  static const Duration defaultErrorGrace = Duration(seconds: 5);

  final List<Duration> retryDelays;
  final Duration stallTimeout;
  final Duration errorGrace;

  final PlayerEngine _engine;
  final Wakelock _wakelock;
  final Delay _delay;
  late final List<StreamSubscription<Object?>> _subscriptions;

  final _states = StreamController<PlaybackState>.broadcast();
  final _failures = StreamController<PlayerFailure>.broadcast();
  final _positions = StreamController<Duration>.broadcast();
  final _bufferedPositions = StreamController<Duration>.broadcast();
  final _durations = StreamController<Duration?>.broadcast();
  final _trackChanges = StreamController<MediaTracks>.broadcast();

  PlaybackState _state = PlaybackState.idle;
  Duration _position = Duration.zero;
  Duration _buffered = Duration.zero;
  Duration? _duration;
  MediaTracks _tracks = MediaTracks.empty;

  PlayableMedia? _media;
  _Phase _phase = _Phase.idle;
  PlayerFailure? _failure;
  bool _enginePlaying = false;
  bool _engineBuffering = false;

  /// Une image a avancé depuis la dernière ouverture.
  bool _started = false;

  /// Première position reçue depuis la dernière ouverture.
  Duration? _openPosition;

  int _attempt = 0;
  bool _waitingRetry = false;

  /// Erreur reçue, en attente de confirmation après [errorGrace].
  PlayerFailureKind? _suspectKind;

  /// Valeur de [_stallToken] pour laquelle une vérification est en attente.
  int? _suspectToken;

  /// Incrémenté par toute action qui annule une reconnexion en attente.
  int _epoch = 0;

  /// Incrémenté à chaque changement d'état : le chien de garde ne se déclenche
  /// que si l'état n'a pas bougé pendant [stallTimeout].
  int _stallToken = 0;

  bool _wakelockOn = false;
  bool _disposed = false;

  @override
  PlaybackState get state => _state;
  @override
  Stream<PlaybackState> get states => _states.stream;
  @override
  Stream<PlayerFailure> get failures => _failures.stream;
  @override
  Duration get position => _position;
  @override
  Stream<Duration> get positions => _positions.stream;
  @override
  Duration get buffered => _buffered;
  @override
  Stream<Duration> get bufferedPositions => _bufferedPositions.stream;
  @override
  Duration? get duration => _duration;
  @override
  Stream<Duration?> get durations => _durations.stream;
  @override
  MediaTracks get tracks => _tracks;
  @override
  Stream<MediaTracks> get trackChanges => _trackChanges.stream;

  @override
  Future<void> open(
    PlayableMedia media, {
    bool autoplay = true,
    Duration? start,
  }) async {
    final epoch = ++_epoch;
    _media = media;
    _attempt = 0;
    _waitingRetry = false;
    _failure = null;
    _resetProgress();
    _phase = autoplay ? _Phase.opening : _Phase.paused;
    _sync();
    try {
      await _engine.open(media, play: autoplay, start: start);
    } on Object {
      if (epoch == _epoch && autoplay) _handleFailure();
    }
  }

  @override
  Future<void> play() async {
    final media = _media;
    if (media == null || _disposed) return;
    if (_phase == _Phase.failed || _phase == _Phase.ended) {
      return open(media);
    }
    _phase = _started ? _Phase.running : _Phase.opening;
    _sync();
    await _engine.play();
  }

  @override
  Future<void> pause() async {
    if (_media == null || _disposed) return;
    _epoch++;
    _waitingRetry = false;
    _phase = _Phase.paused;
    _sync();
    await _engine.pause();
  }

  @override
  Future<void> stop() async {
    if (_disposed) return;
    _epoch++;
    _media = null;
    _attempt = 0;
    _waitingRetry = false;
    _failure = null;
    _phase = _Phase.idle;
    _sync();
    await _engine.stop();
  }

  @override
  Future<void> seek(Duration position) => _engine.seek(position);

  @override
  Future<void> selectAudioTrack(String trackId) =>
      _engine.selectAudioTrack(trackId);

  @override
  Future<void> selectSubtitleTrack(String? trackId) =>
      _engine.selectSubtitleTrack(trackId);

  @override
  bool get muted => _muted;
  bool _muted = false;

  @override
  Future<void> setMuted(bool muted) {
    _muted = muted;
    return _engine.setVolume(muted ? 0 : 1);
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _epoch++;
    _stallToken++;
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    if (_wakelockOn) {
      _wakelockOn = false;
      await _wakelock.setEnabled(enabled: false);
    }
    await _engine.dispose();
    await Future.wait([
      _states.close(),
      _failures.close(),
      _positions.close(),
      _bufferedPositions.close(),
      _durations.close(),
      _trackChanges.close(),
    ]);
  }

  void _resetProgress() {
    _started = false;
    _openPosition = null;
    _suspectKind = null;
  }

  void _onPosition(Duration value) {
    if (_disposed) return;
    _position = value;
    _positions.add(value);
    final waiting = _phase == _Phase.opening || _phase == _Phase.reconnecting;
    if (_started || !waiting || _waitingRetry || !_enginePlaying) return;
    final base = _openPosition;
    if (base == null) {
      _openPosition = value;
    } else if (value > base) {
      _started = true;
      _attempt = 0;
      _phase = _Phase.running;
      _sync();
    }
  }

  void _onError(PlayerFailureKind kind) {
    if (_media == null || _waitingRetry || _disposed) return;
    switch (_phase) {
      case _Phase.idle || _Phase.paused || _Phase.ended || _Phase.failed:
        return;
      case _Phase.running:
        // Erreur pendant une lecture fluide : la vraie coupure se manifestera
        // par une fin de flux ou une image figée.
        if (_state.status == PlaybackStatus.playing) return;
        _suspect(kind);
      case _Phase.opening || _Phase.reconnecting:
        _suspect(kind);
    }
  }

  /// Erreur définitive (ADR 0014) : échec immédiat, sans reconnexion, même
  /// si le son joue déjà.
  void _onFatalError(PlayerFailureKind kind) {
    if (_media == null || _disposed) return;
    if (_phase == _Phase.idle || _phase == _Phase.failed) return;
    _fail(PlayerFailure(kind));
  }

  /// Erreur à confirmer : si aucune image n'avance pendant [errorGrace]
  /// (l'état n'a pas changé), c'est une coupure.
  void _suspect(PlayerFailureKind kind) {
    if (_suspectKind != PlayerFailureKind.unsupported) _suspectKind = kind;
    final token = _stallToken;
    if (_suspectToken == token) return;
    _suspectToken = token;
    unawaited(
      _delay(errorGrace).then((_) {
        if (token != _stallToken) return;
        _suspectToken = null;
        if (_media == null || _waitingRetry || _disposed) return;
        if (_state.status == PlaybackStatus.playing) return;
        if (_suspectKind == PlayerFailureKind.unsupported &&
            _attempt == 0 &&
            _phase == _Phase.opening) {
          _fail(const PlayerFailure(PlayerFailureKind.unsupported));
        } else {
          _handleFailure();
        }
      }),
    );
  }

  void _onCompleted() {
    final media = _media;
    if (media == null || _waitingRetry || _disposed) return;
    switch (_phase) {
      case _Phase.opening || _Phase.reconnecting:
        // Fin avant la première image : échec de chargement probable.
        _suspect(PlayerFailureKind.network);
      case _Phase.running:
        if (media.isLive) {
          _handleFailure();
        } else {
          _phase = _Phase.ended;
          _sync();
        }
      case _Phase.idle || _Phase.paused || _Phase.ended || _Phase.failed:
        return;
    }
  }

  void _onStall() {
    if (_media == null || _waitingRetry || _disposed) return;
    _handleFailure();
  }

  /// Coupure : nouvelle tentative après le délai suivant, ou échec si les
  /// [retryDelays] sont épuisés.
  void _handleFailure() {
    final media = _media;
    if (media == null || _disposed) return;
    if (_attempt >= retryDelays.length) {
      _fail(const PlayerFailure(PlayerFailureKind.network));
      return;
    }
    _attempt++;
    final epoch = ++_epoch;
    final resumeAt = media.isLive ? null : _position;
    _waitingRetry = true;
    _phase = _Phase.reconnecting;
    _resetProgress();
    _sync();
    unawaited(_retry(media, epoch, retryDelays[_attempt - 1], resumeAt));
  }

  Future<void> _retry(
    PlayableMedia media,
    int epoch,
    Duration wait,
    Duration? resumeAt,
  ) async {
    await _delay(wait);
    if (epoch != _epoch || _disposed) return;
    _waitingRetry = false;
    _resetProgress();
    try {
      await _engine.open(media, play: true, start: resumeAt);
    } on Object {
      if (epoch == _epoch && !_waitingRetry) _handleFailure();
      return;
    }
    if (epoch == _epoch && !_waitingRetry && _phase == _Phase.reconnecting) {
      _armWatchdog();
    }
  }

  void _fail(PlayerFailure failure) {
    _epoch++;
    _waitingRetry = false;
    _failure = failure;
    _phase = _Phase.failed;
    _sync();
    _failures.add(failure);
    unawaited(_engine.stop());
  }

  /// Recalcule l'état public et notifie s'il a changé.
  void _sync() {
    if (_disposed) return;
    final next = switch (_phase) {
      _Phase.idle => PlaybackState.idle,
      _Phase.opening => const PlaybackState(status: PlaybackStatus.opening),
      _Phase.reconnecting => PlaybackState(
        status: PlaybackStatus.reconnecting,
        reconnectAttempt: _attempt,
      ),
      _Phase.running => PlaybackState(
        status: _engineBuffering
            ? PlaybackStatus.buffering
            : _enginePlaying
            ? PlaybackStatus.playing
            : PlaybackStatus.paused,
      ),
      _Phase.paused => const PlaybackState(status: PlaybackStatus.paused),
      _Phase.ended => const PlaybackState(status: PlaybackStatus.ended),
      _Phase.failed => PlaybackState(
        status: PlaybackStatus.failed,
        failure: _failure,
      ),
    };
    if (next == _state) return;
    _state = next;
    _states.add(next);
    _syncWakelock();
    _stallToken++;
    final stallProne =
        next.status == PlaybackStatus.opening ||
        next.status == PlaybackStatus.buffering;
    if (stallProne) _armWatchdog();
  }

  void _armWatchdog() {
    final token = ++_stallToken;
    unawaited(
      _delay(stallTimeout).then((_) {
        if (token == _stallToken) _onStall();
      }),
    );
  }

  void _syncWakelock() {
    final wanted = _state.isActive;
    if (wanted == _wakelockOn) return;
    _wakelockOn = wanted;
    unawaited(_wakelock.setEnabled(enabled: wanted));
  }
}
