import 'dart:convert';
import 'dart:typed_data';

import '../../../core/utils/name_normalizer.dart';
import '../../sources/data/xtream_catalog.dart' show parseXtreamCategories;
import '../domain/movie.dart';
import 'movie_entry.dart';
import 'series_entry.dart';

/// Films d'un compte Xtream (US06), lus dans les réponses JSON de
/// `get_vod_streams` et `get_vod_categories`.
///
/// Chaque URL est stockée **sans identifiants** : `/movie/{stream_id}.{ext}`
/// (ADR 0002), reconstruite à la lecture. `stream_icon` devient l'affiche,
/// le nom de la catégorie la catégorie, `added` la date d'ajout. Année,
/// date de sortie et genre sont lus quand le serveur les donne (`year`,
/// `releaseDate`, `genre`) ; à défaut, genres et qualité se déduisent du
/// titre et de la catégorie (ADR 0027).
///
/// Renvoie `null` si [streams] n'est pas une liste JSON. Une entrée sans
/// `stream_id` numérique est ignorée.
List<MovieEntry>? prepareXtreamMovies({
  required Uint8List streams,
  required Uint8List categories,
}) {
  final Object? decoded;
  try {
    decoded = jsonDecode(utf8.decode(streams, allowMalformed: true));
  } on FormatException {
    return null;
  }
  if (decoded is! List) return null;
  final groups = parseXtreamCategories(categories);
  final movies = <MovieEntry>[];
  for (final item in decoded) {
    if (item is! Map) continue;
    final id = _id(item['stream_id']);
    if (id == null || !_digits.hasMatch(id)) continue;
    final title = _text(item['name']) ?? '';
    final category = groups[_id(item['category_id'])];
    final extension = _text(item['container_extension'])?.toLowerCase();
    final ext = extension != null && _extension.hasMatch(extension)
        ? extension
        : 'mp4';
    final released = _date(item['releaseDate'] ?? item['release_date']);
    final genre = _text(item['genre']);
    movies.add(
      MovieEntry(
        title: title,
        url: '/movie/$id.$ext',
        poster: _httpUrl(item['stream_icon']),
        category: category,
        year: _year(item['year']) ?? released?.year ?? yearFromTitle(title),
        rating: _rating(item['rating']),
        extension: ext,
        genres: {...MovieGenre.parse(genre), ...MovieGenre.parse(category)},
        quality:
            VideoQuality.fromText(title) ?? VideoQuality.fromText(category),
        releasedAt: released,
        addedAt: _timestamp(item['added']),
      ),
    );
  }
  return movies;
}

/// Détails lus dans la réponse de `get_vod_info` (RG10) ; `null` si elle
/// n'est pas un objet JSON avec `info`.
MovieDetails? parseVodInfo(String body, {required DateTime fetchedAt}) {
  final Object? decoded;
  try {
    decoded = jsonDecode(body);
  } on FormatException {
    return null;
  }
  if (decoded is! Map) return null;
  final info = decoded['info'];
  // Certains serveurs répondent `"info": []` pour un film sans détails.
  if (info is! Map) {
    return decoded.containsKey('info')
        ? MovieDetails(updatedAt: fetchedAt.toUtc())
        : null;
  }
  final released = _date(info['releasedate'] ?? info['release_date']);
  final seconds = _int(info['duration_secs']) ?? _clock(info['duration']);
  final video = info['video'];
  final backdrop = info['backdrop_path'];
  return MovieDetails(
    synopsis: _text(info['plot']) ?? _text(info['description']),
    cast: _text(info['cast']) ?? _text(info['actors']),
    director: _text(info['director']),
    genre: _text(info['genre']),
    trailer: _text(info['youtube_trailer']),
    duration: seconds == null || seconds <= 0
        ? null
        : Duration(seconds: seconds),
    year: released?.year ?? _year(info['year']),
    rating: _rating(info['rating']),
    backdrop: switch (backdrop) {
      List() when backdrop.isNotEmpty => _httpUrl(backdrop.first),
      _ => _httpUrl(backdrop),
    },
    quality: video is Map
        ? VideoQuality.fromHeight(_int(video['height']))
        : null,
    releasedAt: released,
    updatedAt: fetchedAt.toUtc(),
  );
}

/// Séries d'un compte Xtream (US07), lues dans les réponses JSON de
/// `get_series` et `get_series_categories`.
///
/// `cover` devient l'affiche, `backdrop_path` le fond, `last_modified` la
/// date d'ajout. Renvoie `null` si [series] n'est pas une liste JSON. Une
/// entrée sans `series_id` numérique est ignorée.
List<SeriesEntry>? prepareXtreamSeries({
  required Uint8List series,
  required Uint8List categories,
}) {
  final Object? decoded;
  try {
    decoded = jsonDecode(utf8.decode(series, allowMalformed: true));
  } on FormatException {
    return null;
  }
  if (decoded is! List) return null;
  final groups = parseXtreamCategories(categories);
  final entries = <SeriesEntry>[];
  for (final item in decoded) {
    if (item is! Map) continue;
    final id = _id(item['series_id']);
    if (id == null || !_digits.hasMatch(id)) continue;
    final title = _text(item['name']) ?? '';
    final released = _date(item['releaseDate'] ?? item['release_date']);
    entries.add(
      SeriesEntry(
        providerId: id,
        title: title,
        poster: _httpUrl(item['cover']),
        backdrop: _backdrop(item['backdrop_path']),
        category: groups[_id(item['category_id'])],
        synopsis: _text(item['plot']),
        cast: _text(item['cast']),
        year: released?.year ?? _year(item['year']) ?? yearFromTitle(title),
        rating: _rating(item['rating']),
        genre: _text(item['genre']),
        addedAt: _timestamp(item['last_modified']),
      ),
    );
  }
  return entries;
}

/// Détails et épisodes d'une série lus dans `get_series_info` (RG10).
final class SeriesInfo {
  const SeriesInfo({required this.series, required this.episodes});

  /// Détails de la série ; [SeriesEntry.providerId] reprend celui demandé.
  final SeriesEntry series;

  /// Épisodes, dans l'ordre saison puis numéro. URL sans identifiants :
  /// `/series/{id}.{ext}` (ADR 0002).
  final List<EpisodeEntry> episodes;
}

/// Lit la réponse de `get_series_info&series_id=[seriesId]` ; `null` si
/// elle n'est pas un objet JSON.
///
/// `episodes` est un objet (« 1 » : liste des épisodes de la saison 1) ou,
/// chez certains serveurs, une liste de listes. Le titre d'un épisode est
/// débarrassé du nom de la série et du motif `S01E04` qu'il répète souvent.
SeriesInfo? parseSeriesInfo(String body, {required String seriesId}) {
  final Object? decoded;
  try {
    decoded = jsonDecode(body);
  } on FormatException {
    return null;
  }
  if (decoded is! Map) return null;
  final info = decoded['info'] is Map ? decoded['info'] as Map : const {};
  final title = _text(info['name']) ?? '';
  final released = _date(info['releaseDate'] ?? info['release_date']);
  final series = SeriesEntry(
    providerId: seriesId,
    title: title,
    poster: _httpUrl(info['cover']),
    backdrop: _backdrop(info['backdrop_path']),
    synopsis: _text(info['plot']),
    cast: _text(info['cast']),
    year: released?.year ?? _year(info['year']),
    rating: _rating(info['rating']),
    genre: _text(info['genre']),
    addedAt: _timestamp(info['last_modified']),
  );
  final raw = decoded['episodes'];
  final seasons = <(int?, Object?)>[
    if (raw is Map)
      for (final MapEntry(:key, :value) in raw.entries) (_int(key), value)
    else if (raw is List)
      for (final value in raw) (null, value),
  ];
  final episodes = <EpisodeEntry>[];
  final urls = <String>{};
  for (final (seasonKey, list) in seasons) {
    if (list is! List) continue;
    for (final item in list) {
      if (item is! Map) continue;
      final id = _id(item['id']);
      if (id == null || !_digits.hasMatch(id)) continue;
      final extension = _text(item['container_extension'])?.toLowerCase();
      final ext = extension != null && _extension.hasMatch(extension)
          ? extension
          : 'mp4';
      final url = '/series/$id.$ext';
      if (!urls.add(url)) continue;
      final details = item['info'] is Map ? item['info'] as Map : const {};
      final name = _text(item['title']) ?? '';
      final split = splitEpisodeName(name);
      final season = _int(item['season']) ?? split?.season ?? seasonKey ?? 1;
      final number =
          _int(item['episode_num']) ?? split?.episode ?? episodes.length + 1;
      final seconds =
          _int(details['duration_secs']) ?? _clock(details['duration']);
      episodes.add(
        EpisodeEntry(
          seriesId: seriesId,
          url: url,
          season: season,
          number: number,
          title: _episodeTitle(name, split, title),
          thumbnail: _httpUrl(details['movie_image'] ?? details['cover_big']),
          durationSeconds: seconds == null || seconds <= 0 ? null : seconds,
          extension: ext,
          synopsis: _text(details['plot']),
          rating: _rating(details['rating']),
        ),
      );
    }
  }
  episodes.sort((a, b) {
    final bySeason = a.season.compareTo(b.season);
    return bySeason != 0 ? bySeason : a.number.compareTo(b.number);
  });
  return SeriesInfo(series: series, episodes: episodes);
}

/// Titre propre d'un épisode Xtream : « Kilomètre 0 - S01E04 - La
/// frontière » → « La frontière » ; vide s'il ne reste que le motif ou le
/// nom de la série.
String _episodeTitle(
  String name,
  ({String series, int season, int episode, String title})? split,
  String seriesTitle,
) {
  final title = split == null ? trimEpisodeSeparators(name) : split.title;
  if (normalizeName(title) == normalizeName(seriesTitle)) return '';
  return title;
}

/// Première image de `backdrop_path` (liste ou texte).
String? _backdrop(Object? value) => switch (value) {
  List() when value.isNotEmpty => _httpUrl(value.first),
  _ => _httpUrl(value),
};

final _digits = RegExp(r'^\d+$');
final _extension = RegExp(r'^[a-z0-9]{1,5}$');

/// Identifiant écrit en nombre ou en texte par le serveur.
String? _id(Object? value) => switch (value) {
  int() => '$value',
  num() when value == value.truncate() => '${value.toInt()}',
  String() when value.trim().isNotEmpty => value.trim(),
  _ => null,
};

int? _int(Object? value) => switch (value) {
  int() => value,
  num() => value.toInt(),
  String() => int.tryParse(value.trim()),
  _ => null,
};

String? _text(Object? value) {
  if (value is! String) return null;
  final text = value.trim();
  return text.isEmpty ? null : text;
}

/// URL http ou https ; `null` sinon (vide, relative, autre schéma).
String? _httpUrl(Object? value) {
  final text = _text(value);
  final uri = text == null ? null : Uri.tryParse(text);
  if (uri == null || !uri.hasAuthority) return null;
  return uri.isScheme('http') || uri.isScheme('https') ? text : null;
}

/// Note sur 10 ; `null` si absente, nulle ou hors bornes.
double? _rating(Object? value) {
  final rating = switch (value) {
    num() => value.toDouble(),
    String() => double.tryParse(value.trim().replaceAll(',', '.')),
    _ => null,
  };
  if (rating == null || rating <= 0 || rating > 10) return null;
  return rating;
}

int? _year(Object? value) {
  final year = _int(value);
  return year != null && year >= 1880 && year <= 2200 ? year : null;
}

/// Date `2024-03-01` (heure ignorée), en UTC.
DateTime? _date(Object? value) {
  final text = _text(value);
  if (text == null) return null;
  final match = _isoDate.firstMatch(text);
  if (match == null) return null;
  final year = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final day = int.parse(match.group(3)!);
  if (year < 1880 || month < 1 || month > 12 || day < 1 || day > 31) {
    return null;
  }
  return DateTime.utc(year, month, day);
}

final _isoDate = RegExp(r'^(\d{4})-(\d{2})-(\d{2})');

/// Horodatage Unix en secondes ou en millisecondes, ou date `AAAA-MM-JJ…`.
DateTime? _timestamp(Object? value) {
  final number = _int(value);
  if (number == null) return _date(value);
  if (number <= 0) return null;
  // Au-delà de l'an 5000 en secondes : des millisecondes.
  final millis = number > _maxEpochSeconds ? number : number * 1000;
  return DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);
}

const _maxEpochSeconds = 95617584000;

/// Durée `01:44:00` ou `104:00`, en secondes.
int? _clock(Object? value) {
  final text = _text(value);
  if (text == null) return null;
  final parts = text.split(':');
  if (parts.length < 2 || parts.length > 3) return null;
  var seconds = 0;
  for (final part in parts) {
    final number = int.tryParse(part.trim());
    if (number == null || number < 0) return null;
    seconds = seconds * 60 + number;
  }
  return seconds;
}
