import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/app_log.dart';
import '../domain/vod_repository.dart';
import 'xtream_vod_catalog.dart';

/// Lit la réponse de `get_vod_info` pour un film d'une source Xtream.
/// Lève une exception en cas d'échec (réseau, coffre, film inconnu) : elle
/// ne doit porter aucune URL (ADR 0002).
typedef VodInfoFetcher = Future<String> Function(Movie movie);

/// Détails des films dans `vod_details` (RG10).
///
/// Pour un film Xtream, ou d'une playlist M3U générée par un serveur Xtream
/// ([Movie.fromXtream]), `get_vod_info` est appelé à l'ouverture de la fiche
/// si la base n'a rien de moins de [movieDetailsTtl] ; le résultat est
/// gardé, et ce qu'il apprend (année, durée, genres…) est reporté sur le
/// film. Un autre film M3U n'a que ce que la playlist donne.
final class DriftVodDetailsRepository implements VodDetailsRepository {
  DriftVodDetailsRepository(
    this._db, {
    required this._fetchInfo,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final VodInfoFetcher _fetchInfo;
  final DateTime Function() _clock;

  /// Chargements en cours, par film : un préchargement (survol, focus) et
  /// l'ouverture de la fiche qui le suit partagent le même appel.
  final Map<(int, String), Future<MovieDetails?>> _loading = {};

  @override
  Future<MovieDetails?> details(Movie movie) async {
    final cached = await _cached(movie);
    if (!movie.fromXtream) return cached;
    final now = _clock().toUtc();
    if (cached != null && now.difference(cached.updatedAt) < movieDetailsTtl) {
      return cached;
    }
    final key = (movie.sourceId, movie.streamUrl);
    return _loading[key] ??= _load(movie, cached, now).whenComplete(() {
      // Sans `=>` : rendre le futur retiré ferait attendre le futur sur
      // lui-même.
      _loading.remove(key);
    });
  }

  Future<MovieDetails?> _load(
    Movie movie,
    MovieDetails? cached,
    DateTime now,
  ) async {
    try {
      final body = await _fetchInfo(movie);
      final details = parseVodInfo(body, fetchedAt: now);
      if (details == null) {
        AppLog.warning('Détails du film illisibles');
        return cached;
      }
      await _save(movie, details);
      return details;
    } on Object catch (error) {
      // Hors ligne ou serveur en échec : les détails anciens valent mieux
      // que rien.
      AppLog.warning('Détails du film indisponibles', error: error);
      return cached;
    }
  }

  Future<MovieDetails?> _cached(Movie movie) async {
    final row =
        await (_db.select(_db.vodDetails)..where(
              (d) =>
                  d.sourceId.equals(movie.sourceId) &
                  d.streamUrl.equals(movie.streamUrl),
            ))
            .getSingleOrNull();
    if (row == null) return null;
    final seconds = row.dureeS;
    return MovieDetails(
      synopsis: row.synopsis,
      cast: row.casting,
      director: row.realisateur,
      genre: row.genre,
      trailer: row.bandeAnnonce,
      duration: seconds == null ? null : Duration(seconds: seconds),
      year: row.annee,
      rating: row.note,
      backdrop: row.fond,
      quality: VideoQuality.parse(row.qualite),
      releasedAt: row.sortieLe?.toUtc(),
      updatedAt: row.majLe.toUtc(),
    );
  }

  Future<void> _save(Movie movie, MovieDetails details) =>
      _db.transaction(() async {
        await _db
            .into(_db.vodDetails)
            .insertOnConflictUpdate(
              VodDetailsCompanion.insert(
                sourceId: movie.sourceId,
                streamUrl: movie.streamUrl,
                synopsis: Value(details.synopsis),
                casting: Value(details.cast),
                realisateur: Value(details.director),
                genre: Value(details.genre),
                bandeAnnonce: Value(details.trailer),
                dureeS: Value(details.duration?.inSeconds),
                annee: Value(details.year),
                note: Value(details.rating),
                fond: Value(details.backdrop),
                qualite: Value(details.quality?.name),
                sortieLe: Value(details.releasedAt),
                majLe: details.updatedAt,
              ),
            );
        // Filtres et badges de l'écran Films : ce que les détails apprennent
        // vaut aussi pour la grille.
        final genres = {...movie.genres, ...MovieGenre.parse(details.genre)};
        await (_db.update(_db.vodItems)..where(
              (v) =>
                  v.sourceId.equals(movie.sourceId) &
                  v.streamUrl.equals(movie.streamUrl),
            ))
            .write(
              VodItemsCompanion(
                annee: Value(details.year ?? movie.year),
                dureeS: Value(
                  details.duration?.inSeconds ?? movie.duration?.inSeconds,
                ),
                note: Value(details.rating ?? movie.rating),
                qualite: Value((details.quality ?? movie.quality)?.name),
                sortieLe: Value(details.releasedAt ?? movie.releasedAt),
                genres: Value(
                  MovieGenre.encode(MovieGenre.values.where(genres.contains)),
                ),
              ),
            );
      });
}
