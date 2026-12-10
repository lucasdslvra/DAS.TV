import 'series.dart';

export 'series.dart';

/// Séries des sources actives (US07), lues dans la base locale.
///
/// Comme les films, une source peut compter des milliers de séries :
/// l'écran les lit par pages ([seriesPage]).
abstract interface class SeriesRepository {
  /// Catégories et nombre de séries ; réémis à chaque changement.
  Stream<SeriesCatalog> watchCatalog();

  /// Nombre de séries de [query] ; réémis à chaque changement des séries
  /// ou des favoris.
  Stream<int> watchCount(SeriesQuery query);

  /// Séries de [query] de [offset] à `offset + limit` exclus.
  Future<List<TvSeries>> seriesPage(
    SeriesQuery query, {
    required int offset,
    required int limit,
  });

  /// Série d'id [id] ; `null` si elle a disparu (source supprimée ou
  /// désactivée, série retirée par le fournisseur).
  Stream<TvSeries?> watchSeries(int id);

  /// Épisodes de la série [seriesId], dans l'ordre saison puis numéro, avec
  /// la mention « vu » (RG9) ; réémis quand la progression change.
  Stream<List<Episode>> watchEpisodes(int seriesId);
}

/// Détails des séries (RG10) : `get_series_info` pour une série Xtream,
/// gardé [seriesDetailsTtl] en base.
abstract interface class SeriesDetailsRepository {
  /// Recharge chez le fournisseur les détails et épisodes de [series] s'ils
  /// ont plus de 7 jours ou n'ont jamais été lus ; ce qui change en base est
  /// réémis par [SeriesRepository]. Hors ligne ou en cas d'échec, la base
  /// garde ce qu'elle a. Sans effet pour une série M3U. Ne lève pas.
  Future<void> refresh(TvSeries series);
}
