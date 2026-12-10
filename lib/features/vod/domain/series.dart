import '../../../core/utils/name_normalizer.dart';
import '../../channels/domain/channel.dart';
import 'movie.dart';
import 'playback_position.dart';

export 'movie.dart';

/// Préfixe de la clé de favori d'une série : une série n'a pas d'URL de
/// flux, son favori tient par la source et l'identifiant du fournisseur,
/// stables d'un rafraîchissement à l'autre (US07).
const String seriesFavoritePrefix = 'series:';

/// Série d'une source (US07) : catalogue `get_series` d'un compte Xtream, ou
/// épisodes d'une playlist M3U regroupés par nom (RG8).
final class TvSeries {
  const TvSeries({
    required this.id,
    required this.sourceId,
    required this.providerId,
    required this.title,
    this.poster,
    this.backdrop,
    this.category,
    this.synopsis,
    this.cast,
    this.year,
    this.rating,
    this.genre,
    this.addedAt,
    this.seasonCount = 0,
    this.episodeCount = 0,
    this.sourceName,
    this.xtreamId,
    this.detailsUpdatedAt,
  });

  /// Id interne : stable tant que la série reste dans sa source.
  final int id;
  final int sourceId;

  /// `series_id` Xtream, ou `m3u:` et le nom normalisé de la série.
  final String providerId;
  final String title;

  /// Affiche, chargée à l'affichage (RG11).
  final String? poster;

  /// Image de fond (`backdrop_path`).
  final String? backdrop;
  final String? category;
  final String? synopsis;
  final String? cast;
  final int? year;

  /// Note sur 10.
  final double? rating;

  /// Genre tel que le fournisseur l'écrit (« Drame, Aventure »).
  final String? genre;

  /// Date d'ajout chez le fournisseur, sinon date du rafraîchissement où la
  /// série est apparue ; `null` pour une série du premier import d'une
  /// source sans dates.
  final DateTime? addedAt;

  /// Saisons et épisodes connus : 0 tant que `get_series_info` n'a pas été
  /// lu pour une série Xtream.
  final int seasonCount;
  final int episodeCount;
  final String? sourceName;

  /// `series_id` Xtream : source Xtream, ou playlist M3U générée par un
  /// serveur Xtream et rapprochée de `get_series`. Les épisodes et détails
  /// viennent alors de `get_series_info` (RG10).
  final String? xtreamId;

  bool get fromXtream => xtreamId != null;

  /// Dernier chargement de `get_series_info`, en UTC ; `null` : jamais.
  final DateTime? detailsUpdatedAt;

  /// Clé du favori de la série ([seriesFavoritePrefix]).
  ChannelKey get favoriteKey =>
      ChannelKey(sourceId, '$seriesFavoritePrefix$providerId');

  @override
  String toString() => 'TvSeries($id, $sourceId, $title)';
}

/// Épisode d'une série (US07), lu comme un film par le lecteur.
final class Episode implements VodPlayable {
  const Episode({
    required this.id,
    required this.sourceId,
    required this.streamUrl,
    required this.seriesId,
    required this.seriesTitle,
    required this.season,
    required this.number,
    this.title = '',
    this.thumbnail,
    this.duration,
    this.synopsis,
    this.seen = false,
    this.progress,
    this.userAgent,
    this.referer,
  });

  @override
  final int id;
  @override
  final int sourceId;
  @override
  final String streamUrl;
  final int seriesId;
  final String seriesTitle;
  final int season;
  final int number;

  /// Titre propre de l'épisode (« La frontière ») ; vide si le fournisseur
  /// n'en donne pas : l'écran affiche alors « Épisode 4 ».
  @override
  final String title;

  /// Vignette (`movie_image`) ou logo de l'entrée M3U.
  final String? thumbnail;
  @override
  final Duration? duration;
  final String? synopsis;

  /// Vu à plus de 90 % (RG9).
  final bool seen;

  /// Position enregistrée ; `null` si l'épisode n'a jamais été lancé.
  final PlaybackPosition? progress;

  /// Entamé : la fiche propose « Reprendre » (US08).
  bool get isResumable => progress?.isResumable ?? false;
  @override
  final String? userAgent;
  @override
  final String? referer;

  @override
  ChannelKey get key => ChannelKey(sourceId, streamUrl);

  @override
  String toString() => 'Episode($id, S$season E$number)';
}

/// Épisodes d'une série dans l'ordre : saison, numéro. La liste reçue est
/// déjà dans l'ordre du dépôt.
extension EpisodeOrder on List<Episode> {
  /// Saisons présentes, dans l'ordre.
  List<int> get seasons => [
    for (final season in {for (final episode in this) episode.season}) season,
  ];

  /// Épisodes de [season].
  List<Episode> ofSeason(int season) => [
    for (final episode in this)
      if (episode.season == season) episode,
  ];

  /// Épisode qui suit [current] (saison suivante comprise) ; `null` après le
  /// dernier.
  Episode? after(Episode current) {
    final index = indexWhere((episode) => episode.id == current.id);
    if (index < 0 || index + 1 >= length) return null;
    return this[index + 1];
  }

  /// Premier épisode pas encore vu, sinon le premier ; `null` sans épisode.
  Episode? get firstUnseen {
    for (final episode in this) {
      if (!episode.seen) return episode;
    }
    return isEmpty ? null : first;
  }

  /// Épisode du bouton principal de la fiche (US08) : le dernier regardé
  /// s'il est entamé (« Reprendre S1 · É4 »), sinon [firstUnseen]
  /// (« Lecture S1 · É5 »).
  Episode? get resumeTarget {
    Episode? last;
    for (final episode in this) {
      final updated = episode.progress?.updatedAt;
      if (updated == null) continue;
      if (last == null || updated.isAfter(last.progress!.updatedAt)) {
        last = episode;
      }
    }
    if (last != null && last.isResumable) return last;
    return firstUnseen;
  }
}

/// Séries demandées à l'écran Séries ou à la Recherche : rubrique et
/// recherche dans le titre (US07).
final class SeriesQuery {
  const SeriesQuery({
    this.section = MovieSection.all,
    this.category,
    this.search = '',
  });

  final MovieSection section;

  /// Catégorie de [MovieSection.category] ; `null` : sans catégorie.
  final String? category;

  /// Texte cherché dans le titre, dès le 2e caractère ; il porte alors sur
  /// toutes les séries, quelle que soit la rubrique.
  final String search;

  bool get isSearching => normalizeName(search).length >= minMovieSearchLength;

  SeriesQuery copyWith({
    MovieSection? section,
    String? Function()? category,
    String? search,
  }) => SeriesQuery(
    section: section ?? this.section,
    category: category == null ? this.category : category(),
    search: search ?? this.search,
  );

  @override
  bool operator ==(Object other) =>
      other is SeriesQuery &&
      other.section == section &&
      other.category == category &&
      other.search == search;

  @override
  int get hashCode => Object.hash(section, category, search);

  @override
  String toString() => 'SeriesQuery(${section.name})';
}

/// Ce que le catalogue des séries permet de filtrer (chips).
final class SeriesCatalog {
  const SeriesCatalog({
    this.count = 0,
    this.categories = const [],
    this.recentCount = 0,
    this.watchedCount = 0,
  });

  static const SeriesCatalog empty = SeriesCatalog();

  /// Séries des sources actives.
  final int count;

  /// Catégories, dans l'ordre des sources puis du fournisseur ; `null` pour
  /// les séries sans catégorie, en dernier.
  final List<String?> categories;

  /// Séries ajoutées depuis au plus [recentlyAddedWindow].
  final int recentCount;

  /// Séries dont au moins un épisode a été regardé (« Vues récemment »).
  final int watchedCount;

  @override
  bool operator ==(Object other) {
    if (other is! SeriesCatalog ||
        other.count != count ||
        other.recentCount != recentCount ||
        other.watchedCount != watchedCount ||
        other.categories.length != categories.length) {
      return false;
    }
    for (var i = 0; i < categories.length; i++) {
      if (other.categories[i] != categories[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode =>
      Object.hash(count, recentCount, watchedCount, Object.hashAll(categories));
}

/// Durée de conservation des détails d'une série (RG10).
const Duration seriesDetailsTtl = movieDetailsTtl;
