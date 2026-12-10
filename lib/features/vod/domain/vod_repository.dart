import 'movie.dart';

export 'movie.dart';

/// Films des sources actives (US06), lus dans la base locale.
///
/// Un catalogue peut compter des dizaines de milliers de films (RG11) :
/// l'écran les lit par pages ([moviesPage]) et ne charge les affiches qu'à
/// l'affichage.
abstract interface class VodRepository {
  /// Catégories, genres, années et nombre de films ; réémis à chaque
  /// changement (import, source activée ou supprimée).
  Stream<MovieCatalog> watchCatalog();

  /// Nombre de films de [query] ; réémis à chaque changement des films ou
  /// des favoris.
  Stream<int> watchCount(MovieQuery query);

  /// Films de [query] de [offset] à `offset + limit` exclus.
  Future<List<Movie>> moviesPage(
    MovieQuery query, {
    required int offset,
    required int limit,
  });

  /// Film d'id [id] ; `null` s'il a disparu (source rafraîchie ou
  /// supprimée).
  Stream<Movie?> watchMovie(int id);

  /// Autres films de la catégorie de [movie] (« Dans la même catégorie »).
  Future<List<Movie>> sameCategory(Movie movie, {int limit = 20});
}

/// Détails des films (RG10) : `get_vod_info` pour une source Xtream, gardé
/// [movieDetailsTtl] en base.
abstract interface class VodDetailsRepository {
  /// Détails de [movie] : ceux de la base s'ils ont moins de 7 jours, sinon
  /// relus chez le fournisseur. Hors ligne ou en cas d'échec, ceux de la
  /// base, même anciens ; `null` si rien n'est connu (M3U, ou premier
  /// chargement en échec). Ne lève pas.
  Future<MovieDetails?> details(Movie movie);
}
