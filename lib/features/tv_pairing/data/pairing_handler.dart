import 'dart:async';
import 'dart:convert';

import 'package:shelf/shelf.dart';

import '../../../core/utils/app_log.dart';
import '../domain/pairing_page_texts.dart';
import '../domain/pairing_server.dart';
import '../domain/pairing_session.dart';
import '../domain/pairing_submission.dart';
import 'pairing_page.dart';

/// Routes du serveur de jumelage (US09, spec § Jumelage, ADR 0031).
///
/// - `GET /` : saisie du code à 6 chiffres (adresse en clair).
/// - `POST /code` : un bon code renvoie vers `/pair?t=<jeton>`.
/// - `GET /pair?t=<jeton>[&type=xtream]` : formulaire M3U ou Xtream
///   (QR code).
/// - `POST /pair` : envoi du formulaire, avec le jeton.
///
/// Jeton absent ou faux, code faux, méthode inattendue, corps illisible ou
/// trop gros : requête invalide, refusée et comptée. Au bout de 5, la
/// session se ferme. Le reste (`/favicon.ico`…) reçoit 404 sans être
/// compté. Le corps des requêtes n'est jamais journalisé, ni l'URL, qui
/// porte le jeton.
final class PairingHandler {
  PairingHandler({
    required this.session,
    required PairingPageTexts texts,
    required this.onSubmit,
    required this.onEvent,
  }) : _pages = PairingPages(texts);

  /// Taille maximale d'un corps de requête.
  static const int maxBodyBytes = 16 * 1024;

  final PairingSession session;
  final PairingSubmitHandler onSubmit;
  final void Function(PairingEvent event) onEvent;
  final PairingPages _pages;

  bool _busy = false;

  Future<Response> call(Request request) async {
    try {
      onEvent(PairingEvent.request);
      if (session.closed) return _html(410, _pages.closed());
      final get = request.method == 'GET' || request.method == 'HEAD';
      final post = request.method == 'POST';
      return switch (request.url.path) {
        '' when get => _html(200, _pages.code()),
        'code' when post => await _exchangeCode(request),
        'pair' when get => _form(request),
        'pair' when post => await _submit(request),
        'code' || 'pair' => _invalid(405, _pages.refused()),
        _ => Response.notFound(null, headers: _securityHeaders),
      };
    } on Object catch (error) {
      // Ni l'URL ni le corps : seulement le type de l'erreur.
      AppLog.warning('Jumelage : requête en échec (${error.runtimeType})');
      return _html(500, _pages.refused());
    }
  }

  Future<Response> _exchangeCode(Request request) async {
    final fields = await _formFields(request);
    if (fields == null) return _invalid(400, _pages.code(wrong: true));
    if (!session.checkCode(fields['code'])) {
      return _invalid(403, _pages.code(wrong: true));
    }
    session.consumeCode();
    onEvent(PairingEvent.secretsChanged);
    final token = Uri.encodeQueryComponent(session.token);
    return Response(
      303,
      headers: {..._securityHeaders, 'location': '/pair?t=$token'},
    );
  }

  Response _form(Request request) {
    final query = request.url.queryParameters;
    if (!session.checkToken(query['t'])) return _invalid(403, _pages.refused());
    final type = query['type'] == PairingSourceType.xtream.name
        ? PairingSourceType.xtream
        : PairingSourceType.m3u;
    return _html(200, _pages.form(token: session.token, type: type));
  }

  Future<Response> _submit(Request request) async {
    final fields = await _formFields(request);
    if (fields == null) return _invalid(400, _pages.refused());
    if (!session.checkToken(fields['t'])) {
      return _invalid(403, _pages.refused());
    }
    final type = PairingSourceType.values
        .where((value) => value.name == fields['type'])
        .firstOrNull;
    if (type == null) return _invalid(400, _pages.refused());
    if (_busy) return _html(409, _pages.busy());

    String field(PairingField name) => fields[name.name] ?? '';
    final submission = switch (type) {
      PairingSourceType.m3u => M3uPairingSubmission(
        url: field(PairingField.url),
        name: field(PairingField.name),
      ),
      PairingSourceType.xtream => XtreamPairingSubmission(
        server: field(PairingField.server),
        username: field(PairingField.username),
        password: field(PairingField.password),
        name: field(PairingField.name),
      ),
    };
    final values = {
      for (final name in PairingField.values)
        if (name != PairingField.password) name: field(name),
    };

    _busy = true;
    final PairingOutcome outcome;
    try {
      outcome = await onSubmit(submission);
    } finally {
      _busy = false;
    }
    switch (outcome) {
      case PairingAdded(:final summary):
        session.consumeToken();
        return _html(200, _pages.done(summary));
      case PairingInvalidFields(:final errors):
        return _html(
          422,
          _pages.form(
            token: session.token,
            type: type,
            values: values,
            errors: errors,
          ),
        );
      case PairingFailed(:final message, :final field):
        session.consumeToken();
        onEvent(PairingEvent.secretsChanged);
        return _html(
          422,
          _pages.form(
            token: session.token,
            type: type,
            values: values,
            errors: {?field: message},
            banner: field == null ? message : null,
          ),
        );
      case PairingBusy():
        return _html(409, _pages.busy());
    }
  }

  /// Champs d'un formulaire `application/x-www-form-urlencoded` ; `null`
  /// si le corps est d'un autre type, trop gros ou illisible.
  Future<Map<String, String>?> _formFields(Request request) async {
    if (request.mimeType != 'application/x-www-form-urlencoded') return null;
    final length = request.contentLength;
    if (length != null && length > maxBodyBytes) return null;
    final bytes = <int>[];
    await for (final chunk in request.read()) {
      bytes.addAll(chunk);
      if (bytes.length > maxBodyBytes) return null;
    }
    try {
      return Uri.splitQueryString(utf8.decode(bytes));
    } on FormatException {
      return null;
    } on ArgumentError {
      return null;
    }
  }

  /// Compte une requête invalide ; à la limite, la session se ferme.
  Response _invalid(int status, String page) {
    if (session.recordInvalid()) {
      AppLog.warning('Jumelage : trop de requêtes invalides, arrêt');
      onEvent(PairingEvent.closed);
      return _html(403, _pages.closed());
    }
    return _html(status, page);
  }

  static Response _html(int status, String page) => Response(
    status,
    body: page,
    headers: {..._securityHeaders, 'content-type': 'text/html; charset=utf-8'},
  );

  static const Map<String, String> _securityHeaders = {
    'cache-control': 'no-store',
    'referrer-policy': 'no-referrer',
    'x-content-type-options': 'nosniff',
    'x-frame-options': 'DENY',
    'content-security-policy':
        "default-src 'none'; style-src 'unsafe-inline'; "
        "script-src 'unsafe-inline'; form-action 'self'; "
        "frame-ancestors 'none'; base-uri 'none'",
  };
}
