import 'dart:convert';

import '../../../core/network/network_client.dart';
import '../../../core/utils/app_version.dart';
import '../domain/update_checker.dart';

/// Dernière release de dastv, lue dans l'API GitHub Releases (US17).
///
/// Requête anonyme : aucun jeton, aucun cookie, ni le User-Agent ni le
/// Referer des réglages ; seulement `User-Agent: dastv/<version>`, que
/// GitHub exige. Seul `tag_name` est lu ; la page ouverte est construite
/// par l'app à partir du tag validé, jamais reprise de la réponse.
final class GitHubReleaseSource implements ReleaseSource {
  GitHubReleaseSource(
    this._client, {
    this.includePrereleases = false,
    Uri? apiBase,
  }) : _apiBase = apiBase ?? Uri.https('api.github.com');

  final NetworkClient _client;
  final Uri _apiBase;

  /// Prend aussi les prereleases (`/releases` au lieu de
  /// `/releases/latest`, qui les ignore) : essai d'une mise à jour contre
  /// une prerelease, outils de développement seulement.
  final bool includePrereleases;

  /// En-têtes de la requête : le User-Agent de l'app, rien d'autre.
  static const SourceHeaders headers = SourceHeaders(
    userAgent: defaultUserAgent,
  );

  /// Adresse interrogée.
  Uri get url => _apiBase.replace(
    path: includePrereleases
        ? '/repos/$githubRepository/releases'
        : '/repos/$githubRepository/releases/latest',
    queryParameters: includePrereleases ? const {'per_page': '20'} : null,
  );

  @override
  Future<AppRelease> latest() async {
    final body = jsonDecode(
      await _client.getText(url, headers: headers, useDefaultHeaders: false),
    );
    if (!includePrereleases) {
      return _release(body) ??
          (throw const FormatException('Release sans tag valide'));
    }
    final releases = [
      if (body is List)
        for (final entry in body)
          if (entry is Map && entry['draft'] != true) ?_release(entry),
    ]..sort((a, b) => b.version.compareTo(a.version));
    if (releases.isEmpty) {
      throw const FormatException('Aucune release avec un tag valide');
    }
    return releases.first;
  }

  /// Release décrite par [json], ou `null` si son tag n'est pas une
  /// version `vX.Y.Z[-suffixe]`.
  static AppRelease? _release(Object? json) {
    final tag = json is Map ? json['tag_name'] : null;
    if (tag is! String) return null;
    final version = AppVersion.tryParse(tag);
    if (version == null) return null;
    return AppRelease(tag: tag, version: version, pageUrl: releasePageUrl(tag));
  }

  /// Page de la release [tag] sur GitHub.
  static Uri releasePageUrl(String tag) => Uri.parse(
    '$githubRepositoryUrl/releases/tag/${Uri.encodeComponent(tag)}',
  );
}
