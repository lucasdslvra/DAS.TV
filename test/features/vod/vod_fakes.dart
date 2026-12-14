import 'dart:async';

import 'package:dastv/core/utils/name_normalizer.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/vod/domain/playback_progress.dart';
import 'package:dastv/features/vod/domain/series_repository.dart';
import 'package:dastv/features/vod/domain/vod_repository.dart';

/// Films en mémoire, filtrés comme le dépôt drift (US06) : rubrique, genre,
/// année, recherche dans le titre sans accents ni casse.
///
/// [favoriteKeys] : clés favorites lues à chaque requête (doublure des
/// favoris de l'écran). [movies] se remplace en cours de test ; chaque
/// remplacement réémet catalogue, compteurs et films.
final class FakeVodRepository implements VodRepository {
  FakeVodRepository({
    this._movies = const [],
    Set<ChannelKey> Function()? favoriteKeys,
    DateTime Function()? clock,
  }) : _favoriteKeys = favoriteKeys ?? (() => const {}),
       _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  /// Ajouté depuis au plus [recentlyAddedWindow].
  bool _isRecent(Movie movie) {
    final added = movie.addedAt;
    return added != null &&
        !added.isBefore(_clock().toUtc().subtract(recentlyAddedWindow));
  }

  List<Movie> _movies;
  final Set<ChannelKey> Function() _favoriteKeys;
  final _changes = StreamController<void>.broadcast();

  /// Requêtes de pages reçues.
  final List<MovieQuery> pageRequests = [];

  List<Movie> get movies => _movies;
  set movies(List<Movie> value) {
    _movies = value;
    _changes.add(null);
  }

  /// Signale un changement des favoris.
  void favoritesChanged() => _changes.add(null);

  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    await for (final _ in _changes.stream) {
      yield read();
    }
  }

  @override
  Stream<MovieCatalog> watchCatalog() => _watch(() {
    final categories = <String?>[];
    for (final movie in _movies) {
      if (movie.category != null && !categories.contains(movie.category)) {
        categories.add(movie.category);
      }
    }
    if (_movies.any((m) => m.category == null)) categories.add(null);
    final genres = {for (final m in _movies) ...m.genres}.toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    final years = {for (final m in _movies) ?m.year}.toList()
      ..sort((a, b) => b.compareTo(a));
    return MovieCatalog(
      count: _movies.length,
      categories: categories,
      genres: genres,
      years: years,
      recentCount: _movies.where(_isRecent).length,
    );
  });

  List<Movie> _select(MovieQuery query) {
    final favorites = _favoriteKeys();
    final search = normalizeName(query.search.trim());
    var result = _movies.where((movie) {
      if (query.isSearching) {
        if (!normalizeName(movie.title).contains(search)) return false;
      } else {
        switch (query.section) {
          case MovieSection.recent:
            if (!_isRecent(movie)) return false;
          case MovieSection.all:
            break;
          case MovieSection.favorites:
            if (!favorites.contains(movie.key)) return false;
          case MovieSection.category:
            if (movie.category != query.category) return false;
          case MovieSection.watched:
            return false;
        }
      }
      if (query.genre case final genre? when !movie.genres.contains(genre)) {
        return false;
      }
      if (query.year case final year? when movie.year != year) return false;
      return true;
    }).toList();
    if (!query.isSearching && query.section == MovieSection.recent) {
      result = [...result]
        ..sort((a, b) {
          final left = a.addedAt;
          final right = b.addedAt;
          if (left == null || right == null) return 0;
          return right.compareTo(left);
        });
    }
    return result;
  }

  @override
  Stream<int> watchCount(MovieQuery query) =>
      _watch(() => _select(query).length);

  @override
  Future<List<Movie>> moviesPage(
    MovieQuery query, {
    required int offset,
    required int limit,
  }) async {
    pageRequests.add(query);
    return _select(query).skip(offset).take(limit).toList();
  }

  @override
  Stream<Movie?> watchMovie(int id) =>
      _watch(() => _movies.where((m) => m.id == id).firstOrNull);

  @override
  Future<List<Movie>> sameCategory(Movie movie, {int limit = 20}) async => [
    for (final other in _movies)
      if (other.id != movie.id && other.category == movie.category) other,
  ].take(limit).toList();
}

/// Détails fixés par film (id), comptés.
final class FakeVodDetails implements VodDetailsRepository {
  FakeVodDetails([Map<int, MovieDetails>? byId]) : byId = byId ?? {};

  final Map<int, MovieDetails> byId;
  final List<int> requests = [];

  @override
  Future<MovieDetails?> details(Movie movie) async {
    requests.add(movie.id);
    return byId[movie.id];
  }
}

/// Film fictif (noms de la charte), source 1 par défaut.
Movie testMovie(
  int id,
  String title, {
  int sourceId = 1,
  String? category,
  int? year,
  Duration? duration,
  Set<MovieGenre> genres = const {},
  VideoQuality? quality,
  DateTime? releasedAt,
  DateTime? addedAt,
  double? rating,
  bool fromXtream = false,
  String? poster,
  PlaybackPosition? progress,
}) => Movie(
  id: id,
  sourceId: sourceId,
  streamUrl: 'http://vod.example.test/movie/$id.mp4',
  title: title,
  poster: poster,
  category: category,
  year: year,
  duration: duration,
  genres: genres,
  quality: quality,
  releasedAt: releasedAt,
  addedAt: addedAt,
  rating: rating,
  sourceName: 'Maison',
  fromXtream: fromXtream,
  progress: progress,
);

/// Séries et épisodes en mémoire (US07), filtrés comme le dépôt drift.
///
/// [series] et [episodes] se remplacent en cours de test ; chaque
/// remplacement réémet catalogue, compteurs, séries et épisodes. Les
/// épisodes portent la mention « vu » de [seenKeys].
final class FakeSeriesRepository implements SeriesRepository {
  FakeSeriesRepository({Set<ChannelKey> Function()? favoriteKeys})
    : _favoriteKeys = favoriteKeys ?? (() => const {});

  final Set<ChannelKey> Function() _favoriteKeys;
  final _changes = StreamController<void>.broadcast();
  List<TvSeries> _series = const [];
  Map<int, List<Episode>> _episodes = const {};

  /// Épisodes vus (RG9).
  final Set<ChannelKey> seenKeys = {};

  /// Séries regardées, la dernière d'abord (« Vues récemment »).
  List<int> watchedIds = [];

  List<TvSeries> get series => _series;
  set series(List<TvSeries> value) {
    _series = value;
    _changes.add(null);
  }

  Map<int, List<Episode>> get episodes => _episodes;
  set episodes(Map<int, List<Episode>> value) {
    _episodes = value;
    _changes.add(null);
  }

  /// Signale un changement (favoris, progression).
  void changed() => _changes.add(null);

  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    await for (final _ in _changes.stream) {
      yield read();
    }
  }

  List<TvSeries> _select(SeriesQuery query) {
    final search = normalizeName(query.search.trim());
    return _series.where((series) {
      if (query.isSearching) {
        return normalizeName(series.title).contains(search);
      }
      return switch (query.section) {
        MovieSection.recent => series.addedAt != null,
        MovieSection.all => true,
        MovieSection.favorites => _favoriteKeys().contains(series.favoriteKey),
        MovieSection.category => series.category == query.category,
        MovieSection.watched => watchedIds.contains(series.id),
      };
    }).toList();
  }

  List<TvSeries> _ordered(SeriesQuery query) {
    final result = _select(query);
    if (query.section != MovieSection.watched || query.isSearching) {
      return result;
    }
    return [for (final id in watchedIds) ...result.where((s) => s.id == id)];
  }

  @override
  Stream<SeriesCatalog> watchCatalog() => _watch(
    () => SeriesCatalog(
      count: _series.length,
      categories: [
        for (final category in {for (final s in _series) s.category}) category,
      ],
      recentCount: _series.where((s) => s.addedAt != null).length,
      watchedCount: _series.where((s) => watchedIds.contains(s.id)).length,
    ),
  );

  @override
  Stream<int> watchCount(SeriesQuery query) =>
      _watch(() => _select(query).length);

  @override
  Future<List<TvSeries>> seriesPage(
    SeriesQuery query, {
    required int offset,
    required int limit,
  }) async => _ordered(query).skip(offset).take(limit).toList();

  @override
  Stream<TvSeries?> watchSeries(int id) =>
      _watch(() => _series.where((s) => s.id == id).firstOrNull);

  @override
  Stream<List<Episode>> watchEpisodes(int seriesId) => _watch(
    () => [
      for (final episode in _episodes[seriesId] ?? const <Episode>[])
        seenKeys.contains(episode.key) ? episode.copySeen() : episode,
    ],
  );
}

extension on Episode {
  Episode copySeen() => Episode(
    id: id,
    sourceId: sourceId,
    streamUrl: streamUrl,
    seriesId: seriesId,
    seriesTitle: seriesTitle,
    season: season,
    number: number,
    title: title,
    thumbnail: thumbnail,
    duration: duration,
    synopsis: synopsis,
    seen: true,
    progress: progress,
  );
}

/// Rechargements de détails demandés (série), comptés.
final class FakeSeriesDetails implements SeriesDetailsRepository {
  final List<int> requests = [];

  @override
  Future<void> refresh(TvSeries series) async => requests.add(series.id);
}

/// Progression enregistrée (RG9), en mémoire. [positions] donne la
/// position lue par les fiches ; [resume] la rangée « Reprendre » (US08).
final class FakeProgress implements PlaybackProgressRepository {
  FakeProgress({Map<ChannelKey, PlaybackPosition>? positions, this.resume})
    : positions = positions ?? {};

  final List<(ChannelKey, Duration, Duration?)> saves = [];
  final Map<ChannelKey, PlaybackPosition> positions;
  List<ResumeEntry>? resume;
  final List<ResumeKind> resumeRequests = [];

  @override
  Future<void> save(
    ChannelKey key, {
    required Duration position,
    Duration? duration,
  }) async => saves.add((key, position, duration));

  @override
  Stream<PlaybackPosition?> watch(ChannelKey key) =>
      Stream.value(positions[key]);

  @override
  Stream<List<ResumeEntry>> watchResume({
    ResumeKind kind = ResumeKind.all,
    int limit = resumeRailLimit,
  }) {
    resumeRequests.add(kind);
    final entries = [
      for (final entry in resume ?? const <ResumeEntry>[])
        if (switch (kind) {
          ResumeKind.all => true,
          ResumeKind.movies => entry is ResumeMovie,
          ResumeKind.series => entry is ResumeEpisode,
        })
          entry,
    ];
    return Stream.value(entries.take(limit).toList());
  }
}

/// Série fictive (noms de la charte), source 1 par défaut.
TvSeries testSeries(
  int id,
  String title, {
  int sourceId = 1,
  String? category,
  int? year,
  int seasonCount = 0,
  int episodeCount = 0,
  String? synopsis,
  String? genre,
  String? xtreamId,
  DateTime? addedAt,
}) => TvSeries(
  id: id,
  sourceId: sourceId,
  providerId: 'm3u:${normalizeName(title)}',
  title: title,
  category: category,
  year: year,
  seasonCount: seasonCount,
  episodeCount: episodeCount,
  synopsis: synopsis,
  genre: genre,
  xtreamId: xtreamId,
  addedAt: addedAt,
  sourceName: 'Maison',
);

/// Épisode fictif de la série [seriesId].
Episode testEpisode(
  int id, {
  required int seriesId,
  String seriesTitle = 'Kilomètre 0',
  int season = 1,
  required int number,
  String title = '',
  Duration? duration,
  String? synopsis,
  bool seen = false,
  int sourceId = 1,
  PlaybackPosition? progress,
  String? thumbnail,
}) => Episode(
  id: id,
  sourceId: sourceId,
  streamUrl: 'http://vod.example.test/series/$id.mkv',
  seriesId: seriesId,
  seriesTitle: seriesTitle,
  season: season,
  number: number,
  title: title,
  duration: duration,
  synopsis: synopsis,
  seen: seen,
  progress: progress,
  thumbnail: thumbnail,
);
