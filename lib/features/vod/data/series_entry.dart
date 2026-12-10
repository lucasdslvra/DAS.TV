import '../../../core/utils/name_normalizer.dart';
import '../../sources/domain/m3u_classifier.dart';
import '../../sources/domain/playlist_entry.dart';
import '../domain/movie_metadata.dart';

/// Préfixe de l'identifiant d'une série regroupée depuis une playlist M3U.
const String m3uSeriesPrefix = 'm3u:';

/// Série prête à écrire dans `series` (US07), lue dans `get_series` ou
/// regroupée depuis une playlist M3U.
final class SeriesEntry {
  const SeriesEntry({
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
  });

  /// `series_id` Xtream, ou [m3uSeriesPrefix] et le nom normalisé.
  final String providerId;
  final String title;
  final String? poster;
  final String? backdrop;
  final String? category;
  final String? synopsis;
  final String? cast;
  final int? year;
  final double? rating;
  final String? genre;
  final DateTime? addedAt;
}

/// Épisode prêt à insérer dans `vod_items` (US07).
///
/// [url] est l'URL de flux telle quelle (M3U, peut contenir des
/// identifiants) ou sans identifiants (`/series/{id}.{ext}`, Xtream) :
/// jamais journalisée.
final class EpisodeEntry {
  const EpisodeEntry({
    required this.seriesId,
    required this.url,
    required this.season,
    required this.number,
    this.title = '',
    this.thumbnail,
    this.durationSeconds,
    this.extension,
    this.synopsis,
    this.rating,
  });

  /// [SeriesEntry.providerId] de sa série.
  final String seriesId;
  final String url;
  final int season;
  final int number;

  /// Titre propre de l'épisode ; vide s'il n'en a pas.
  final String title;
  final String? thumbnail;
  final int? durationSeconds;
  final String? extension;
  final String? synopsis;
  final double? rating;
}

/// Séries et épisodes regroupés depuis les entrées M3U classées épisodes
/// (RG8), dans l'ordre de la playlist.
final class GroupedEpisodes {
  const GroupedEpisodes(this.series, this.episodes);

  final List<SeriesEntry> series;
  final List<EpisodeEntry> episodes;
}

/// Regroupe [entries] (épisodes M3U, dans l'ordre de la playlist) en séries
/// (RG8, décision US07).
///
/// - Nom au motif `S01E02` ou `1x02` : la série est le nom avant le motif
///   (« Kilomètre 0 S01E04 - La frontière » → « Kilomètre 0 », saison 1,
///   épisode 4, titre « La frontière »).
/// - Sans motif : la série du même nom s'il y en a une, sinon le
///   `group-title` sans son préfixe de série (« Séries | Les Veilleurs » →
///   « Les Veilleurs »), sinon le nom lui-même ; saison 1, épisodes
///   numérotés dans l'ordre de la playlist.
///
/// Deux noms qui ne diffèrent que par la casse ou les accents forment la
/// même série. L'affiche de la série est le premier logo de ses épisodes,
/// sa catégorie le groupe de son premier épisode.
GroupedEpisodes groupPlaylistEpisodes(
  List<PlaylistEntry> entries, {
  List<String> vodGroupPrefixes = defaultVodGroupPrefixes,
}) {
  final series = <String, _SeriesBuilder>{};
  final pending =
      <
        (
          PlaylistEntry,
          ({String series, int season, int episode, String title})?,
        )
      >[];
  // D'abord les noms à motif : une entrée sans motif rejoint ensuite la
  // série de même nom.
  for (final entry in entries) {
    final split = splitEpisodeName(entry.name);
    pending.add((entry, split));
    if (split == null) continue;
    final name = split.series.isEmpty
        ? _groupName(entry, vodGroupPrefixes)
        : split.series;
    if (name == null) continue;
    series.putIfAbsent(normalizeName(name), () => _SeriesBuilder(name, entry));
  }
  final episodes = <EpisodeEntry>[];
  final order = <String>[];
  for (final (entry, split) in pending) {
    final String name;
    int season;
    int number;
    var title = '';
    if (split != null) {
      name = split.series.isEmpty
          ? (_groupName(entry, vodGroupPrefixes) ?? entry.name)
          : split.series;
      season = split.season;
      number = split.episode;
      title = split.title;
    } else {
      final own = trimEpisodeSeparators(entry.name);
      name = series.containsKey(normalizeName(own))
          ? own
          : (_groupName(entry, vodGroupPrefixes) ?? own);
      season = 1;
      number = 0;
      title = own;
    }
    final key = normalizeName(name);
    final builder = series.putIfAbsent(key, () => _SeriesBuilder(name, entry));
    if (builder.episodes == 0) order.add(key);
    builder.episodes++;
    builder.poster ??= entry.logo;
    if (split == null) {
      number = ++builder.unnumbered;
    }
    episodes.add(
      EpisodeEntry(
        seriesId: '$m3uSeriesPrefix$key',
        url: entry.url,
        season: season,
        number: number,
        title: title,
        thumbnail: entry.logo,
        durationSeconds: entry.durationSeconds,
        extension: extensionOfUrl(entry.url),
      ),
    );
  }
  return GroupedEpisodes([
    for (final key in order)
      if (series[key] case final builder?)
        SeriesEntry(
          providerId: '$m3uSeriesPrefix$key',
          title: builder.title,
          poster: builder.poster,
          category: builder.category,
          year: yearFromTitle(builder.title),
        ),
  ], episodes);
}

final class _SeriesBuilder {
  _SeriesBuilder(this.title, PlaylistEntry first) : category = first.group;

  final String title;
  final String? category;
  String? poster;
  int episodes = 0;

  /// Épisodes sans motif déjà numérotés.
  int unnumbered = 0;
}

/// `group-title` de [entry] sans son préfixe de film ou de série
/// (« Séries | Les Veilleurs » → « Les Veilleurs ») ; `null` s'il ne reste
/// rien.
String? _groupName(PlaylistEntry entry, List<String> vodGroupPrefixes) {
  final group = entry.group?.trim();
  if (group == null || group.isEmpty) return null;
  final normalized = normalizeName(group);
  var cut = 0;
  for (final prefix in [...vodGroupPrefixes, ..._seriesGroupPrefixes]) {
    final candidate = normalizeName(prefix);
    if (candidate.isEmpty || !normalized.startsWith(candidate)) continue;
    // La normalisation peut changer la longueur (« ß » → « ss ») : on
    // cherche la coupe dans le texte d'origine.
    for (var i = 1; i <= group.length; i++) {
      if (normalizeName(group.substring(0, i)) == candidate) {
        if (i > cut) cut = i;
        break;
      }
    }
  }
  final rest = trimEpisodeSeparators(group.substring(cut));
  return rest.isEmpty ? null : rest;
}

/// Débuts de groupe qui désignent des séries, en plus des préfixes RG7.
const List<String> _seriesGroupPrefixes = [
  'séries',
  'series',
  'série',
  'serie',
  'tv shows',
  'tv show',
];

/// Extension de l'URL (`mkv`), sans requête ni fragment ; `null` si le
/// dernier segment n'en a pas.
String? extensionOfUrl(String url) {
  final path = Uri.tryParse(url)?.path ?? url;
  final segment = path.split('/').last;
  final dot = segment.lastIndexOf('.');
  if (dot < 0 || dot == segment.length - 1) return null;
  final extension = segment.substring(dot + 1).toLowerCase();
  return _extension.hasMatch(extension) ? extension : null;
}

final RegExp _extension = RegExp(r'^[a-z0-9]{1,5}$');
