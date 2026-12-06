import 'source.dart';

/// Âge au-delà duquel une source se rafraîchit au lancement (RG4).
const Duration startupRefreshAge = Duration(hours: 24);

/// Vrai si [source] doit se rafraîchir au lancement de l'app (RG4) : active,
/// pas issue d'un fichier local, jamais mise à jour ou mise à jour il y a
/// plus de [startupRefreshAge] à [now].
bool needsStartupRefresh(Source source, DateTime now) {
  if (!source.active || source.isLocalFile) return false;
  final updatedAt = source.updatedAt;
  return updatedAt == null ||
      now.toUtc().difference(updatedAt.toUtc()) > startupRefreshAge;
}

/// Sources à rafraîchir au lancement, dans l'ordre de la liste.
List<Source> sourcesToRefreshAtStartup(List<Source> sources, DateTime now) => [
  for (final source in sources)
    if (needsStartupRefresh(source, now)) source,
];
