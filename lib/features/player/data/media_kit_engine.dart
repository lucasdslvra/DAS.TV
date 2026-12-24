import 'dart:async';

import 'package:media_kit/media_kit.dart' as mk;
import 'package:media_kit_video/media_kit_video.dart';

import '../../../core/network/secret_masker.dart';
import '../../../core/utils/app_log.dart';
import '../domain/player_service.dart';
import 'player_engine.dart';
import 'player_stats.dart';

/// [PlayerEngine] media_kit (libmpv).
///
/// Seul endroit de l'app, avec `media_kit_video_view.dart` et
/// `player_bootstrap.dart`, où media_kit apparaît.
final class MediaKitEngine implements PlayerEngine {
  /// [verboseLog] : journal mpv au niveau avertissement au lieu d'erreur, pour
  /// le diagnostic ([diagnostics]) du test d'intégration. [lowEnd] :
  /// appareil faible (T11, ADR 0034), voir [lowEndMpvProperties].
  MediaKitEngine({bool verboseLog = false, this.lowEnd = false})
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
      // Décodeur réellement pris, une fois par vidéo : `adb logcat` le
      // montre sur un appareil (T11).
      _player.stream.width
          .where((width) => width != null && width > 0)
          .listen((_) => _logDecoder()),
    ];
  }

  final mk.Player _player;

  /// Appareil faible : [lowEndMpvProperties] appliquées avant la première
  /// lecture.
  final bool lowEnd;
  bool _lowEndApplied = false;
  bool _decoderLogged = false;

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

  /// Vidéo sans décodeur sur ce système (HEVC avec le FFmpeg « free » de
  /// Fedora, par exemple) : le son jouerait sur un écran noir.
  @override
  Stream<PlayerFailureKind> get fatalErrors => _player.stream.log
      .where(
        (log) =>
            log.level == 'error' && isVideoDecoderFailure(log.prefix, log.text),
      )
      .map((_) => PlayerFailureKind.unsupported);

  /// Journal mpv, URL réduites à `schéma://hôte:port/…` (ADR 0002). Pour le
  /// diagnostic des tests d'intégration seulement.
  Stream<String> get diagnostics => _player.stream.log.map(
    (log) => '[${log.level}] ${log.prefix}: ${maskSecrets(log.text)}',
  );

  @override
  Stream<Duration> get position => _player.stream.position;

  @override
  Stream<Duration> get buffer => _player.stream.buffer;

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
  }) async {
    final headers = <String, String>{
      'User-Agent': ?media.userAgent,
      'Referer': ?media.referer,
    };
    if (lowEnd && !_lowEndApplied) await _applyLowEnd();
    _decoderLogged = false;
    final buffer = media.buffer;
    if (buffer != null) await _applyBuffer(buffer);
    await _subtitlesOff();
    return _player.open(
      mk.Media(
        media.url.toString(),
        httpHeaders: headers.isEmpty ? null : headers,
        start: start,
      ),
      play: play,
    );
  }

  /// Sous-titres désactivés à chaque ouverture : sinon mpv (`sid=auto`)
  /// affiche la piste que le fichier marque par défaut, alors que media_kit
  /// annonce la pseudo-piste « auto » et que le panneau coche
  /// « Désactivés ». Le choix d'une piste reste celui de l'utilisateur.
  Future<void> _subtitlesOff() async {
    final platform = _player.platform;
    if (platform is! mk.NativePlayer) return;
    await platform.setProperty('sid', 'no');
  }

  Future<void> _applyLowEnd() async {
    _lowEndApplied = true;
    final platform = _player.platform;
    if (platform is! mk.NativePlayer) return;
    for (final MapEntry(:key, :value) in lowEndMpvProperties.entries) {
      await platform.setProperty(key, value);
    }
  }

  Future<void> _logDecoder() async {
    if (_decoderLogged) return;
    _decoderLogged = true;
    final platform = _player.platform;
    if (platform is! mk.NativePlayer) return;
    try {
      final hwdec = await platform.getProperty('hwdec-current');
      final width = _player.state.width;
      final height = _player.state.height;
      AppLog.info(
        'Lecteur : vidéo ${width}x$height, décodage '
        '${hwdec.isEmpty || hwdec == 'no' ? 'logiciel' : hwdec}',
      );
    } on Object {
      // Propriété indisponible : rien à journaliser.
    }
  }

  /// Mesures de la lecture en cours (version d'essai TV, ADR 0035).
  Future<PlayerStats> stats() async {
    final platform = _player.platform;
    if (platform is! mk.NativePlayer) return const PlayerStats(engine: 'mpv');
    Future<double?> number(String name) async =>
        double.tryParse(await platform.getProperty(name));
    final hwdec = await platform.getProperty('hwdec-current');
    final late = await number('frame-drop-count');
    final skipped = await number('decoder-frame-drop-count');
    final cached = await number('demuxer-cache-duration');
    return PlayerStats(
      engine: 'mpv',
      decoder: hwdec.isEmpty || hwdec == 'no' ? 'logiciel' : hwdec,
      width: _player.state.width,
      height: _player.state.height,
      fps: await number('container-fps'),
      dropped: late == null && skipped == null
          ? null
          : ((late ?? 0) + (skipped ?? 0)).round(),
      buffer: cached == null
          ? null
          : Duration(milliseconds: (cached * 1000).round()),
    );
  }

  /// Mémoire tampon de mpv (ADR 0021) : lecture anticipée de [buffer], et
  /// reprise après une coupure dès que [buffer] est en mémoire. Le premier
  /// démarrage n'attend pas (`cache-pause-initial` reste à `no`).
  Future<void> _applyBuffer(Duration buffer) async {
    final platform = _player.platform;
    if (platform is! mk.NativePlayer) return;
    final seconds = buffer.inMilliseconds / 1000;
    final value = seconds.toStringAsFixed(seconds % 1 == 0 ? 0 : 1);
    await platform.setProperty('cache', 'yes');
    await platform.setProperty('demuxer-readahead-secs', value);
    await platform.setProperty('cache-pause-wait', value);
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

  /// media_kit compte le volume de 0 à 100.
  @override
  Future<void> setVolume(double volume) => _player.setVolume(volume * 100);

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

/// Vrai si mpv n'a trouvé aucun décodeur pour la piste vidéo. Les échecs du
/// décodage matériel (`vd`, « Could not create device ») ne comptent pas :
/// mpv repasse alors en décodage logiciel.
bool isVideoDecoderFailure(String prefix, String text) =>
    prefix == 'vd' && text.contains('Failed to initialize a decoder');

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

/// Propriétés mpv d'un appareil faible (T11, ADR 0034).
///
/// Mémoire tampon plafonnée (mpv garde jusqu'à 150 Mio devant et 50 Mio
/// derrière par défaut), puis le profil `fast` de mpv : mise à l'échelle
/// bilinéaire, sans dithering ni calculs HDR, bien plus léger pour le GPU
/// d'une clé TV.
const Map<String, String> lowEndMpvProperties = {
  'demuxer-max-bytes': '32MiB',
  'demuxer-max-back-bytes': '8MiB',
  'scale': 'bilinear',
  'dscale': 'bilinear',
  'dither': 'no',
  'correct-downscaling': 'no',
  'linear-downscaling': 'no',
  'sigmoid-upscaling': 'no',
  'hdr-compute-peak': 'no',
};
