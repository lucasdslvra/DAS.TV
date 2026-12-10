import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../utils/app_version.dart';
import 'image_cache_budget.dart';
import 'image_disk_cache.dart';
import 'network_client.dart';

/// En-têtes par défaut, quand ni la chaîne ni la source n'en imposent.
/// Dans l'app, les réglages (US15) le remplacent par leurs valeurs
/// (`defaultHeadersFromSettings`).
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

/// Délais des images (logos, affiches) : une image qui tarde est
/// abandonnée vite (titre à la place) et libère sa place dans la file,
/// plutôt que de retenir les suivantes jusqu'à 45 s.
const imageTimeouts = NetworkTimeouts(
  connect: Duration(seconds: 5),
  send: Duration(seconds: 5),
  receive: Duration(seconds: 12),
);

/// Client HTTP des images, aux délais courts ([imageTimeouts]).
final imageClientProvider = Provider<NetworkClient>((ref) {
  final client = NetworkClient(
    defaultHeaders: () => ref.read(defaultHeadersProvider),
    timeouts: imageTimeouts,
  );
  ref.onDispose(client.close);
  return client;
});

/// Téléchargements d'affiches simultanés sur TMDB, un CDN : une grille de
/// films en montre une trentaine à la fois. Les autres serveurs (ceux des
/// fournisseurs) gardent la limite par défaut de [ImageDiskCache], basse,
/// par précaution contre leurs protections anti-abus.
const Map<String, int> posterHostLimits = {'image.tmdb.org': 10};

/// Dossier du cache des logos : `<cache de l'app>/logos`.
Future<Directory> logoCacheDirectory() => _cacheDirectory('logos');

/// Dossier du cache des affiches : `<cache de l'app>/posters` (US06).
Future<Directory> posterCacheDirectory() => _cacheDirectory('posters');

Future<Directory> _cacheDirectory(String name) async {
  final cache = await getApplicationCacheDirectory();
  return Directory('${cache.path}${Platform.pathSeparator}$name');
}

/// Dossiers du cache des images, comptés ensemble dans la limite.
Future<List<Directory>> imageCacheDirectories() async => [
  await logoCacheDirectory(),
  await posterCacheDirectory(),
];

/// Limite du cache des images par défaut (RG11).
const int defaultImageCacheLimitBytes = 500 * 1024 * 1024;

/// Limite du cache des images, en octets. Dans l'app, les réglages
/// (Réglages › Stockage › Limite du cache, US06) la remplacent.
final imageCacheLimitProvider = Provider<int>(
  (ref) => defaultImageCacheLimitBytes,
);

/// Limite partagée par les logos et les affiches (RG11). Lit la limite à
/// chaque image écrite : un changement de réglage vaut aussitôt.
final imageCacheBudgetProvider = Provider<ImageCacheBudget>(
  (ref) => ImageCacheBudget(
    directories: imageCacheDirectories,
    maxBytes: () => ref.read(imageCacheLimitProvider),
  ),
);

/// Cache disque des logos de chaîne, dans [logoCacheDirectory].
final logoCacheProvider = Provider<ImageDiskCache>(
  (ref) => ImageDiskCache(
    client: ref.watch(imageClientProvider),
    directory: logoCacheDirectory,
    budget: ref.watch(imageCacheBudgetProvider),
  ),
);

/// Cache disque des affiches de films, dans [posterCacheDirectory].
final posterCacheProvider = Provider<ImageDiskCache>(
  (ref) => ImageDiskCache(
    client: ref.watch(imageClientProvider),
    directory: posterCacheDirectory,
    hostLimits: posterHostLimits,
    budget: ref.watch(imageCacheBudgetProvider),
  ),
);
