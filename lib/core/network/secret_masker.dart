/// Masquage des secrets avant toute journalisation (ADR 0002).
///
/// Les URL M3U et Xtream portent l'identifiant et le mot de passe, dans le
/// chemin (`/live/{user}/{pass}/…`), les paramètres (`?username=…`) ou
/// l'autorité (`user:pass@hôte`). Aucune URL complète ne doit atteindre un
/// log, une exception ou un message d'erreur : on ne garde que
/// `schéma://hôte:port/…`.
library;

final _url = RegExp(r'''[a-zA-Z][a-zA-Z0-9+.-]*://[^\s'"<>`]+''');

final _trailingPunctuation = RegExp(r'[.,;:!?)\]}]+$');

/// Paramètres sensibles écrits hors d'une URL (`username=…&password=…`).
final _secretParameter = RegExp(
  r'\b(username|password|user|pass|passwd|pwd|token|auth)=[^&\s]+',
  caseSensitive: false,
);

/// Réduit [url] à `schéma://hôte:port/…`, sans identifiants, chemin ni
/// paramètres.
String maskUrl(Uri url) {
  final scheme = url.scheme.isEmpty ? '…' : url.scheme;
  if (url.host.isEmpty) return '$scheme://…';
  final host = url.host.contains(':') ? '[${url.host}]' : url.host;
  final port = url.hasPort ? ':${url.port}' : '';
  return '$scheme://$host$port/…';
}

/// Masque toutes les URL de [text] avec [maskUrl], les paramètres sensibles
/// hors URL, et chaque valeur de [secrets] (identifiants Xtream connus).
///
/// Les chemins `file://` (fichiers locaux, traces de pile) sont conservés :
/// ils ne mènent à aucun fournisseur.
String maskSecrets(String text, {Iterable<String> secrets = const []}) {
  var masked = text.replaceAllMapped(_url, (match) {
    final raw = match.group(0)!;
    if (raw.toLowerCase().startsWith('file://')) return raw;
    // Ponctuation qui suit l'URL dans la phrase : « (voir http://h/x). »
    final trailing = _trailingPunctuation.firstMatch(raw)?.group(0) ?? '';
    final uri = Uri.tryParse(raw.substring(0, raw.length - trailing.length));
    return '${uri == null ? '…://…' : maskUrl(uri)}$trailing';
  });
  masked = masked.replaceAllMapped(
    _secretParameter,
    (match) => '${match.group(1)}=***',
  );
  for (final secret in secrets) {
    if (secret.isNotEmpty) masked = masked.replaceAll(secret, '***');
  }
  return masked;
}
