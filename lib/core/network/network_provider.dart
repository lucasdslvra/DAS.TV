import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/app_version.dart';
import 'network_client.dart';

/// En-têtes par défaut, quand ni la chaîne ni la source n'en imposent.
/// Les réglages (US15) remplaceront ce provider par leurs valeurs.
final defaultHeadersProvider = Provider<SourceHeaders>(
  (ref) => const SourceHeaders(userAgent: defaultUserAgent),
);

/// Client HTTP de l'app, fermé à la libération du provider.
final networkClientProvider = Provider<NetworkClient>((ref) {
  final client = NetworkClient(
    defaultHeaders: () => ref.read(defaultHeadersProvider),
  );
  ref.onDispose(client.close);
  return client;
});
