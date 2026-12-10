/// Largeur demandée pour les affiches des grilles et des rangées : une case
/// fait 115 à 220 px de large, nette même sur un écran à forte densité.
const String tmdbThumbnailSize = 'w500';

const _smallerTmdbSizes = {'w92', 'w154', 'w185', 'w342', tmdbThumbnailSize};

final _tmdbImage = RegExp(r'^(https?://image\.tmdb\.org/t/p/)([^/]+)(/.+)$');

/// URL de l'affiche [url] à la taille des grilles : une affiche TMDB
/// (`image.tmdb.org/t/p/{taille}/…`, 600×900 ou l'original le plus souvent)
/// est demandée en [tmdbThumbnailSize], nettement plus légère.
/// Les autres URL restent telles quelles.
String posterThumbnailUrl(String url) {
  final match = _tmdbImage.firstMatch(url);
  if (match == null || _smallerTmdbSizes.contains(match[2])) return url;
  return '${match[1]}$tmdbThumbnailSize${match[3]}';
}
