/// Adresse d'un serveur Xtream saisie par l'utilisateur (US05).
///
/// On garde `schéma://hôte:port` et un éventuel chemin de base, sans
/// identifiants : `http://` est ajouté s'il manque ; la barre finale,
/// `player_api.php`, `get.php`, `xmltv.php`, les paramètres et le fragment
/// sont retirés ; `user:pass@` aussi. Renvoie `null` si l'adresse n'est pas
/// utilisable.
Uri? normalizeXtreamServer(String input) {
  var text = input.trim();
  if (text.isEmpty) return null;
  if (!text.contains('://')) text = 'http://$text';
  final uri = Uri.tryParse(text);
  if (uri == null || uri.host.isEmpty) return null;
  if (uri.scheme != 'http' && uri.scheme != 'https') return null;
  final segments = [
    for (final segment in uri.pathSegments)
      if (segment.isNotEmpty) segment,
  ];
  if (segments.isNotEmpty &&
      const {
        'player_api.php',
        'get.php',
        'xmltv.php',
        'panel_api.php',
      }.contains(segments.last.toLowerCase())) {
    segments.removeLast();
  }
  return Uri(
    scheme: uri.scheme,
    host: uri.host,
    port: uri.hasPort ? uri.port : null,
    pathSegments: segments.isEmpty ? null : segments,
  );
}

/// Adresse du serveur telle que stockée dans `sources.url` : sans barre
/// finale.
String xtreamServerUrl(Uri server) {
  final text = server.toString();
  return text.endsWith('/') ? text.substring(0, text.length - 1) : text;
}

/// URL d'une ressource du serveur [server] (`player_api.php`, `xmltv.php`,
/// `live/…`), en gardant son chemin de base.
Uri xtreamEndpoint(
  Uri server,
  List<String> path, [
  Map<String, String>? query,
]) => Uri(
  scheme: server.scheme,
  host: server.host,
  port: server.hasPort ? server.port : null,
  pathSegments: [...server.pathSegments.where((s) => s.isNotEmpty), ...path],
  queryParameters: query,
);
