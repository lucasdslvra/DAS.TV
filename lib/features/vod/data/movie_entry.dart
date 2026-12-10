import '../../sources/domain/playlist_entry.dart';
import '../domain/movie_metadata.dart';

/// Film prêt à insérer dans `vod_items`, lu dans une playlist M3U ou dans
/// `get_vod_streams` (US06).
///
/// [url] est l'URL de flux telle quelle (M3U, peut contenir des
/// identifiants) ou sans identifiants (`/movie/{id}.{ext}`, Xtream) : jamais
/// journalisée.
final class MovieEntry {
  const MovieEntry({
    required this.title,
    required this.url,
    this.poster,
    this.category,
    this.year,
    this.durationSeconds,
    this.rating,
    this.extension,
    this.genres = const {},
    this.quality,
    this.releasedAt,
    this.addedAt,
  });

  /// Film d'une entrée M3U classée film (RG7) : année lue en fin de titre,
  /// durée de `#EXTINF`, genres et qualité déduits du titre et du groupe.
  factory MovieEntry.fromPlaylist(PlaylistEntry entry, {String? title}) {
    final name = title ?? entry.name;
    return MovieEntry(
      title: name,
      url: entry.url,
      poster: entry.logo,
      category: entry.group,
      year: yearFromTitle(name),
      durationSeconds: entry.durationSeconds,
      extension: _extensionOf(entry.url),
      genres: MovieGenre.parse(entry.group),
      quality:
          VideoQuality.fromText(name) ?? VideoQuality.fromText(entry.group),
    );
  }

  final String title;
  final String url;
  final String? poster;
  final String? category;
  final int? year;
  final int? durationSeconds;
  final double? rating;
  final String? extension;
  final Set<MovieGenre> genres;
  final VideoQuality? quality;
  final DateTime? releasedAt;
  final DateTime? addedAt;
}

/// Extension de l'URL (`mkv`), sans requête ni fragment ; `null` si le
/// dernier segment n'en a pas.
String? _extensionOf(String url) {
  final path = Uri.tryParse(url)?.path ?? url;
  final segment = path.split('/').last;
  final dot = segment.lastIndexOf('.');
  if (dot < 0 || dot == segment.length - 1) return null;
  final extension = segment.substring(dot + 1).toLowerCase();
  return _extension.hasMatch(extension) ? extension : null;
}

final RegExp _extension = RegExp(r'^[a-z0-9]{1,5}$');
