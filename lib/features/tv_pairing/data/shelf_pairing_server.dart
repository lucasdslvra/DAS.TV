import 'dart:io';

import 'package:shelf/shelf_io.dart' as shelf_io;

import '../domain/pairing_page_texts.dart';
import '../domain/pairing_server.dart';
import '../domain/pairing_session.dart';
import 'pairing_handler.dart';

/// Serveur de jumelage `shelf`, lié à l'adresse locale de la TV (US09).
final class ShelfPairingServerHost implements PairingServerHost {
  const ShelfPairingServerHost({this.preferredPort = 8080});

  /// Port essayé d'abord, pour une adresse courte ; un port libre s'il est
  /// pris.
  final int preferredPort;

  @override
  Future<PairingServerHandle> start({
    required String address,
    required PairingSession session,
    required PairingPageTexts texts,
    required PairingSubmitHandler onSubmit,
    required void Function(PairingEvent event) onEvent,
  }) async {
    final handler = PairingHandler(
      session: session,
      texts: texts,
      onSubmit: onSubmit,
      onEvent: onEvent,
    );
    HttpServer server;
    try {
      server = await _serve(handler, address, preferredPort);
    } on SocketException {
      server = await _serve(handler, address, 0);
    }
    return _ShelfHandle(server, address);
  }

  static Future<HttpServer> _serve(
    PairingHandler handler,
    String address,
    int port,
  ) async {
    final server = await shelf_io.serve(
      handler.call,
      address,
      port,
      poweredByHeader: null,
    );
    server.autoCompress = false;
    return server;
  }
}

final class _ShelfHandle implements PairingServerHandle {
  _ShelfHandle(this._server, this.address);

  final HttpServer _server;

  @override
  final String address;

  @override
  int get port => _server.port;

  @override
  Future<void> close() => _server.close();
}
