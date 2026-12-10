import '../../../core/utils/name_normalizer.dart';
import '../../channels/domain/channel.dart';
import 'movie_metadata.dart';
import 'playback_position.dart';
import 'vod_playable.dart';

export 'movie_metadata.dart';
export 'vod_playable.dart';

/// Un badge « Nouveau » s'affiche sur un film sorti depuis au plus 31
/// jours (décision US06).
const Duration newMovieWindow = Duration(days: 31);

/// Chip « Ajoutés récemment » : films ajoutés par leur source depuis au plus
/// un mois.
const Duration recentlyAddedWindow = Duration(days: 31);

/// Film d'une source (US06), identifié par la clé stable source + URL de
/// flux, comme une chaîne ([ChannelKey]) : favoris, détails et progression
/// y sont rattachés.
///
/// [streamUrl] peut contenir des identifiants (M3U, ADR 0002) : jamais
/// affichée ni journalisée ; [toString] ne la montre pas.
final class Movie implements VodPlayable {
  const Movie({
    required this.id,
    required this.sourceId,
    required this.streamUrl,
    required this.title,
    this.poster,
    this.category,
    this.year,
    this.duration,
    this.rating,
    this.quality,
    this.genres = const {},
    this.releasedAt,
    this.addedAt,
    this.sourceName,
    this.fromXtream = false,
    this.progress,
    this.userAgent,
    this.referer,
  });

  /// Id interne, valable jusqu'au prochain rafraîchissement de la source.
  @override
  final int id;
  @override
  final int sourceId;
  @override
  final String streamUrl;
  @override
  final String title;

  /// URL de l'affiche, chargée à l'affichage (RG11).
  final String? poster;

  /// `group-title` M3U ou catégorie Xtream.
  final String? category;
  final int? year;
  @override
  final Duration? duration;

  /// Note sur 10.
  final double? rating;
  final VideoQuality? quality;
  final Set<MovieGenre> genres;

  /// Date de sortie, quand le fournisseur la donne.
  final DateTime? releasedAt;

  /// Date d'ajout au catalogue du fournisseur (Xtream), sinon date du
  /// rafraîchissement où le film est apparu ; `null` pour un film du
  /// premier import d'une source sans dates.
  final DateTime? addedAt;
  final String? sourceName;

  /// Source Xtream, ou playlist M3U générée par un serveur Xtream : les
  /// détails viennent de `get_vod_info` (RG10).
  final bool fromXtream;

  /// Position enregistrée, lue avec les pages de la grille (barre de
  /// reprise des affiches, US08) ; `null` ailleurs ou si le film n'a jamais
  /// été lancé.
  final PlaybackPosition? progress;

  /// En-têtes de la source.
  @override
  final String? userAgent;
  @override
  final String? referer;

  @override
  ChannelKey get key => ChannelKey(sourceId, streamUrl);

  /// Sorti depuis au plus [newMovieWindow] à [now].
  bool isNewAt(DateTime now) {
    final released = releasedAt;
    if (released == null || released.isAfter(now)) return false;
    return now.difference(released) <= newMovieWindow;
  }

  @override
  String toString() => 'Movie($id, $sourceId, $title)';
}

/// Détails d'un film (RG10) : catalogue complété par `get_vod_info`.
final class MovieDetails {
  const MovieDetails({
    this.synopsis,
    this.cast,
    this.director,
    this.genre,
    this.trailer,
    this.duration,
    this.year,
    this.rating,
    this.backdrop,
    this.quality,
    this.releasedAt,
    required this.updatedAt,
  });

  final String? synopsis;
  final String? cast;
  final String? director;

  /// Genre tel que le fournisseur l'écrit (« Drame, Thriller »).
  final String? genre;

  /// Bande-annonce : identifiant YouTube ou URL.
  final String? trailer;
  final Duration? duration;
  final int? year;
  final double? rating;

  /// Image de fond (`backdrop_path`).
  final String? backdrop;
  final VideoQuality? quality;
  final DateTime? releasedAt;

  /// Date du chargement, en UTC : les détails sont gardés 7 jours.
  final DateTime updatedAt;
}

/// Durée de conservation des détails (RG10).
const Duration movieDetailsTtl = Duration(days: 7);

/// Rubrique de l'écran Films (US06) ou Séries (US07), choisie par les
/// chips.
enum MovieSection {
  /// Films ajoutés par leur source depuis au plus [recentlyAddedWindow],
  /// les derniers d'abord (« Ajoutés récemment »).
  recent,

  /// Tous les films, dans l'ordre du fournisseur (« Tous »).
  all,

  /// Films favoris, les derniers ajoutés aux favoris d'abord.
  favorites,

  /// Une catégorie du fournisseur.
  category,

  /// Contenus dont la lecture a commencé, les derniers regardés d'abord
  /// (« Vues récemment » de l'écran Séries ; demande du 10/12/2026). Pas de
  /// chip côté Films : la rangée « Reprendre » les montre (US08).
  watched,
}

/// Plus petite recherche prise en compte, comme pour les chaînes.
const int minMovieSearchLength = minSearchLength;

/// Films demandés à l'écran Films ou à la Recherche : rubrique, filtres
/// Genre et Année, recherche dans le titre.
final class MovieQuery {
  const MovieQuery({
    this.section = MovieSection.all,
    this.category,
    this.genre,
    this.year,
    this.search = '',
  });

  final MovieSection section;

  /// Catégorie de [MovieSection.category] ; `null` : sans catégorie.
  final String? category;
  final MovieGenre? genre;
  final int? year;

  /// Texte cherché dans le titre (accents et casse ignorés), dès le 2e
  /// caractère ; il porte alors sur tous les films, quelle que soit la
  /// rubrique.
  final String search;

  bool get isSearching => normalizeName(search).length >= minMovieSearchLength;

  MovieQuery copyWith({
    MovieSection? section,
    String? Function()? category,
    MovieGenre? Function()? genre,
    int? Function()? year,
    String? search,
  }) => MovieQuery(
    section: section ?? this.section,
    category: category == null ? this.category : category(),
    genre: genre == null ? this.genre : genre(),
    year: year == null ? this.year : year(),
    search: search ?? this.search,
  );

  @override
  bool operator ==(Object other) =>
      other is MovieQuery &&
      other.section == section &&
      other.category == category &&
      other.genre == genre &&
      other.year == year &&
      other.search == search;

  @override
  int get hashCode => Object.hash(section, category, genre, year, search);

  @override
  String toString() =>
      'MovieQuery(${section.name}, genre: ${genre?.name}, year: $year)';
}

/// Ce que le catalogue de films permet de filtrer (chips et filtres).
final class MovieCatalog {
  const MovieCatalog({
    this.count = 0,
    this.categories = const [],
    this.genres = const [],
    this.years = const [],
    this.recentCount = 0,
  });

  static const MovieCatalog empty = MovieCatalog();

  /// Films des sources actives.
  final int count;

  /// Catégories, dans l'ordre des sources puis du fournisseur ; `null` pour
  /// les films sans catégorie, en dernier.
  final List<String?> categories;

  /// Genres reconnus, dans l'ordre de [MovieGenre].
  final List<MovieGenre> genres;

  /// Années connues, de la plus récente à la plus ancienne.
  final List<int> years;

  /// Films ajoutés depuis au plus [recentlyAddedWindow] : le chip
  /// « Ajoutés récemment » n'apparaît que s'il y en a.
  final int recentCount;

  @override
  bool operator ==(Object other) =>
      other is MovieCatalog &&
      other.count == count &&
      other.recentCount == recentCount &&
      _listEquals(other.categories, categories) &&
      _listEquals(other.genres, genres) &&
      _listEquals(other.years, years);

  @override
  int get hashCode => Object.hash(
    count,
    recentCount,
    Object.hashAll(categories),
    Object.hashAll(genres),
    Object.hashAll(years),
  );
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
