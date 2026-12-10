import 'dart:convert';
import 'dart:io';

import '../../../core/network/local_server.dart';

/// Identifiants fictifs du serveur de test : ils ne doivent jamais
/// apparaître en base ni dans un journal (RG6).
const fakeUsername = 'lecteur42';
const fakePassword = 'Mdp-Secret_9';

String _fixture(String name) =>
    File('test/fixtures/xtream/$name').readAsStringSync();

/// Serveur Xtream Codes local (`player_api.php`, `xmltv.php`), sur les
/// fixtures de `test/fixtures/xtream/` et `test/fixtures/xmltv/`. Aucun appel
/// hors de la machine.
final class FakeXtreamServer {
  FakeXtreamServer._(this._server);

  final LocalServer _server;

  /// Réponses, modifiables par chaque test.
  String account = _fixture('account.json');
  String categories = _fixture('categories.json');
  String streams = _fixture('streams.json');

  /// Films (US06) ; `vodStatus` autre que 200 : catalogue des films en
  /// échec.
  String vodCategories = _fixture('vod_categories.json');
  String vodStreams = _fixture('vod_streams.json');
  String vodInfo = _fixture('vod_info.json');
  int vodStatus = 200;
  List<int> xmltv = File('test/fixtures/xmltv/guide.xml').readAsBytesSync();
  int accountStatus = 200;
  int xmltvStatus = 200;

  /// Réponse à des identifiants refusés.
  String rejected = '{"user_info":{"auth":0}}';

  /// Chemins et actions reçus : `player_api.php`, `player_api.php
  /// get_live_streams`, `xmltv.php`, `guide-perso.xml`.
  final List<String> calls = [];

  static Future<FakeXtreamServer> start() async {
    late FakeXtreamServer fake;
    final server = await LocalServer.start((request) => fake._handle(request));
    return fake = FakeXtreamServer._(server);
  }

  /// Adresse du serveur, telle que l'utilisateur la saisit.
  Uri get base => Uri.parse(_server.origin.replaceAll('/…', ''));

  Future<void> close() => _server.close();

  Future<void> _handle(HttpRequest request) async {
    final response = request.response;
    final query = request.uri.queryParameters;
    final path = request.uri.pathSegments.lastOrNull ?? '';
    final action = query['action'];
    calls.add([path, ?action].join(' '));
    final authorized =
        query['username'] == fakeUsername && query['password'] == fakePassword;
    switch (path) {
      case 'player_api.php':
        response.headers.contentType = ContentType.json;
        if (!authorized) {
          response.write(rejected);
        } else if (action == null) {
          response.statusCode = accountStatus;
          response.add(utf8.encode(account));
        } else if (action == 'get_live_categories') {
          response.add(utf8.encode(categories));
        } else if (action == 'get_live_streams') {
          response.add(utf8.encode(streams));
        } else if (action == 'get_vod_categories') {
          response.statusCode = vodStatus;
          response.add(utf8.encode(vodCategories));
        } else if (action == 'get_vod_streams') {
          response.statusCode = vodStatus;
          response.add(utf8.encode(vodStreams));
        } else if (action == 'get_vod_info') {
          response.add(utf8.encode(vodInfo));
        } else {
          response.write('[]');
        }
      case 'xmltv.php':
        response.statusCode = authorized ? xmltvStatus : 403;
        if (authorized && xmltvStatus == 200) response.add(xmltv);
      case 'guide-perso.xml':
        response.add(xmltv);
      default:
        response.statusCode = 404;
    }
    await response.close();
  }
}
