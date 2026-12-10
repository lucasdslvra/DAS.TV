import 'dart:convert';
import 'dart:typed_data';

import '../../../core/network/network_client.dart';
import '../../../core/network/secret_masker.dart';
import '../../../core/security/source_credentials.dart';
import '../../../core/utils/app_log.dart';
import '../domain/playlist_importer.dart';
import '../domain/xtream_account.dart';
import '../domain/xtream_server.dart';
import 'network_playlist_loader.dart' show playlistFailureOf;

/// Message affiché à la place de celui du serveur au-delà de cette longueur.
const int _maxServerMessageLength = 300;

/// Appels `player_api.php` d'un serveur Xtream Codes (US05).
///
/// Les URL portent l'identifiant et le mot de passe en paramètres, et la
/// réponse du compte les recopie : aucune URL, aucun corps de réponse
/// n'atteint un journal. Les échecs deviennent des
/// [PlaylistImportException] sans URL.
final class XtreamApi {
  XtreamApi(this._client);

  final NetworkClient _client;

  /// Compte : statut, expiration, connexions max, formats autorisés.
  ///
  /// Lève [PlaylistImportException] : `rejected` (avec le message du
  /// serveur, masqué) si les identifiants sont refusés, `notXtream` si la
  /// réponse n'est pas celle d'un serveur Xtream, ou un échec réseau.
  Future<XtreamAccount> account(
    Uri server,
    SourceCredentials credentials, {
    SourceHeaders? headers,
    CancelToken? cancelToken,
  }) async {
    final body = await _guard(
      () => _client.getText(
        _api(server, credentials),
        headers: headers,
        cancelToken: cancelToken,
      ),
      'compte',
    );
    return parseXtreamAccount(body, credentials);
  }

  /// Réponse brute de `get_live_categories`, lue dans l'import.
  Future<Uint8List> liveCategories(
    Uri server,
    SourceCredentials credentials, {
    SourceHeaders? headers,
    CancelToken? cancelToken,
  }) => _guard(
    () => _client.getBytes(
      _api(server, credentials, 'get_live_categories'),
      headers: headers,
      cancelToken: cancelToken,
    ),
    'catégories',
  );

  /// Réponse brute de `get_live_streams`, lue dans l'import (souvent
  /// plusieurs Mo : parsée hors de l'isolate principal).
  Future<Uint8List> liveStreams(
    Uri server,
    SourceCredentials credentials, {
    SourceHeaders? headers,
    CancelToken? cancelToken,
    void Function(int received, int? total)? onReceiveProgress,
  }) => _guard(
    () => _client.getBytes(
      _api(server, credentials, 'get_live_streams'),
      headers: headers,
      cancelToken: cancelToken,
      onReceiveProgress: onReceiveProgress,
    ),
    'chaînes',
  );

  /// Réponse brute de `get_vod_categories` (US06).
  Future<Uint8List> vodCategories(
    Uri server,
    SourceCredentials credentials, {
    SourceHeaders? headers,
    CancelToken? cancelToken,
  }) => _guard(
    () => _client.getBytes(
      _api(server, credentials, 'get_vod_categories'),
      headers: headers,
      cancelToken: cancelToken,
    ),
    'catégories de films',
  );

  /// Réponse brute de `get_vod_streams` (US06) : souvent plusieurs Mo,
  /// parsée hors de l'isolate principal.
  Future<Uint8List> vodStreams(
    Uri server,
    SourceCredentials credentials, {
    SourceHeaders? headers,
    CancelToken? cancelToken,
    void Function(int received, int? total)? onReceiveProgress,
  }) => _guard(
    () => _client.getBytes(
      _api(server, credentials, 'get_vod_streams'),
      headers: headers,
      cancelToken: cancelToken,
      onReceiveProgress: onReceiveProgress,
    ),
    'films',
  );

  /// Réponse de `get_vod_info&vod_id=…` (RG10).
  Future<String> vodInfo(
    Uri server,
    SourceCredentials credentials,
    String vodId, {
    SourceHeaders? headers,
  }) => _guard(
    () => _client.getText(
      xtreamEndpoint(
        server,
        const ['player_api.php'],
        {
          'username': credentials.username,
          'password': credentials.password,
          'action': 'get_vod_info',
          'vod_id': vodId,
        },
      ),
      headers: headers,
    ),
    'détails du film',
  );

  /// Réponse brute de `get_series_categories` (US07).
  Future<Uint8List> seriesCategories(
    Uri server,
    SourceCredentials credentials, {
    SourceHeaders? headers,
    CancelToken? cancelToken,
  }) => _guard(
    () => _client.getBytes(
      _api(server, credentials, 'get_series_categories'),
      headers: headers,
      cancelToken: cancelToken,
    ),
    'catégories de séries',
  );

  /// Réponse brute de `get_series` (US07), parsée hors de l'isolate
  /// principal.
  Future<Uint8List> series(
    Uri server,
    SourceCredentials credentials, {
    SourceHeaders? headers,
    CancelToken? cancelToken,
    void Function(int received, int? total)? onReceiveProgress,
  }) => _guard(
    () => _client.getBytes(
      _api(server, credentials, 'get_series'),
      headers: headers,
      cancelToken: cancelToken,
      onReceiveProgress: onReceiveProgress,
    ),
    'séries',
  );

  /// Réponse de `get_series_info&series_id=…` (RG10).
  Future<String> seriesInfo(
    Uri server,
    SourceCredentials credentials,
    String seriesId, {
    SourceHeaders? headers,
  }) => _guard(
    () => _client.getText(
      xtreamEndpoint(
        server,
        const ['player_api.php'],
        {
          'username': credentials.username,
          'password': credentials.password,
          'action': 'get_series_info',
          'series_id': seriesId,
        },
      ),
      headers: headers,
    ),
    'détails de la série',
  );

  Future<T> _guard<T>(Future<T> Function() call, String what) async {
    try {
      return await call();
    } on NetworkException catch (error) {
      // NetworkException ne porte que `schéma://hôte:port/…` (ADR 0002).
      AppLog.warning('Xtream ($what) : échec', error: error);
      throw xtreamFailureOf(error);
    }
  }
}

/// URL de `player_api.php`, avec [action] s'il est donné.
Uri _api(Uri server, SourceCredentials credentials, [String? action]) =>
    xtreamEndpoint(
      server,
      const ['player_api.php'],
      {
        'username': credentials.username,
        'password': credentials.password,
        'action': ?action,
      },
    );

/// URL du guide complet du serveur (`xmltv.php`). Contient les
/// identifiants : jamais stockée, jamais journalisée.
Uri xtreamXmltvUrl(Uri server, SourceCredentials credentials) => xtreamEndpoint(
  server,
  const ['xmltv.php'],
  {'username': credentials.username, 'password': credentials.password},
);

/// URL de lecture d'un flux stocké sans identifiants (`/live/{id}.ts`,
/// `/movie/{id}.mkv`) : `serveur/live/{user}/{pass}/{id}.ts` (ADR 0002).
/// `null` si [storedPath] n'a pas cette forme.
Uri? xtreamStreamUrl(
  Uri server,
  SourceCredentials credentials,
  String storedPath,
) {
  final segments = Uri.tryParse(storedPath)?.pathSegments ?? const <String>[];
  final parts = [
    for (final segment in segments)
      if (segment.isNotEmpty) segment,
  ];
  if (parts.length < 2) return null;
  return xtreamEndpoint(server, [
    parts.first,
    credentials.username,
    credentials.password,
    ...parts.skip(1),
  ]);
}

/// Échec réseau d'un appel Xtream : 401 et 403 valent un refus des
/// identifiants (certains serveurs répondent ainsi au lieu de `auth: 0`).
PlaylistImportException xtreamFailureOf(NetworkException error) {
  final status = error.statusCode;
  if (error.kind == NetworkErrorKind.badStatus &&
      (status == 401 || status == 403)) {
    return const PlaylistImportException(PlaylistImportFailure.rejected);
  }
  return playlistFailureOf(error);
}

/// Lit la réponse de `player_api.php` sans `action`.
///
/// `user_info.auth` à 0 (ou absent) : identifiants refusés, avec le message
/// du serveur s'il en donne un, masqué (identifiants connus, URL) et
/// tronqué (décision du 30/11/2026). Réponse qui n'est pas un objet JSON :
/// `notXtream`.
XtreamAccount parseXtreamAccount(String body, SourceCredentials credentials) {
  final Object? decoded;
  try {
    decoded = jsonDecode(body);
  } on FormatException {
    throw const PlaylistImportException(PlaylistImportFailure.notXtream);
  }
  if (decoded is! Map) {
    // Liste vide ou valeur seule : réponse de certains serveurs à des
    // identifiants refusés.
    if (decoded is List) {
      throw const PlaylistImportException(PlaylistImportFailure.rejected);
    }
    throw const PlaylistImportException(PlaylistImportFailure.notXtream);
  }
  final info = decoded['user_info'];
  if (info is! Map || _int(info['auth']) != 1) {
    final message = info is Map ? info['message'] : decoded['message'];
    throw PlaylistImportException(
      PlaylistImportFailure.rejected,
      serverMessage: _serverMessage(message, credentials),
    );
  }
  final formats = info['allowed_output_formats'];
  final expires = _int(info['exp_date']);
  return XtreamAccount(
    status: XtreamAccountStatus.parse(
      info['status'] is String ? info['status'] as String : null,
    ),
    expiresAt: expires == null || expires <= 0
        ? null
        : DateTime.fromMillisecondsSinceEpoch(expires * 1000, isUtc: true),
    maxConnections: _int(info['max_connections']),
    outputFormats: formats is List
        ? [
            for (final format in formats)
              if (format is String) format.trim().toLowerCase(),
          ]
        : const [],
  );
}

String? _serverMessage(Object? value, SourceCredentials credentials) {
  if (value is! String) return null;
  var text = maskSecrets(
    value.trim(),
    secrets: [credentials.password, credentials.username],
  );
  if (text.isEmpty) return null;
  if (text.length > _maxServerMessageLength) {
    text = '${text.substring(0, _maxServerMessageLength)}…';
  }
  return text;
}

int? _int(Object? value) => switch (value) {
  int() => value,
  num() => value.toInt(),
  String() => int.tryParse(value.trim()),
  _ => null,
};
