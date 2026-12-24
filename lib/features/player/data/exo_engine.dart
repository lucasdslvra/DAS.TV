import 'dart:async';

import 'package:flutter/services.dart';

import '../../../core/utils/app_log.dart';
import '../domain/player_service.dart';
import 'player_engine.dart';
import 'player_stats.dart';

/// Canal d'`ExoVideoPlayer.kt` (T12, ADR 0035).
const MethodChannel exoChannel = MethodChannel('dastv/exo');

/// [PlayerEngine] ExoPlayer (Media3), sur Android TV seulement.
///
/// La vidéo ne passe pas par Flutter : elle est affichée sous l'app, à
/// l'endroit donné par [setRect] (`ExoVideoView`).
final class ExoEngine implements PlayerEngine {
  ExoEngine({this.lowEnd = false, this._channel = exoChannel}) {
    _channel.setMethodCallHandler(_onCall);
  }

  /// Appareil faible : mémoire tampon de 32 Mo au lieu de 64 Mo.
  final bool lowEnd;
  final MethodChannel _channel;

  /// Numéro de l'ouverture courante : les événements des précédentes,
  /// arrivés après un zapping, sont ignorés.
  int _id = 0;
  bool _open = false;

  final _playing = StreamController<bool>.broadcast();
  final _buffering = StreamController<bool>.broadcast();
  final _completed = StreamController<bool>.broadcast();
  final _errors = StreamController<PlayerFailureKind>.broadcast();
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

  /// [PlayerFailureKind.unsupported] : format, son ou image que l'appareil
  /// ne sait pas lire avec ExoPlayer.
  @override
  Stream<PlayerFailureKind> get errors => _errors.stream;
  @override
  Stream<PlayerFailureKind> get fatalErrors => const Stream.empty();
  @override
  Stream<Duration> get position => _position.stream;
  @override
  Stream<Duration> get buffer => _buffer.stream;
  @override
  Stream<Duration?> get duration => _duration.stream;
  @override
  Stream<MediaTracks> get tracks => _tracks.stream;

  Future<void> _onCall(MethodCall call) async {
    if (call.method != 'event') return;
    final event = call.arguments as Map<Object?, Object?>;
    if (!_open || event['id'] != _id) return;
    final value = event['value'];
    switch (event['type']) {
      case 'playing':
        _playing.add(value! as bool);
      case 'buffering':
        _buffering.add(value! as bool);
      case 'completed':
        _completed.add(true);
      case 'position':
        _position.add(Duration(milliseconds: value! as int));
      case 'buffer':
        _buffer.add(Duration(milliseconds: value! as int));
      case 'duration':
        _duration.add(value is int ? Duration(milliseconds: value) : null);
      case 'tracks':
        _tracks.add(_parseTracks(value! as Map<Object?, Object?>));
      case 'error':
        final error = value! as Map<Object?, Object?>;
        AppLog.warning('Lecteur ExoPlayer : ${error['code']}');
        _errors.add(
          error['unsupported'] == true
              ? PlayerFailureKind.unsupported
              : PlayerFailureKind.network,
        );
    }
  }

  static MediaTracks _parseTracks(Map<Object?, Object?> value) {
    String? selected(String key) {
      for (final track in (value[key]! as List).cast<Map<Object?, Object?>>()) {
        if (track['selected'] == true) return track['id']! as String;
      }
      return null;
    }

    List<MediaTrack> list(String key, MediaTrackKind kind) => [
      for (final track in (value[key]! as List).cast<Map<Object?, Object?>>())
        MediaTrack(
          id: track['id']! as String,
          kind: kind,
          title: track['title'] as String?,
          language: track['language'] as String?,
        ),
    ];

    return MediaTracks(
      audio: list('audio', MediaTrackKind.audio),
      subtitles: list('subtitles', MediaTrackKind.subtitle),
      selectedAudioId: selected('audio'),
      selectedSubtitleId: selected('subtitles'),
    );
  }

  @override
  Future<void> open(
    PlayableMedia media, {
    required bool play,
    Duration? start,
  }) {
    _open = true;
    return _channel.invokeMethod<void>('open', {
      'id': ++_id,
      'url': media.url.toString(),
      'headers': {'User-Agent': ?media.userAgent, 'Referer': ?media.referer},
      'live': media.isLive,
      'play': play,
      'startMs': start?.inMilliseconds,
      'bufferMs': (media.buffer ?? _defaultBuffer).inMilliseconds,
      'maxBytes': (lowEnd ? 32 : 64) * 1024 * 1024,
    });
  }

  static const Duration _defaultBuffer = Duration(seconds: 3);

  @override
  Future<void> play() => _channel.invokeMethod('play');

  @override
  Future<void> pause() => _channel.invokeMethod('pause');

  @override
  Future<void> stop() {
    _open = false;
    _playing.add(false);
    _buffering.add(false);
    return _channel.invokeMethod('stop');
  }

  @override
  Future<void> seek(Duration position) =>
      _channel.invokeMethod('seek', {'ms': position.inMilliseconds});

  @override
  Future<void> selectAudioTrack(String trackId) =>
      _channel.invokeMethod('selectAudio', {'track': trackId});

  @override
  Future<void> selectSubtitleTrack(String? trackId) =>
      _channel.invokeMethod('selectSubtitle', {'track': trackId});

  @override
  Future<void> setVolume(double volume) =>
      _channel.invokeMethod('setVolume', {'volume': volume});

  /// Place la vidéo, en pixels de l'écran.
  Future<void> setRect(Rect rect) => _channel.invokeMethod('setRect', {
    'left': rect.left.round(),
    'top': rect.top.round(),
    'width': rect.width.round(),
    'height': rect.height.round(),
  });

  /// Mesures de la lecture en cours.
  Future<PlayerStats> stats() async {
    final value = await _channel.invokeMapMethod<String, Object?>('stats');
    return PlayerStats(
      engine: 'ExoPlayer',
      decoder: value?['decoder'] as String?,
      width: value?['width'] as int?,
      height: value?['height'] as int?,
      fps: value?['fps'] as double?,
      dropped: value?['dropped'] as int?,
      buffer: switch (value?['bufferMs']) {
        final int ms => Duration(milliseconds: ms),
        _ => null,
      },
      memoryMb: value?['memoryMb'] as int?,
    );
  }

  @override
  Future<void> dispose() async {
    _open = false;
    _channel.setMethodCallHandler(null);
    await _channel.invokeMethod<void>('dispose');
    await Future.wait([
      _playing.close(),
      _buffering.close(),
      _completed.close(),
      _errors.close(),
      _position.close(),
      _buffer.close(),
      _duration.close(),
      _tracks.close(),
    ]);
  }
}
