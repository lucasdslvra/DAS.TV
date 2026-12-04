import 'dart:async';

import 'package:media_kit/media_kit.dart' as mk;
import 'package:media_kit_video/media_kit_video.dart';

import '../domain/player_service.dart';
import 'player_engine.dart';

/// [PlayerEngine] media_kit (libmpv).
///
/// Seul endroit de l'app, avec `media_kit_video_view.dart` et
/// `player_bootstrap.dart`, où media_kit apparaît.
final class MediaKitEngine implements PlayerEngine {
  /// [verboseLog] : journal mpv au niveau avertissement au lieu d'erreur, pour
  /// le diagnostic ([diagnostics]) du test d'intégration.
  MediaKitEngine({bool verboseLog = false})
    : _player = mk.Player(
        configuration: mk.PlayerConfiguration(
          title: 'dastv',
          // media_kit lit les erreurs dans le journal mpv. Le journal brut
          // n'est jamais affiché ni écrit : il contient les URL.
          logLevel: verboseLog ? mk.MPVLogLevel.warn : mk.MPVLogLevel.error,
        ),
      ) {
    videoController = VideoController(_player);
    _subscriptions = [
      _player.stream.tracks.listen((value) {
        _rawTracks = value;
        _emitTracks();
      }),
      _player.stream.track.listen((value) {
        _rawTrack = value;
        _emitTracks();
      }),
    ];
  }

  final mk.Player _player;

  /// Contrôleur de la surface vidéo (`MediaKitVideoView`).
  late final VideoController videoController;

  late final List<StreamSubscription<Object?>> _subscriptions;
  final _tracks = StreamController<MediaTracks>.broadcast();
  mk.Tracks _rawTracks = const mk.Tracks();
  mk.Track _rawTrack = const mk.Track();

  @override
  Stream<bool> get playing => _player.stream.playing;

  @override
  Stream<bool> get buffering => _player.stream.buffering;

  @override
  Stream<bool> get completed => _player.stream.completed;

  /// Erreurs d'ouverture ou de lecture du flux. Les erreurs des décodeurs et
  /// des sorties audio et vidéo (pas de périphérique audio sur simulateur,
  /// décodage matériel indisponible…) ne disent rien du réseau : ignorées.
  @override
  Stream<PlayerFailureKind> get errors => _player.stream.log
      .where(
        (log) => log.level == 'error' && isStreamError(log.prefix, log.text),
      )
      .map((log) => classifyMpvError(log.text));

  /// Journal mpv, URL réduites à `schéma://hôte:port/…` (ADR 0002). Pour le
  /// diagnostic des tests d'intégration seulement.
  Stream<String> get diagnostics => _player.stream.log.map(
    (log) => '[${log.level}] ${log.prefix}: ${maskUrls(log.text)}',
  );

  @override
  Stream<Duration> get position => _player.stream.position;

  @override
  Stream<Duration?> get duration => _player.stream.duration.map(
    (value) => value == Duration.zero ? null : value,
  );

  @override
  Stream<MediaTracks> get tracks => _tracks.stream;

  @override
  Future<void> open(
    PlayableMedia media, {
    required bool play,
    Duration? start,
  }) {
    final headers = <String, String>{
      'User-Agent': ?media.userAgent,
      'Referer': ?media.referer,
    };
    return _player.open(
      mk.Media(
        media.url.toString(),
        httpHeaders: headers.isEmpty ? null : headers,
        start: start,
      ),
      play: play,
    );
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> selectAudioTrack(String trackId) async {
    for (final track in _player.state.tracks.audio) {
      if (track.id == trackId) return _player.setAudioTrack(track);
    }
  }

  @override
  Future<void> selectSubtitleTrack(String? trackId) async {
    if (trackId == null) {
      return _player.setSubtitleTrack(mk.SubtitleTrack.no());
    }
    for (final track in _player.state.tracks.subtitle) {
      if (track.id == trackId) return _player.setSubtitleTrack(track);
    }
  }

  @override
  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _tracks.close();
    await _player.dispose();
  }

  void _emitTracks() {
    if (_tracks.isClosed) return;
    // « auto » et « no » sont des pseudo-pistes de mpv, pas des pistes du flux.
    bool real(String id) => id != 'auto' && id != 'no';
    final subtitleId = _rawTrack.subtitle.id;
    _tracks.add(
      MediaTracks(
        audio: [
          for (final t in _rawTracks.audio)
            if (real(t.id))
              MediaTrack(
                id: t.id,
                kind: MediaTrackKind.audio,
                title: t.title,
                language: t.language,
              ),
        ],
        subtitles: [
          for (final t in _rawTracks.subtitle)
            if (real(t.id))
              MediaTrack(
                id: t.id,
                kind: MediaTrackKind.subtitle,
                title: t.title,
                language: t.language,
              ),
        ],
        selectedAudioId: _rawTrack.audio.id,
        selectedSubtitleId: real(subtitleId) ? subtitleId : null,
      ),
    );
  }
}

/// Vrai si une ligne d'erreur mpv concerne l'accès au flux, et non un
/// décodeur ou une sortie audio ou vidéo.
bool isStreamError(String prefix, String text) {
  const outputs = ['vd', 'ad', 'vo', 'ao', 'af', 'vf', 'osd', 'sub'];
  if (outputs.any((p) => prefix == p || prefix.startsWith('$p/'))) {
    return false;
  }
  if (prefix == 'ffmpeg/video' || prefix == 'ffmpeg/audio') return false;
  final lower = text.toLowerCase();
  const outputMessages = ['audio device', 'audio output', 'video_out', 'hwdec'];
  return !outputMessages.any(lower.contains);
}

final _url = RegExp(r'''[a-zA-Z][a-zA-Z0-9+.-]*://[^\s'"]+''');

/// Réduit chaque URL de [text] à `schéma://hôte:port/…`, sans identifiants,
/// chemin ni paramètres (ADR 0002).
String maskUrls(String text) => text.replaceAllMapped(_url, (match) {
  final uri = Uri.tryParse(match.group(0)!);
  if (uri == null || uri.host.isEmpty) return '…://…';
  final port = uri.hasPort ? ':${uri.port}' : '';
  return '${uri.scheme}://${uri.host}$port/…';
});

/// Classe un message d'erreur mpv sans le conserver (il peut contenir l'URL).
PlayerFailureKind classifyMpvError(String message) {
  final text = message.toLowerCase();
  if (text.contains('recognize file format') ||
      text.contains('no video or audio streams') ||
      text.contains('unsupported') ||
      text.contains('protocol not found')) {
    return PlayerFailureKind.unsupported;
  }
  return PlayerFailureKind.network;
}
