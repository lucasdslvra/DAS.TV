import '../../../core/database/app_database.dart';
import '../../../core/network/source_headers.dart';
import '../../../core/security/secure_vault.dart';
import '../../sources/data/xtream_api.dart';
import '../../sources/domain/xtream_server.dart';
import '../domain/movie.dart';

/// Échec de la lecture des détails d'un film, sans URL (ADR 0002).
final class VodInfoUnavailable implements Exception {
  const VodInfoUnavailable(this.reason);

  /// `source`, `credentials` ou `stream`.
  final String reason;

  @override
  String toString() => 'VodInfoUnavailable($reason)';
}

/// `get_vod_info` d'un film (RG10).
///
/// Source Xtream : serveur de la source, identifiants du coffre, `vod_id`
/// lu dans son URL (`/movie/{id}.{ext}`). Playlist M3U générée par un
/// serveur Xtream : serveur, identifiants et `vod_id` viennent de l'URL du
/// film (`/movie/{utilisateur}/{mot de passe}/{id}.{ext}`, [XtreamMovieLink]).
final class XtreamVodInfoFetcher {
  XtreamVodInfoFetcher(this._db, this._api, this._vault);

  final AppDatabase _db;
  final XtreamApi _api;
  final SecureVault _vault;

  /// Lève [VodInfoUnavailable], `PlaylistImportException` (réseau) ou
  /// `VaultException`.
  Future<String> call(Movie movie) async {
    final source = await (_db.select(
      _db.sources,
    )..where((s) => s.id.equals(movie.sourceId))).getSingleOrNull();
    if (source == null) throw const VodInfoUnavailable('source');
    final headers = SourceHeaders(
      userAgent: source.userAgent,
      referer: source.referer,
    );
    if (source.type != SourceKind.xtream) {
      final link = XtreamMovieLink.parse(movie.streamUrl);
      if (link == null) throw const VodInfoUnavailable('stream');
      return _api.vodInfo(
        link.server,
        link.credentials,
        link.vodId,
        headers: headers,
      );
    }
    final server = normalizeXtreamServer(source.url);
    if (server == null) throw const VodInfoUnavailable('source');
    final credentials = await _vault.read(movie.sourceId);
    if (credentials == null) throw const VodInfoUnavailable('credentials');
    final id = xtreamStreamId(movie.streamUrl);
    if (id == null) throw const VodInfoUnavailable('stream');
    return _api.vodInfo(server, credentials, id, headers: headers);
  }
}

/// URL de film d'une playlist M3U générée par un serveur Xtream :
/// `http(s)://hôte[:port][/chemin]/movie/{utilisateur}/{mot de passe}/{id}.{ext}`.
///
/// Les identifiants y sont en clair : ne jamais journaliser l'objet ni ses
/// champs (ADR 0002).
final class XtreamMovieLink {
  const XtreamMovieLink._(this.server, this.credentials, this.vodId);

  /// Le lien, ou `null` si [url] n'a pas cette forme. [kind] : `series`
  /// pour un épisode (`/series/{utilisateur}/{mot de passe}/{id}.{ext}`,
  /// US07).
  static XtreamMovieLink? parse(String url, {String kind = 'movie'}) {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || uri.host.isEmpty) return null;
    if (uri.scheme != 'http' && uri.scheme != 'https') return null;
    final segments = uri.pathSegments;
    final at = segments.length - 4;
    if (at < 0 || segments[at].toLowerCase() != kind) return null;
    final username = segments[at + 1];
    final password = segments[at + 2];
    final id = xtreamStreamId(segments[at + 3]);
    if (username.isEmpty || password.isEmpty || id == null) return null;
    return XtreamMovieLink._(
      Uri(
        scheme: uri.scheme,
        host: uri.host,
        port: uri.hasPort ? uri.port : null,
        pathSegments: at == 0 ? null : segments.sublist(0, at),
      ),
      SourceCredentials(username: username, password: password),
      id,
    );
  }

  final Uri server;
  final SourceCredentials credentials;
  final String vodId;

  @override
  String toString() => 'XtreamMovieLink(***)';
}

/// Identifiant numérique d'une URL Xtream stockée (`/movie/42.mkv` → `42`).
String? xtreamStreamId(String storedPath) {
  final segment = storedPath.split('/').last;
  final dot = segment.indexOf('.');
  final id = dot < 0 ? segment : segment.substring(0, dot);
  return RegExp(r'^\d+$').hasMatch(id) ? id : null;
}
