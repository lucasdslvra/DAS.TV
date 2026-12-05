import '../../../core/utils/name_normalizer.dart';

/// Nature d'une entrée de playlist M3U (RG7).
enum PlaylistEntryKind {
  /// Chaîne en direct : importée dès le MVP.
  live,

  /// Film ou épisode de série : masqué jusqu'à la v1.2 (écart US01).
  vod,
}

/// Préfixes de `group-title` qui désignent un film ou une série (RG7). Le
/// réglage de ces préfixes arrive en v1.2.
const List<String> defaultVodGroupPrefixes = ['VOD', 'Films', 'Séries'];

const List<String> _vodPathSegments = ['/movie/', '/series/'];
const List<String> _vodExtensions = ['.mp4', '.mkv', '.avi'];

/// Classe une entrée selon RG7 : film ou épisode si son URL contient
/// `/movie/` ou `/series/`, se termine par `.mp4`, `.mkv` ou `.avi`, ou si
/// son groupe commence par l'un des [vodGroupPrefixes] ; live sinon.
///
/// Le préfixe se compare sans casse ni accents (« series », « FILMS »
/// comptent) ; l'extension se lit sans la requête ni le fragment de l'URL.
PlaylistEntryKind classifyM3uEntry({
  required String url,
  String? group,
  List<String> vodGroupPrefixes = defaultVodGroupPrefixes,
}) {
  final lowerUrl = url.toLowerCase();
  if (_vodPathSegments.any(lowerUrl.contains)) return PlaylistEntryKind.vod;

  final path = _withoutQuery(lowerUrl);
  if (_vodExtensions.any(path.endsWith)) return PlaylistEntryKind.vod;

  if (group != null && group.isNotEmpty) {
    final normalizedGroup = normalizeName(group);
    for (final prefix in vodGroupPrefixes) {
      if (normalizedGroup.startsWith(normalizeName(prefix))) {
        return PlaylistEntryKind.vod;
      }
    }
  }
  return PlaylistEntryKind.live;
}

String _withoutQuery(String url) {
  var end = url.length;
  for (final separator in const ['?', '#']) {
    final index = url.indexOf(separator);
    if (index >= 0 && index < end) end = index;
  }
  return url.substring(0, end);
}
