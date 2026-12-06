import 'package:dio/dio.dart';

import 'source_headers.dart';

/// Ajoute à chaque requête le User-Agent et le Referer de la source, avec
/// repli sur les valeurs par défaut des réglages (US15).
///
/// La source passe ses en-têtes dans `Options.extra[extraKey]` ; le
/// [NetworkClient] s'en charge.
class SourceHeadersInterceptor extends Interceptor {
  SourceHeadersInterceptor({required this._defaults});

  /// Clé de `RequestOptions.extra` qui porte les [SourceHeaders].
  static const extraKey = 'dastv.sourceHeaders';

  /// Clé de `RequestOptions.extra` : `true` quand seuls les en-têtes passés
  /// s'appliquent, sans les valeurs des réglages (requête anonyme vers
  /// GitHub, US17).
  static const withoutDefaultsKey = 'dastv.withoutDefaultHeaders';

  final SourceHeaders Function() _defaults;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final source = options.extra[extraKey] as SourceHeaders?;
    final headers = options.extra[withoutDefaultsKey] == true
        ? const SourceHeaders().overriddenBy(source)
        : _defaults().overriddenBy(source);
    _apply(options.headers, 'User-Agent', headers.userAgent);
    _apply(options.headers, 'Referer', headers.referer);
    handler.next(options);
  }

  static void _apply(Map<String, dynamic> headers, String name, String? value) {
    if (value == null || value.trim().isEmpty) {
      headers.remove(name);
    } else {
      headers[name] = value;
    }
  }
}
