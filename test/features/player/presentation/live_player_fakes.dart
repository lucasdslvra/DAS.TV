import 'dart:async';

import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/channels/domain/favorites_repository.dart';
import 'package:dastv/features/channels/domain/history_repository.dart';
import 'package:dastv/features/channels/domain/stream_locator.dart';
import 'package:dastv/features/channels/presentation/channels_providers.dart';
import 'package:dastv/features/epg/domain/default_guide.dart';
import 'package:dastv/features/epg/presentation/epg_providers.dart';
import 'package:dastv/features/player/data/engine_player_service.dart';
import 'package:dastv/features/player/domain/picture_in_picture.dart';
import 'package:dastv/features/player/domain/player_service.dart';
import 'package:dastv/features/player/domain/screen_mode.dart';
import 'package:dastv/features/player/presentation/player_providers.dart';
import 'package:dastv/features/settings/domain/settings_repository.dart';
import 'package:dastv/features/settings/presentation/settings_providers.dart';
import 'package:dastv/features/vod/presentation/vod_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart' show addTearDown;
import 'package:material_ui/material_ui.dart';

import '../../epg/epg_fakes.dart';
import '../../sources/presentation/sources_fakes.dart' show FakeEpgImporter;
import '../../vod/vod_fakes.dart';
import '../data/player_fakes.dart';

/// Historique en mémoire : chaque lecture notée. [lastWatched] est la
/// dernière chaîne regardée renvoyée à l'Accueil.
final class FakeHistory implements HistoryRepository {
  final List<ChannelKey> views = [];
  Channel? lastWatched;

  /// Chaînes récentes, la plus récente d'abord.
  List<Channel> recent = const [];

  @override
  Future<void> recordView(ChannelKey key, {required DateTime at}) async =>
      views.add(key);

  @override
  Stream<Channel?> watchLastWatched() => Stream.value(lastWatched);

  @override
  Stream<List<Channel>> watchRecent() => Stream.value(recent);
}

/// Favoris en mémoire, dans l'ordre d'ajout.
final class FakeFavorites implements FavoritesRepository {
  final List<ChannelKey> keys = [];
  final _changes = StreamController<Set<ChannelKey>>.broadcast();

  @override
  Stream<Set<ChannelKey>> watchKeys() async* {
    yield {...keys};
    yield* _changes.stream;
  }

  @override
  Future<void> add(ChannelKey key, {required DateTime at}) async {
    if (keys.contains(key)) return;
    keys.add(key);
    _changes.add({...keys});
  }

  @override
  Future<void> remove(ChannelKey key) async {
    if (keys.remove(key)) _changes.add({...keys});
  }
}

/// Réglages en mémoire : [value] sert de réglages de départ au
/// contrôleur ; chaque enregistrement est noté.
final class FakeSettings implements SettingsRepository {
  AppSettings value = AppSettings.defaults;
  final List<AppSettings> saved = [];

  /// Langue audio préférée (raccourci).
  set audio(String? code) => value = value.copyWith(audioLanguage: () => code);

  @override
  Future<AppSettings> load() async => value;

  @override
  Future<void> save(AppSettings settings) async {
    saved.add(settings);
    value = settings;
  }

  /// Dernière vérification des mises à jour (US17).
  DateTime? lastCheck;

  @override
  Future<DateTime?> lastUpdateCheck() async => lastCheck;

  @override
  Future<void> saveLastUpdateCheck(DateTime at) async => lastCheck = at;
}

/// Plein écran du système : `true` à l'entrée, `false` à la sortie.
final class FakeScreenMode implements ScreenMode {
  final List<bool> calls = [];

  @override
  Future<void> enterFullscreen() async => calls.add(true);

  @override
  Future<void> exitFullscreen() async => calls.add(false);
}

/// Vignette du système (T10) : état armé et événements envoyés à la main.
final class FakePictureInPicture implements PictureInPicture {
  /// Valeurs successives passées à [setAutoEnter].
  final List<bool> autoEnter = [];
  final _events = StreamController<PictureInPictureEvent>.broadcast();

  bool get armed => autoEnter.isNotEmpty && autoEnter.last;

  void emit(PictureInPictureEvent event) => _events.add(event);

  @override
  Future<void> setAutoEnter(bool enabled) async => autoEnter.add(enabled);

  @override
  Stream<PictureInPictureEvent> get events => _events.stream;
}

/// Lecteur réel (`EnginePlayerService`, reconnexion comprise) sur un moteur
/// et une horloge simulés, et doublures des dépôts.
final class PlayerTestBed {
  PlayerTestBed() {
    service = EnginePlayerService(
      engine: engine,
      wakelock: FakeWakelock(),
      delay: delays.call,
    );
  }

  final engine = FakePlayerEngine();
  final delays = FakeDelays();
  late final EnginePlayerService service;
  final history = FakeHistory();
  final favorites = FakeFavorites();
  final settings = FakeSettings();
  final screenMode = FakeScreenMode();
  final pip = FakePictureInPicture();

  /// Guide des programmes, vide par défaut (US04).
  final epg = FakeEpgRepository();

  /// Films (US06), aucun par défaut ; favoris partagés avec les chaînes.
  late final vod = FakeVodRepository(
    favoriteKeys: () => {...favorites.keys},
    clock: () => now,
  );
  final vodDetails = FakeVodDetails();

  /// Séries (US07), aucune par défaut ; favoris partagés avec les chaînes.
  late final series = FakeSeriesRepository(
    favoriteKeys: () => {...favorites.keys},
  );
  final seriesDetails = FakeSeriesDetails();

  /// Progression enregistrée par le lecteur VOD (RG9).
  final progress = FakeProgress();

  /// Affiches demandées (URL) ; aucune image par défaut.
  final List<String?> posterRequests = [];

  /// Images demandées en grand (fiche).
  final List<String?> fullPosterRequests = [];

  /// Images demandées en priorité (fiche ouverte, T10).
  final List<String?> priorityPosterRequests = [];

  /// Heure figée : programmes en cours et progression stables, sans minuterie.
  DateTime now = testNow;

  List<Override> get overrides => [
    epgRepositoryProvider.overrideWithValue(epg),
    clockProvider.overrideWithValue(() => now),
    minuteProvider.overrideWith((ref) => Stream.value(now)),
    playerServiceProvider.overrideWithValue(service),
    playerVideoViewProvider.overrideWithValue(
      (context, service) => const SizedBox.expand(),
    ),
    screenModeProvider.overrideWithValue(screenMode),
    pictureInPictureProvider.overrideWithValue(pip),
    historyRepositoryProvider.overrideWithValue(history),
    favoritesRepositoryProvider.overrideWithValue(favorites),
    settingsRepositoryProvider.overrideWithValue(settings),
    initialSettingsProvider.overrideWith((ref) => settings.value),
    channelLogoImageProvider.overrideWithValue((_) => null),
    vodRepositoryProvider.overrideWithValue(vod),
    vodDetailsRepositoryProvider.overrideWithValue(vodDetails),
    seriesRepositoryProvider.overrideWithValue(series),
    seriesDetailsRepositoryProvider.overrideWithValue(seriesDetails),
    playbackProgressRepositoryProvider.overrideWithValue(progress),
    seriesImageProvider.overrideWithValue((_) => null),
    posterImageProvider.overrideWithValue((
      url, {
      full = false,
      priority = false,
    }) {
      posterRequests.add(url);
      if (full) fullPosterRequests.add(url);
      if (full || priority) priorityPosterRequests.add(url);
      return null;
    }),
    movieImageProvider.overrideWithValue((movie) {
      posterRequests.add(movie.poster);
      return null;
    }),
  ];

  /// Conteneur libéré à la fin du test, avant le lecteur.
  ProviderContainer container() {
    addTearDown(service.dispose);
    final container = ProviderContainer(overrides: overrides);
    addTearDown(container.dispose);
    return container;
  }

  /// URL de la dernière ouverture demandée au moteur.
  String get lastOpenedUrl => engine.opens.last.media.url.toString();
}

/// Chaîne fictive de la charte, flux de test non joignable.
Channel testChannel(
  int position,
  String name, {
  String? group = 'Info',
  int sourceId = 1,
  String? userAgent,
  String? referer,
  int? guideId,
}) => Channel(
  sourceId: sourceId,
  streamUrl: 'http://stream.example.test/live/$position.ts',
  name: name,
  position: position,
  group: group,
  userAgent: userAgent,
  referer: referer,
  guideId: guideId,
);

/// Liste « Info » de quatre chaînes.
final List<Channel> testGroup = [
  testChannel(0, 'Canal Nord'),
  testChannel(1, 'Atlas Info'),
  testChannel(2, 'Horizon Sport'),
  testChannel(3, 'Méridien'),
];

/// Lecteur scripté pour les tests d'écran : les états et pistes sont émis à
/// la main, de façon synchrone ; chaque commande est notée.
final class ScriptedPlayerService implements PlayerService {
  final _states = StreamController<PlaybackState>.broadcast(sync: true);
  final _tracks = StreamController<MediaTracks>.broadcast(sync: true);
  final _positions = StreamController<Duration>.broadcast(sync: true);
  final _durations = StreamController<Duration?>.broadcast(sync: true);
  final _buffered = StreamController<Duration>.broadcast(sync: true);

  final List<PlayableMedia> opens = [];

  /// Positions de reprise demandées à l'ouverture (films).
  final List<Duration?> openStarts = [];
  final List<Duration> seeks = [];
  final List<String> audioSelections = [];
  final List<String?> subtitleSelections = [];
  int pauses = 0;
  int plays = 0;
  int stops = 0;

  @override
  PlaybackState state = PlaybackState.idle;

  @override
  MediaTracks tracks = MediaTracks.empty;

  @override
  bool muted = false;

  void emit(PlaybackState value) {
    state = value;
    _states.add(value);
  }

  void emitStatus(PlaybackStatus status) => emit(PlaybackState(status: status));

  void emitTracks(MediaTracks value) {
    tracks = value;
    _tracks.add(value);
  }

  /// Avancement d'un film : position, durée, mémoire tampon.
  void emitProgress(
    Duration position, {
    Duration? duration,
    Duration? buffered,
  }) {
    this.position = position;
    _positions.add(position);
    if (duration != null) {
      this.duration = duration;
      _durations.add(duration);
    }
    if (buffered != null) {
      this.buffered = buffered;
      _buffered.add(buffered);
    }
  }

  @override
  Stream<PlaybackState> get states => _states.stream;
  @override
  Stream<PlayerFailure> get failures => const Stream.empty();
  @override
  Duration position = Duration.zero;
  @override
  Stream<Duration> get positions => _positions.stream;
  @override
  Duration buffered = Duration.zero;
  @override
  Stream<Duration> get bufferedPositions => _buffered.stream;
  @override
  Duration? duration;
  @override
  Stream<Duration?> get durations => _durations.stream;
  @override
  Stream<MediaTracks> get trackChanges => _tracks.stream;

  @override
  Future<void> open(
    PlayableMedia media, {
    bool autoplay = true,
    Duration? start,
  }) async {
    opens.add(media);
    openStarts.add(start);
    emitStatus(PlaybackStatus.opening);
  }

  @override
  Future<void> play() async {
    plays++;
    emitStatus(PlaybackStatus.playing);
  }

  @override
  Future<void> pause() async {
    pauses++;
    emitStatus(PlaybackStatus.paused);
  }

  @override
  Future<void> stop() async {
    stops++;
    emit(PlaybackState.idle);
  }

  @override
  Future<void> seek(Duration position) async {
    seeks.add(position);
    emitProgress(position);
  }

  @override
  Future<void> selectAudioTrack(String trackId) async =>
      audioSelections.add(trackId);

  @override
  Future<void> selectSubtitleTrack(String? trackId) async =>
      subtitleSelections.add(trackId);

  @override
  Future<void> setMuted(bool value) async => muted = value;

  @override
  Future<void> dispose() async {
    await _states.close();
    await _tracks.close();
  }
}

/// Doublures pour les tests d'écran, autour d'un [ScriptedPlayerService].
final class ScreenTestBed {
  ScreenTestBed({this.locator});

  /// Remplace la lecture directe des URL (sources Xtream, US05).
  final StreamLocator? locator;
  final service = ScriptedPlayerService();
  final history = FakeHistory();
  final favorites = FakeFavorites();
  final settings = FakeSettings();
  final screenMode = FakeScreenMode();
  final pip = FakePictureInPicture();

  /// Guide des programmes, vide par défaut (US04).
  final epg = FakeEpgRepository();

  /// Guide par défaut, éteint et déjà proposé (ADR 0026).
  final defaultGuide = FakeDefaultGuideStore(
    const DefaultGuideStatus(offered: true),
  );
  final epgImporter = FakeEpgImporter();

  /// Films (US06), aucun par défaut ; favoris partagés avec les chaînes.
  late final vod = FakeVodRepository(
    favoriteKeys: () => {...favorites.keys},
    clock: () => now,
  );
  final vodDetails = FakeVodDetails();

  /// Séries (US07), aucune par défaut ; favoris partagés avec les chaînes.
  late final series = FakeSeriesRepository(
    favoriteKeys: () => {...favorites.keys},
  );
  final seriesDetails = FakeSeriesDetails();

  /// Progression enregistrée par le lecteur VOD (RG9).
  final progress = FakeProgress();

  /// Affiches demandées (URL) ; aucune image par défaut.
  final List<String?> posterRequests = [];

  /// Images demandées en grand (fiche).
  final List<String?> fullPosterRequests = [];

  /// Images demandées en priorité (fiche ouverte, T10).
  final List<String?> priorityPosterRequests = [];

  /// Heure figée : programmes en cours et progression stables, sans minuterie.
  DateTime now = testNow;

  List<Override> get overrides => [
    epgRepositoryProvider.overrideWithValue(epg),
    defaultGuideStoreProvider.overrideWithValue(defaultGuide),
    epgImporterProvider.overrideWithValue(epgImporter),
    clockProvider.overrideWithValue(() => now),
    movieClockProvider.overrideWithValue(() => now),
    minuteProvider.overrideWith((ref) => Stream.value(now)),
    playerServiceProvider.overrideWithValue(service),
    playerVideoViewProvider.overrideWithValue(
      (context, service) => const SizedBox.expand(),
    ),
    screenModeProvider.overrideWithValue(screenMode),
    pictureInPictureProvider.overrideWithValue(pip),
    historyRepositoryProvider.overrideWithValue(history),
    favoritesRepositoryProvider.overrideWithValue(favorites),
    settingsRepositoryProvider.overrideWithValue(settings),
    initialSettingsProvider.overrideWith((ref) => settings.value),
    channelLogoImageProvider.overrideWithValue((_) => null),
    vodRepositoryProvider.overrideWithValue(vod),
    vodDetailsRepositoryProvider.overrideWithValue(vodDetails),
    seriesRepositoryProvider.overrideWithValue(series),
    seriesDetailsRepositoryProvider.overrideWithValue(seriesDetails),
    playbackProgressRepositoryProvider.overrideWithValue(progress),
    seriesImageProvider.overrideWithValue((_) => null),
    posterImageProvider.overrideWithValue((
      url, {
      full = false,
      priority = false,
    }) {
      posterRequests.add(url);
      if (full) fullPosterRequests.add(url);
      if (full || priority) priorityPosterRequests.add(url);
      return null;
    }),
    movieImageProvider.overrideWithValue((movie) {
      posterRequests.add(movie.poster);
      return null;
    }),
    if (locator case final locator?)
      streamLocatorProvider.overrideWithValue(locator),
  ];
}
