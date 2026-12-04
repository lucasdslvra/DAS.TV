import 'dart:io';

/// Serveur HTTP local pour les tests du client réseau : aucun appel hors de
/// la machine.
class LocalServer {
  LocalServer._(this._server);

  final HttpServer _server;

  /// En-têtes de chaque requête reçue.
  final List<HttpHeaders> requests = [];

  static Future<LocalServer> start(
    Future<void> Function(HttpRequest request) handler,
  ) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final local = LocalServer._(server);
    server.listen((request) async {
      local.requests.add(request.headers);
      await handler(request);
    });
    return local;
  }

  /// URL du serveur, avec des identifiants fictifs dans le chemin et les
  /// paramètres, comme une URL Xtream ou M3U.
  Uri url([String path = '/live/lecteur42/Mdp-Secret_9/1234.ts']) => Uri.parse(
    'http://127.0.0.1:${_server.port}$path?username=lecteur42&password=Mdp-Secret_9',
  );

  String get origin => 'http://127.0.0.1:${_server.port}/…';

  Future<void> close() => _server.close(force: true);
}
