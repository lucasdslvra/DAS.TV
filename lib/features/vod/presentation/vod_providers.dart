import 'dart:async';

import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/image_disk_cache.dart';
import '../../../core/network/network_provider.dart';
import '../../../core/utils/low_end_device.dart';
import '../../channels/domain/channel.dart';
import '../domain/playback_progress.dart';
import '../domain/poster_url.dart';
import '../domain/series_repository.dart';
import '../domain/vod_repository.dart';

Never _notWired(String name) => throw UnimplementedError(
  '$name : fourni par appProviderOverrides (app/providers.dart).',
);

/// Fourni par `app/providers.dart` (drift), ou par une doublure en test.
final vodRepositoryProvider = Provider<VodRepository>(
  (ref) => _notWired('vodRepositoryProvider'),
);

/// Détails des films (`get_vod_info`, RG10).
final vodDetailsRepositoryProvider = Provider<VodDetailsRepository>(
  (ref) => _notWired('vodDetailsRepositoryProvider'),
);

/// Catégories, genres, années et nombre de films des sources actives.
final movieCatalogProvider = StreamProvider.autoDispose<MovieCatalog>(
  (ref) => ref.watch(vodRepositoryProvider).watchCatalog(),
);

/// Au moins un film dans une source active : la section Films apparaît
/// dans la navigation (décision US06).
final hasMoviesProvider = Provider.autoDispose<bool>(
  (ref) => (ref.watch(movieCatalogProvider).value?.count ?? 0) > 0,
);

/// Nombre de films d'une requête (compteur de l'écran Films).
final movieCountProvider = StreamProvider.autoDispose.family<int, MovieQuery>(
  (ref, query) => ref.watch(vodRepositoryProvider).watchCount(query),
);

/// Films trouvés par la Recherche globale (US06) : les [searchMovieLimit]
/// premiers, dans l'ordre du fournisseur.
const int searchMovieLimit = 100;

final movieSearchProvider = FutureProvider.autoDispose
    .family<List<Movie>, String>(
      (ref, query) => ref
          .watch(vodRepositoryProvider)
          .moviesPage(
            MovieQuery(search: query),
            offset: 0,
            limit: searchMovieLimit,
          ),
    );

/// Accueil (demande du 14/12/2026) : les [homeRecentLimit] derniers films
/// et séries de la rubrique « Ajoutés récemment ».
const int homeRecentLimit = 15;

/// Derniers films ajoutés, relus à chaque changement du catalogue.
final recentMoviesProvider = FutureProvider.autoDispose<List<Movie>>((ref) {
  ref.watch(movieCatalogProvider);
  return ref
      .watch(vodRepositoryProvider)
      .moviesPage(
        const MovieQuery(section: MovieSection.recent),
        offset: 0,
        limit: homeRecentLimit,
      );
});

/// Film d'id donné ; `null` s'il a disparu.
final movieProvider = StreamProvider.autoDispose.family<Movie?, int>(
  (ref, id) => ref.watch(vodRepositoryProvider).watchMovie(id),
);

/// Détails du film d'id donné, chargés à l'ouverture de la fiche (RG10) ;
/// `null` si le film a disparu.
///
/// Clé : l'id, pas le film. Charger les détails met à jour le film en base,
/// qui est réémis ; la fiche ne relance pas le chargement pour autant.
final movieDetailsProvider = FutureProvider.autoDispose
    .family<MovieDetails?, int>((ref, id) async {
      final movie = await ref.read(vodRepositoryProvider).watchMovie(id).first;
      if (movie == null) return null;
      return ref.read(vodDetailsRepositoryProvider).details(movie);
    });

/// « Dans la même catégorie » que le film d'id donné (PC-09).
final sameCategoryProvider = FutureProvider.autoDispose
    .family<List<Movie>, int>((ref, id) async {
      final repository = ref.read(vodRepositoryProvider);
      final movie = await repository.watchMovie(id).first;
      return movie == null ? const [] : repository.sameCategory(movie);
    });

/// Affiche ou image de fond d'un film, chargée à l'affichage et gardée en
/// cache disque plafonné (RG11) ; `null` sans URL. Par défaut à la taille
/// des grilles ([posterThumbnailUrl]) ; [full] : en grand (fiche), en
/// [tmdbBackdropSize] au plus sur un appareil faible (T11).
/// [priority] (et [full]) : téléchargée avant les affiches en attente,
/// pour les images de la fiche qu'on vient d'ouvrir.
typedef PosterImage = ImageProvider? Function(
  String? url, {
  bool full,
  bool priority,
});

final posterImageProvider = Provider<PosterImage>((ref) {
  final cache = ref.watch(posterCacheProvider);
  final lowEnd = ref.watch(lowEndDeviceProvider);
  return (url, {full = false, priority = false}) => url == null || url.isEmpty
      ? null
      // Image d'une fiche : prioritaire, la fiche s'illustre avant que la
      // grille quittée ait fini de charger ses affiches.
      : CachedDiskImage(
          !full
              ? posterThumbnailUrl(url)
              : lowEnd
              ? backdropReducedUrl(url)
              : url,
          cache,
          priority: full || priority,
        );
});

/// Horloge de la présentation des films (badge « Nouveau ») ; remplacée en
/// test.
final movieClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Affiche d'un film dans une grille ou une rangée, à la taille des
/// grilles ([posterThumbnailUrl]) ; `null` sans affiche.
typedef MovieImage = ImageProvider? Function(Movie movie);

final movieImageProvider = Provider<MovieImage>((ref) {
  final posterImage = ref.watch(posterImageProvider);
  return (movie) => posterImage(movie.poster);
});

/// Attente du survol ou du focus avant de précharger : parcourir la grille
/// à la souris ou à la télécommande ne demande pas chaque film.
const Duration moviePrefetchDelay = Duration(milliseconds: 300);

/// Précharge les détails d'un film (`get_vod_info`, RG10) dès que
/// l'utilisateur s'y intéresse : la fiche s'ouvre déjà remplie. Le dépôt
/// garde le résultat 7 jours et partage un chargement en cours.
final movieDetailsPrefetcherProvider = Provider<MovieDetailsPrefetcher>((ref) {
  final prefetcher = MovieDetailsPrefetcher(
    ref.watch(vodDetailsRepositoryProvider),
  );
  ref.onDispose(prefetcher.dispose);
  return prefetcher;
});

final class MovieDetailsPrefetcher {
  MovieDetailsPrefetcher(this._details, {this.delay = moviePrefetchDelay});

  final VodDetailsRepository _details;
  final Duration delay;
  Timer? _timer;

  /// [movie] survolé, au focus ([now] faux : après [delay], si rien d'autre
  /// n'a pris sa place) ou sur le point d'être ouvert ([now]).
  void hint(Movie movie, {bool now = false}) {
    _timer?.cancel();
    if (!movie.fromXtream) return;
    if (now) {
      _load(movie);
    } else {
      _timer = Timer(delay, () => _load(movie));
    }
  }

  void _load(Movie movie) => unawaited(_details.details(movie));

  void dispose() => _timer?.cancel();
}

/// Séries (US07) : fournies par `app/providers.dart` (drift), ou par une
/// doublure en test.
final seriesRepositoryProvider = Provider<SeriesRepository>(
  (ref) => _notWired('seriesRepositoryProvider'),
);

/// Détails et épisodes des séries (`get_series_info`, RG10).
final seriesDetailsRepositoryProvider = Provider<SeriesDetailsRepository>(
  (ref) => _notWired('seriesDetailsRepositoryProvider'),
);

/// Progression de lecture des films et épisodes (RG9).
final playbackProgressRepositoryProvider = Provider<PlaybackProgressRepository>(
  (ref) => _notWired('playbackProgressRepositoryProvider'),
);

/// Catégories et nombre de séries des sources actives.
final seriesCatalogProvider = StreamProvider.autoDispose<SeriesCatalog>(
  (ref) => ref.watch(seriesRepositoryProvider).watchCatalog(),
);

/// Au moins une série dans une source active : la section Séries apparaît
/// dans la navigation (comme Films, décision US06).
final hasSeriesProvider = Provider.autoDispose<bool>(
  (ref) => (ref.watch(seriesCatalogProvider).value?.count ?? 0) > 0,
);

/// Nombre de séries d'une requête (compteur de l'écran Séries).
final seriesCountProvider = StreamProvider.autoDispose.family<int, SeriesQuery>(
  (ref, query) => ref.watch(seriesRepositoryProvider).watchCount(query),
);

/// Séries trouvées par la Recherche globale (US07) : les [searchMovieLimit]
/// premières, dans l'ordre du fournisseur.
final seriesSearchProvider = FutureProvider.autoDispose
    .family<List<TvSeries>, String>(
      (ref, query) => ref
          .watch(seriesRepositoryProvider)
          .seriesPage(
            SeriesQuery(search: query),
            offset: 0,
            limit: searchMovieLimit,
          ),
    );

/// Dernières séries ajoutées, relues à chaque changement du catalogue.
final recentSeriesProvider = FutureProvider.autoDispose<List<TvSeries>>((ref) {
  ref.watch(seriesCatalogProvider);
  return ref
      .watch(seriesRepositoryProvider)
      .seriesPage(
        const SeriesQuery(section: MovieSection.recent),
        offset: 0,
        limit: homeRecentLimit,
      );
});

/// Série d'id donné ; `null` si elle a disparu.
final seriesProvider = StreamProvider.autoDispose.family<TvSeries?, int>(
  (ref, id) => ref.watch(seriesRepositoryProvider).watchSeries(id),
);

/// Épisodes de la série d'id donné, dans l'ordre, avec la mention « vu ».
final episodesProvider = StreamProvider.autoDispose.family<List<Episode>, int>(
  (ref, id) => ref.watch(seriesRepositoryProvider).watchEpisodes(id),
);

/// Affiche d'une série dans une grille ou une rangée ; `null` sans
/// affiche.
typedef SeriesImage = ImageProvider? Function(TvSeries series);

final seriesImageProvider = Provider<SeriesImage>((ref) {
  final posterImage = ref.watch(posterImageProvider);
  return (series) => posterImage(series.poster);
});

/// Position enregistrée d'un film ou d'un épisode (US08) ; `null` s'il n'a
/// jamais été lancé.
final playbackPositionProvider = StreamProvider.autoDispose
    .family<PlaybackPosition?, ChannelKey>(
      (ref, key) => ref.watch(playbackProgressRepositoryProvider).watch(key),
    );

/// Rangée « Reprendre » (US08) : contenus entamés, du plus récent au plus
/// ancien.
final resumeEntriesProvider = StreamProvider.autoDispose
    .family<List<ResumeEntry>, ResumeKind>(
      (ref, kind) =>
          ref.watch(playbackProgressRepositoryProvider).watchResume(kind: kind),
    );
