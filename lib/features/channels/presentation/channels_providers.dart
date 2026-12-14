import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/image_disk_cache.dart';
import '../../../core/network/network_provider.dart';
import '../../../core/utils/app_log.dart';
import '../domain/channel.dart';
import '../domain/channel_repository.dart';
import '../domain/favorites_repository.dart';
import '../domain/history_repository.dart';
import '../domain/stream_locator.dart';

/// Fourni par `app/providers.dart` (drift), ou par une doublure en test.
final channelRepositoryProvider = Provider<ChannelRepository>(
  (ref) => throw UnimplementedError(
    'channelRepositoryProvider : fourni par appProviderOverrides '
    '(app/providers.dart).',
  ),
);

/// URL de lecture d'une chaîne : telle quelle par défaut (M3U) ;
/// `app/providers.dart` branche la reconstruction des URL Xtream (US05).
final streamLocatorProvider = Provider<StreamLocator>(
  (ref) => const DirectStreamLocator(),
);

/// Fourni par `app/providers.dart` (drift), ou par une doublure en test.
final historyRepositoryProvider = Provider<HistoryRepository>(
  (ref) => throw UnimplementedError(
    'historyRepositoryProvider : fourni par appProviderOverrides '
    '(app/providers.dart).',
  ),
);

/// Fourni par `app/providers.dart` (drift), ou par une doublure en test.
final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (ref) => throw UnimplementedError(
    'favoritesRepositoryProvider : fourni par appProviderOverrides '
    '(app/providers.dart).',
  ),
);

/// Clés des chaînes favorites (US03).
final favoriteKeysProvider = StreamProvider.autoDispose<Set<ChannelKey>>(
  (ref) => ref.watch(favoritesRepositoryProvider).watchKeys(),
);

/// La chaîne de [key] est-elle favorite ? `false` tant que la base n'a pas
/// répondu.
final isFavoriteProvider = Provider.autoDispose.family<bool, ChannelKey>(
  (ref, key) => ref.watch(favoriteKeysProvider).value?.contains(key) ?? false,
);

/// Ajoute ou retire une chaîne des favoris (US03).
final favoriteTogglerProvider = Provider<FavoriteToggler>(
  (ref) => FavoriteToggler(ref.watch(favoritesRepositoryProvider)),
);

/// Bouton favori de l'aperçu PC et du lecteur.
final class FavoriteToggler {
  const FavoriteToggler(this._favorites);

  final FavoritesRepository _favorites;

  /// Ajoute [key] si [favorite] est vrai, la retire sinon. Un échec est
  /// journalisé sans l'URL du flux ; le bouton garde alors son état.
  Future<void> set(ChannelKey key, {required bool favorite}) async {
    try {
      if (favorite) {
        await _favorites.add(key, at: DateTime.now().toUtc());
      } else {
        await _favorites.remove(key);
      }
    } on Object catch (error) {
      AppLog.warning(
        'Favori non enregistré',
        error: error,
        secrets: [key.streamUrl],
      );
    }
  }
}

/// Groupes des sources actives ; `null` = « Sans groupe », en dernier.
final channelGroupsProvider = StreamProvider.autoDispose<List<String?>>(
  (ref) => ref.watch(channelRepositoryProvider).watchGroups(),
);

/// Groupes et leur nombre de chaînes (Direct TV, T10).
final channelGroupCountsProvider =
    StreamProvider.autoDispose<List<ChannelGroupCount>>(
      (ref) => ref.watch(channelRepositoryProvider).watchGroupCounts(),
    );

/// Nombre total de chaînes des sources actives.
final channelCountProvider = StreamProvider.autoDispose<int>(
  (ref) => ref.watch(channelRepositoryProvider).watchCount(),
);

/// Chaînes d'un filtre, dans l'ordre des playlists.
final channelsProvider = StreamProvider.autoDispose
    .family<List<Channel>, ChannelFilter>(
      (ref, filter) =>
          ref.watch(channelRepositoryProvider).watchChannels(filter),
    );

/// Image du logo d'une chaîne, chargée à l'affichage et gardée en cache
/// disque ; `null` sans logo (initiales).
typedef ChannelLogoImage = ImageProvider? Function(String? url);

final channelLogoImageProvider = Provider<ChannelLogoImage>((ref) {
  final cache = ref.watch(logoCacheProvider);
  return (url) =>
      url == null || url.isEmpty ? null : CachedDiskImage(url, cache);
});
