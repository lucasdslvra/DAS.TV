/// Nom proposé pour une playlist en ligne : l'hôte de son URL, sans
/// identifiants ni port (décision US01). `null` si l'URL n'a pas d'hôte.
String? proposedNameForUrl(String url) {
  final uri = Uri.tryParse(url.trim());
  if (uri == null || uri.host.isEmpty) return null;
  return uri.host;
}

/// Nom proposé pour un compte Xtream : l'hôte du serveur saisi, avec ou
/// sans `http://`.
String? proposedNameForXtream(String server) {
  final text = server.trim();
  if (text.isEmpty) return null;
  return proposedNameForUrl(text.contains('://') ? text : 'http://$text');
}

final RegExp _playlistExtension = RegExp(r'\.m3u8?$', caseSensitive: false);

/// Nom proposé pour un fichier local : son nom, sans l'extension `.m3u` ou
/// `.m3u8`.
String proposedNameForFile(String fileName) {
  final name = fileName.replaceFirst(_playlistExtension, '').trim();
  return name.isEmpty ? fileName : name;
}

/// URL enregistrée pour une source issue d'un fichier local : le fichier
/// n'est pas relu (« Rafraîchir » le redemande, US11), seul son nom sert
/// à l'identifier.
String localFileSourceUrl(String fileName) =>
    Uri(scheme: 'file', path: '/$fileName').toString();

/// Vrai si [url] désigne une source issue d'un fichier local.
bool isLocalFileSourceUrl(String url) => url.startsWith('file:');

/// Nom du fichier local enregistré par [localFileSourceUrl] ; `null` si
/// [url] ne désigne pas un fichier local.
String? localFileName(String? url) {
  if (url == null || !isLocalFileSourceUrl(url)) return null;
  final segments = Uri.tryParse(url)?.pathSegments ?? const <String>[];
  return segments.isEmpty || segments.last.isEmpty ? null : segments.last;
}

/// Vrai si [url] est une adresse de playlist acceptable : `http` ou `https`,
/// avec un hôte.
bool isValidPlaylistUrl(String url) {
  final uri = Uri.tryParse(url.trim());
  return uri != null &&
      (uri.scheme == 'http' || uri.scheme == 'https') &&
      uri.host.isNotEmpty;
}
