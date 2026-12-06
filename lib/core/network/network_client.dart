import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'headers_interceptor.dart';
import 'network_exception.dart';
import 'secret_masker.dart';
import 'source_headers.dart';

export 'package:dio/dio.dart' show CancelToken;

export 'network_exception.dart';
export 'source_headers.dart';

/// Délais du client réseau.
final class NetworkTimeouts {
  const NetworkTimeouts({
    this.connect = const Duration(seconds: 15),
    this.send = const Duration(seconds: 15),
    this.receive = const Duration(seconds: 30),
  });

  final Duration connect;
  final Duration send;

  /// Silence maximal entre deux morceaux de la réponse : un gros
  /// téléchargement qui avance n'expire pas.
  final Duration receive;
}

/// Client HTTP de l'app, vers le fournisseur de l'utilisateur et GitHub
/// seulement.
///
/// Toute requête porte le User-Agent et le Referer de la source, ou ceux des
/// réglages ([SourceHeadersInterceptor]). Aucune `DioException` n'en sort :
/// les échecs deviennent des [NetworkException], sans URL complète.
/// Annulation : passer un [CancelToken] et appeler `cancel()`.
class NetworkClient {
  NetworkClient({
    required SourceHeaders Function() defaultHeaders,
    NetworkTimeouts timeouts = const NetworkTimeouts(),
  }) : _dio = Dio(
         BaseOptions(
           connectTimeout: timeouts.connect,
           sendTimeout: timeouts.send,
           receiveTimeout: timeouts.receive,
         ),
       ) {
    _dio.interceptors.add(SourceHeadersInterceptor(defaults: defaultHeaders));
  }

  final Dio _dio;

  /// Corps de la réponse décodé en UTF-8, quel que soit le `charset` annoncé
  /// (souvent absent ou faux chez les fournisseurs) ; un octet invalide
  /// devient `�` au lieu de faire échouer la lecture.
  ///
  /// Avec [useDefaultHeaders] à `false`, seuls les [headers] passés sont
  /// envoyés, sans le User-Agent ni le Referer des réglages.
  Future<String> getText(
    Uri url, {
    SourceHeaders? headers,
    bool useDefaultHeaders = true,
    CancelToken? cancelToken,
  }) async => utf8.decode(
    await getBytes(
      url,
      headers: headers,
      useDefaultHeaders: useDefaultHeaders,
      cancelToken: cancelToken,
    ),
    allowMalformed: true,
  );

  /// Corps de la réponse en octets.
  ///
  /// [onReceiveProgress] reçoit les octets reçus et la taille annoncée par
  /// le serveur (`null` si elle ne l'est pas). [useDefaultHeaders] : voir
  /// [getText].
  Future<Uint8List> getBytes(
    Uri url, {
    SourceHeaders? headers,
    bool useDefaultHeaders = true,
    CancelToken? cancelToken,
    void Function(int received, int? total)? onReceiveProgress,
  }) async {
    final response = await _get<List<int>>(
      url,
      ResponseType.bytes,
      headers,
      cancelToken,
      useDefaultHeaders: useDefaultHeaders,
      onReceiveProgress: onReceiveProgress == null
          ? null
          : (received, total) =>
                onReceiveProgress(received, total > 0 ? total : null),
    );
    return Uint8List.fromList(response.data ?? const []);
  }

  /// Corps de la réponse en flux, pour les grosses playlists et les XMLTV.
  ///
  /// Les échecs survenus pendant la lecture du flux arrivent aussi en
  /// [NetworkException]. [onReceiveProgress] : comme pour [getBytes], au fil
  /// de la lecture du flux.
  Future<Stream<Uint8List>> getStream(
    Uri url, {
    SourceHeaders? headers,
    CancelToken? cancelToken,
    void Function(int received, int? total)? onReceiveProgress,
  }) async {
    final response = await _get<ResponseBody>(
      url,
      ResponseType.stream,
      headers,
      cancelToken,
    );
    return _bodyStream(url, response.data!, cancelToken, onReceiveProgress);
  }

  Stream<Uint8List> _bodyStream(
    Uri url,
    ResponseBody body,
    CancelToken? cancelToken,
    void Function(int received, int? total)? onReceiveProgress,
  ) {
    final announced = int.tryParse(
      body.headers[Headers.contentLengthHeader]?.firstOrNull ?? '',
    );
    final total = announced != null && announced > 0 ? announced : null;
    var received = 0;
    final stream = onReceiveProgress == null
        ? body.stream
        : body.stream.map((chunk) {
            received += chunk.length;
            onReceiveProgress(received, total);
            return chunk;
          });
    return stream.handleError(
      (Object error, StackTrace stackTrace) => Error.throwWithStackTrace(
        error is DioException
            ? NetworkException.fromDio(error)
            : _streamFailure(url, cancelToken),
        stackTrace,
      ),
    );
  }

  /// Comme [getStream], mais conditionnel : avec [etag] (`If-None-Match`),
  /// rend `null` si le serveur répond 304 (contenu inchangé). Le flux rendu
  /// porte l'`ETag` de la réponse. Seuls les [headers] passés sont envoyés,
  /// sans le User-Agent ni le Referer des réglages (service tiers, guide par
  /// défaut, ADR 0026).
  Future<ConditionalStream?> getStreamIfChanged(
    Uri url, {
    String? etag,
    SourceHeaders? headers,
    CancelToken? cancelToken,
    void Function(int received, int? total)? onReceiveProgress,
  }) async {
    final response = await _get<ResponseBody>(
      url,
      ResponseType.stream,
      headers,
      cancelToken,
      useDefaultHeaders: false,
      requestHeaders: {'If-None-Match': ?etag},
      validateStatus: (status) =>
          status != null && (status == 304 || status >= 200 && status < 300),
    );
    if (response.statusCode == 304) {
      await response.data?.stream.drain<void>().catchError((Object _) {});
      return null;
    }
    final body = response.data!;
    return ConditionalStream(
      _bodyStream(url, body, cancelToken, onReceiveProgress),
      etag: body.headers['etag']?.firstOrNull,
    );
  }

  /// Ferme les connexions ouvertes ; le client n'est plus utilisable.
  void close() => _dio.close(force: true);

  Future<Response<T>> _get<T>(
    Uri url,
    ResponseType responseType,
    SourceHeaders? headers,
    CancelToken? cancelToken, {
    bool useDefaultHeaders = true,
    ProgressCallback? onReceiveProgress,
    Map<String, String>? requestHeaders,
    ValidateStatus? validateStatus,
  }) async {
    try {
      return await _dio.getUri<T>(
        url,
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
        options: Options(
          responseType: responseType,
          headers: requestHeaders,
          validateStatus: validateStatus,
          extra: {
            SourceHeadersInterceptor.extraKey: ?headers,
            if (!useDefaultHeaders)
              SourceHeadersInterceptor.withoutDefaultsKey: true,
          },
        ),
      );
    } on DioException catch (error, stackTrace) {
      Error.throwWithStackTrace(NetworkException.fromDio(error), stackTrace);
    }
  }

  static NetworkException _streamFailure(Uri url, CancelToken? cancelToken) =>
      NetworkException(
        cancelToken?.isCancelled ?? false
            ? NetworkErrorKind.cancelled
            : NetworkErrorKind.connection,
        origin: maskUrl(url),
      );
}

/// Corps d'une réponse conditionnelle ([NetworkClient.getStreamIfChanged]).
final class ConditionalStream {
  const ConditionalStream(this.stream, {this.etag});

  final Stream<Uint8List> stream;

  /// `ETag` de la réponse, à renvoyer à la requête suivante ; `null` si le
  /// serveur n'en donne pas.
  final String? etag;
}
