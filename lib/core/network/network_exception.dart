import 'dart:io';

import 'package:dio/dio.dart';

import 'secret_masker.dart';

/// Nature d'un échec réseau, pour choisir le message à l'utilisateur.
enum NetworkErrorKind {
  /// Délai de connexion, d'envoi ou de réception dépassé.
  timeout,

  /// Requête annulée par l'app (écran quitté, import interrompu…).
  cancelled,

  /// Hôte injoignable, DNS, connexion refusée ou coupée.
  connection,

  /// Réponse HTTP hors 2xx ([NetworkException.statusCode]).
  badStatus,

  /// Certificat TLS refusé.
  badCertificate,

  /// Autre échec.
  unknown,
}

/// Échec réseau remonté par [NetworkClient], à la place de `DioException`.
///
/// Ne garde ni l'URL complète, ni les en-têtes, ni le corps de la réponse,
/// ni l'erreur d'origine : `player_api.php` renvoie l'identifiant et le mot
/// de passe dans sa réponse, et les URL les contiennent (ADR 0002).
final class NetworkException implements Exception {
  const NetworkException(this.kind, {this.statusCode, this.origin});

  /// Traduit une [DioException] sans rien garder de sensible.
  factory NetworkException.fromDio(DioException error) {
    final origin = maskUrl(error.requestOptions.uri);
    final kind = switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout => NetworkErrorKind.timeout,
      DioExceptionType.cancel => NetworkErrorKind.cancelled,
      DioExceptionType.connectionError => NetworkErrorKind.connection,
      DioExceptionType.badCertificate => NetworkErrorKind.badCertificate,
      DioExceptionType.badResponse => NetworkErrorKind.badStatus,
      DioExceptionType.unknown => switch (error.error) {
        SocketException() || HttpException() => NetworkErrorKind.connection,
        HandshakeException() => NetworkErrorKind.badCertificate,
        _ => NetworkErrorKind.unknown,
      },
    };
    return NetworkException(
      kind,
      statusCode: kind == NetworkErrorKind.badStatus
          ? error.response?.statusCode
          : null,
      origin: origin,
    );
  }

  final NetworkErrorKind kind;

  /// Code HTTP, pour [NetworkErrorKind.badStatus].
  final int? statusCode;

  /// Serveur visé, réduit à `schéma://hôte:port/…`.
  final String? origin;

  @override
  String toString() => [
    'NetworkException(${kind.name}',
    if (statusCode != null) ', $statusCode',
    if (origin != null) ', $origin',
    ')',
  ].join();
}
