import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/pairing_server.dart';

Never _notWired(String name) => throw UnimplementedError(
  '$name : fourni par appProviderOverrides (app/providers.dart).',
);

/// Serveur HTTP local du jumelage (US09).
final pairingServerHostProvider = Provider<PairingServerHost>(
  (ref) => _notWired('pairingServerHostProvider'),
);

/// Adresse de la TV sur le réseau local.
final localAddressFinderProvider = Provider<LocalAddressFinder>(
  (ref) => _notWired('localAddressFinderProvider'),
);
