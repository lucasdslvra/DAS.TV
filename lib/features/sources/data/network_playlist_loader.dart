import 'dart:typed_data';

import '../../../core/network/network_client.dart';
import '../../../core/utils/app_log.dart';
import '../domain/playlist_importer.dart';
import '../domain/playlist_loader.dart';

/// Téléchargement des playlists par le client réseau de l'app (T04) :
/// délais, annulation, User-Agent et Referer de la source.
final class NetworkPlaylistLoader implements PlaylistLoader {
  NetworkPlaylistLoader(this._client);

  final NetworkClient _client;

  @override
  PlaylistDownload download(
    Uri url, {
    String? userAgent,
    String? referer,
    DownloadProgressListener? onProgress,
  }) => _NetworkDownload(
    _client,
    url,
    SourceHeaders(userAgent: userAgent, referer: referer),
    onProgress,
  );
}

final class _NetworkDownload implements PlaylistDownload {
  _NetworkDownload(
    NetworkClient client,
    Uri url,
    SourceHeaders headers,
    DownloadProgressListener? onProgress,
  ) {
    bytes = _fetch(client, url, headers, onProgress);
  }

  final CancelToken _cancelToken = CancelToken();

  @override
  late final Future<Uint8List> bytes;

  Future<Uint8List> _fetch(
    NetworkClient client,
    Uri url,
    SourceHeaders headers,
    DownloadProgressListener? onProgress,
  ) async {
    try {
      return await client.getBytes(
        url,
        headers: headers,
        cancelToken: _cancelToken,
        onReceiveProgress: onProgress,
      );
    } on NetworkException catch (error) {
      // NetworkException ne porte que `schéma://hôte:port/…` (ADR 0002).
      AppLog.warning('Téléchargement de la playlist : échec', error: error);
      throw playlistFailureOf(error);
    }
  }

  @override
  void cancel() => _cancelToken.cancel();
}

/// Traduit un échec réseau en raison affichable à l'utilisateur.
PlaylistImportException playlistFailureOf(NetworkException error) {
  final status = error.statusCode;
  return switch (error.kind) {
    NetworkErrorKind.cancelled => const PlaylistImportException(
      PlaylistImportFailure.cancelled,
    ),
    NetworkErrorKind.badCertificate => const PlaylistImportException(
      PlaylistImportFailure.badCertificate,
    ),
    NetworkErrorKind.badStatus => PlaylistImportException(switch (status) {
      401 || 403 => PlaylistImportFailure.accessDenied,
      404 || 410 => PlaylistImportFailure.notFound,
      _ => PlaylistImportFailure.serverError,
    }, statusCode: status),
    NetworkErrorKind.timeout ||
    NetworkErrorKind.connection ||
    NetworkErrorKind.unknown => const PlaylistImportException(
      PlaylistImportFailure.unreachable,
    ),
  };
}
