import '../../../core/utils/name_normalizer.dart';
import '../../vod/domain/movie_metadata.dart';

/// Nature d'une entrée de playlist M3U (RG7, RG8).
enum PlaylistEntryKind {
  /// Chaîne en direct.
  live,

  /// Film : importé depuis la v1.2 (US06).
  movie,

  /// Épisode de série : importé depuis la v1.2 (US07).
  episode;

  /// Film ou épisode (RG7).
  bool get isVod => this != live;
}

/// Préfixes de `group-title` qui désignent un film ou une série (RG7),
/// réglables dans Réglages › Contenu (US06).
const List<String> defaultVodGroupPrefixes = ['VOD', 'Films', 'Séries'];

const List<String> _vodPathSegments = ['/movie/', '/series/'];
const List<String> _vodExtensions = ['.mp4', '.mkv', '.avi'];

/// Classe une entrée selon RG7, puis RG8.
///
/// Film ou épisode si son URL contient `/movie/` ou `/series/`, se termine
/// par `.mp4`, `.mkv` ou `.avi`, ou si son groupe commence par l'un des
/// [vodGroupPrefixes] ; live sinon. Le préfixe se compare sans casse ni
/// accents (« series », « FILMS » comptent) ; l'extension se lit sans la
/// requête ni le fragment de l'URL.
///
/// Parmi les films et épisodes, un épisode a une URL en `/series/`, un nom
/// au motif `S01E02` ou `1x02` (RG8), ou un groupe qui commence par un
/// préfixe de série (« Séries », « Series ») ; le reste est un film
/// (décision US06).
PlaylistEntryKind classifyM3uEntry({
  required String url,
  String? group,
  String name = '',
  List<String> vodGroupPrefixes = defaultVodGroupPrefixes,
}) {
  final lowerUrl = url.toLowerCase();
  final path = _withoutQuery(lowerUrl);
  final normalizedGroup = group == null || group.isEmpty
      ? null
      : normalizeName(group);
  final vod =
      _vodPathSegments.any(lowerUrl.contains) ||
      _vodExtensions.any(path.endsWith) ||
      (normalizedGroup != null &&
          vodGroupPrefixes.any(
            (prefix) => normalizedGroup.startsWith(normalizeName(prefix)),
          ));
  if (!vod) return PlaylistEntryKind.live;

  final episode =
      lowerUrl.contains('/series/') ||
      parseEpisodeNumbers(name) != null ||
      (normalizedGroup != null &&
          _seriesPrefixes.any(normalizedGroup.startsWith));
  return episode ? PlaylistEntryKind.episode : PlaylistEntryKind.movie;
}

/// Débuts de groupe qui désignent des séries, comparés sans casse ni
/// accents.
const List<String> _seriesPrefixes = ['serie', 'tv show'];

String _withoutQuery(String url) {
  var end = url.length;
  for (final separator in const ['?', '#']) {
    final index = url.indexOf(separator);
    if (index >= 0 && index < end) end = index;
  }
  return url.substring(0, end);
}
