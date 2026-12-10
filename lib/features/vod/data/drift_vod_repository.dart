import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/name_normalizer.dart';
import '../domain/playback_progress.dart';
import '../domain/vod_repository.dart';
import 'drift_playback_progress_repository.dart';
import 'xtream_vod_info_fetcher.dart';

/// Films dans drift (US06), limités aux sources actives.
///
/// Recherche sur `titre_normalise` par `LIKE` (sous-chaîne, accents et
/// casse ignorés), comme les chaînes (ADR 0019, 0027).
final class DriftVodRepository implements VodRepository {
  DriftVodRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  /// Début de la fenêtre de « Ajoutés récemment ».
  DateTime get _recentSince => _clock().toUtc().subtract(recentlyAddedWindow);

  @override
  Stream<MovieCatalog> watchCatalog() => _db
      .customSelect(
        'SELECT COUNT(*) AS n, SUM(v.ajoute_le >= ?) AS recents '
        'FROM vod_items v INNER JOIN sources s ON s.id = v.source_id '
        "WHERE s.active = 1 AND v.type = 'movie'",
        variables: [Variable.withDateTime(_recentSince)],
        readsFrom: {_db.vodItems, _db.sources},
      )
      .watchSingle()
      .asyncMap(
        (row) => _catalog(
          count: row.read<int>('n'),
          recentCount: row.readNullable<int>('recents') ?? 0,
        ),
      )
      .distinct();

  Future<MovieCatalog> _catalog({
    required int count,
    required int recentCount,
  }) async {
    if (count == 0) return MovieCatalog.empty;
    const from =
        'FROM vod_items v INNER JOIN sources s ON s.id = v.source_id '
        "WHERE s.active = 1 AND v.type = 'movie'";
    final categories = await _db
        .customSelect(
          'SELECT v.categorie AS categorie $from GROUP BY v.categorie '
          'ORDER BY v.categorie IS NULL, MIN(v.source_id), MIN(v.position)',
        )
        .map((row) => row.readNullable<String>('categorie'))
        .get();
    final years = await _db
        .customSelect(
          'SELECT DISTINCT v.annee AS annee $from AND v.annee IS NOT NULL '
          'ORDER BY v.annee DESC',
        )
        .map((row) => row.read<int>('annee'))
        .get();
    final genreSets = await _db
        .customSelect(
          'SELECT DISTINCT v.genres AS genres $from AND v.genres IS NOT NULL',
        )
        .map((row) => MovieGenre.decode(row.read<String>('genres')))
        .get();
    final genres = {for (final set in genreSets) ...set};
    return MovieCatalog(
      count: count,
      categories: categories,
      genres: [
        for (final genre in MovieGenre.values)
          if (genres.contains(genre)) genre,
      ],
      years: years,
      recentCount: recentCount,
    );
  }

  @override
  Stream<int> watchCount(MovieQuery query) {
    final items = _db.vodItems;
    final count = items.id.count();
    final select = _db.selectOnly(items).join(_joins(query, useColumns: false))
      ..addColumns([count])
      ..where(_where(query));
    return select.watchSingle().map((row) => row.read(count) ?? 0);
  }

  @override
  Future<List<Movie>> moviesPage(
    MovieQuery query, {
    required int offset,
    required int limit,
  }) async {
    final items = _db.vodItems;
    final select = _db.select(items).join(_joins(query))
      ..where(_where(query))
      ..orderBy(_order(query))
      ..limit(limit, offset: offset);
    final rows = await select.get();
    return [for (final row in rows) _movie(row)];
  }

  @override
  Stream<Movie?> watchMovie(int id) {
    final items = _db.vodItems;
    final sources = _db.sources;
    final select = _db.select(items).join([
      innerJoin(sources, sources.id.equalsExp(items.sourceId)),
    ])..where(items.id.equals(id) & sources.active.equals(true));
    return select.watchSingleOrNull().map(
      (row) => row == null
          ? null
          : movieFromRows(row.readTable(items), row.readTable(sources)),
    );
  }

  @override
  Future<List<Movie>> sameCategory(Movie movie, {int limit = 20}) async {
    final items = _db.vodItems;
    final category = movie.category;
    final query = MovieQuery(
      section: MovieSection.category,
      category: category,
    );
    final select = _db.select(items).join(_joins(query))
      ..where(_where(query) & items.id.equals(movie.id).not())
      ..orderBy(_order(query))
      ..limit(limit);
    final rows = await select.get();
    return [for (final row in rows) _movie(row)];
  }

  List<Join> _joins(MovieQuery query, {bool useColumns = true}) {
    final items = _db.vodItems;
    final favorites = _db.favorites;
    return [
      innerJoin(
        _db.sources,
        _db.sources.id.equalsExp(items.sourceId),
        useColumns: useColumns,
      ),
      // Favoris : jointure interne, un favori dont le film a disparu reste
      // masqué.
      if (!query.isSearching && query.section == MovieSection.favorites)
        innerJoin(
          favorites,
          favorites.sourceId.equalsExp(items.sourceId) &
              favorites.streamUrl.equalsExp(items.streamUrl),
          useColumns: false,
        ),
      // Position enregistrée : barre de reprise des affiches (US08), et
      // rubrique « Vues récemment » (condition dans [_where]).
      if (useColumns || _watched(query))
        leftOuterJoin(
          _db.playbackProgress,
          _db.playbackProgress.sourceId.equalsExp(items.sourceId) &
              _db.playbackProgress.streamUrl.equalsExp(items.streamUrl),
          useColumns: useColumns,
        ),
    ];
  }

  static bool _watched(MovieQuery query) =>
      !query.isSearching && query.section == MovieSection.watched;

  /// Film d'une ligne de la jointure, avec sa position enregistrée.
  Movie _movie(TypedResult row) {
    final item = row.readTable(_db.vodItems);
    return movieFromRows(
      item,
      row.readTable(_db.sources),
      progress: playbackPositionFromData(
        row.readTableOrNull(_db.playbackProgress),
        fallbackDuration: item.dureeS,
      ),
    );
  }

  Expression<bool> _where(MovieQuery query) {
    final items = _db.vodItems;
    var where =
        _db.sources.active.equals(true) & items.type.equalsValue(VodKind.movie);
    if (query.isSearching) {
      // La recherche porte sur tous les films, quelle que soit la rubrique.
      where =
          where &
          items.titreNormalise.like(
            '%${_escapeLike(normalizeName(query.search))}%',
            escapeChar: _likeEscape,
          );
    } else if (_watched(query)) {
      where = where & _db.playbackProgress.sourceId.isNotNull();
    } else if (query.section == MovieSection.recent) {
      where = where & items.ajouteLe.isBiggerOrEqualValue(_recentSince);
    } else if (query.section == MovieSection.category) {
      final category = query.category;
      where =
          where &
          (category == null
              ? items.categorie.isNull()
              : items.categorie.equals(category));
    }
    if (query.genre case final genre?) {
      where = where & items.genres.like('%,${genre.name},%');
    }
    if (query.year case final year?) {
      where = where & items.annee.equals(year);
    }
    return where;
  }

  List<OrderingTerm> _order(MovieQuery query) {
    final items = _db.vodItems;
    final providerOrder = [
      OrderingTerm.asc(items.sourceId),
      OrderingTerm.asc(items.position),
    ];
    if (query.isSearching) return providerOrder;
    // Derniers ajoutés d'abord, films sans date à la fin, dans l'ordre du
    // fournisseur. À date égale
    // (films apparus au même rafraîchissement d'une playlist M3U), le
    // numéro Xtream le plus grand d'abord : les serveurs Xtream numérotent
    // les films dans l'ordre de leur ajout. Puis l'ordre du fournisseur.
    final latestFirst = [
      OrderingTerm(
        expression: items.ajouteLe,
        mode: OrderingMode.desc,
        nulls: NullsOrder.last,
      ),
      OrderingTerm.desc(_streamNumber),
      ...providerOrder,
    ];
    return switch (query.section) {
      // « Ajoutés récemment » : le dernier mois ; « Tous » : tout le
      // catalogue, dans le même ordre.
      MovieSection.recent || MovieSection.all => latestFirst,
      MovieSection.favorites => [
        OrderingTerm.desc(_db.favorites.ajouteLe),
        ...providerOrder,
      ],
      MovieSection.watched => [
        OrderingTerm.desc(_db.playbackProgress.majLe),
        ...providerOrder,
      ],
      MovieSection.category => providerOrder,
    };
  }

  /// Numéro en tête du dernier segment de l'URL (`…/movie/…/501.mkv` →
  /// 501), 0 sans numéro. 0 aussi pour un film sans date : les films sans
  /// date (catalogue du premier import d'une playlist M3U) restent dans
  /// l'ordre du fournisseur.
  static const _streamNumber = CustomExpression<int>(
    'CASE WHEN vod_items.ajoute_le IS NULL THEN 0 ELSE '
    'CAST(substr(vod_items.stream_url, '
    "length(rtrim(vod_items.stream_url, '0123456789.$_extensionChars')) + 1) "
    'AS INTEGER) END',
  );

  static const _extensionChars =
      'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ';

  static const _likeEscape = r'\';

  /// Protège les jokers de `LIKE` : « 50% » cherche « 50% », pas « 50 ».
  static String _escapeLike(String text) => text.replaceAllMapped(
    RegExp(r'[\\%_]'),
    (match) => '$_likeEscape${match[0]}',
  );
}

/// Film d'une ligne de `vod_items` et de sa source.
Movie movieFromRows(
  VodItemRow row,
  SourceRow source, {
  PlaybackPosition? progress,
}) => movieFromItem(
  row,
  sourceName: source.nom,
  xtreamSource: source.type == SourceKind.xtream,
  userAgent: source.userAgent,
  referer: source.referer,
  progress: progress,
);

/// Film d'une ligne de `vod_items`, avec ce qu'il faut de sa source.
Movie movieFromItem(
  VodItemRow row, {
  String? sourceName,
  bool xtreamSource = false,
  String? userAgent,
  String? referer,
  PlaybackPosition? progress,
}) {
  final seconds = row.dureeS;
  return Movie(
    id: row.id,
    sourceId: row.sourceId,
    streamUrl: row.streamUrl,
    title: row.titre,
    poster: row.affiche,
    category: row.categorie,
    year: row.annee,
    duration: seconds == null || seconds <= 0
        ? null
        : Duration(seconds: seconds),
    rating: row.note,
    quality: VideoQuality.parse(row.qualite),
    genres: MovieGenre.decode(row.genres),
    releasedAt: row.sortieLe?.toUtc(),
    addedAt: row.ajouteLe?.toUtc(),
    sourceName: sourceName,
    fromXtream: xtreamSource || XtreamMovieLink.parse(row.streamUrl) != null,
    progress: progress,
    userAgent: userAgent,
    referer: referer,
  );
}
