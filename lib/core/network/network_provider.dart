import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../utils/app_version.dart';
import 'logo_cache.dart';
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

/// Cache disque des logos de chaîne, dans `<cache de l'app>/logos`.
final logoCacheProvider = Provider<LogoCache>(
  (ref) => LogoCache(
    client: ref.watch(networkClientProvider),
    directory: () async {
      final cache = await getApplicationCacheDirectory();
      return Directory('${cache.path}${Platform.pathSeparator}logos');
    },
  ),
);
