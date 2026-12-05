import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/logo_cache.dart';
import '../../../core/network/network_provider.dart';
import '../domain/channel.dart';
import '../domain/channel_repository.dart';
import '../domain/history_repository.dart';

/// Fourni par `app/providers.dart` (drift), ou par une doublure en test.
final channelRepositoryProvider = Provider<ChannelRepository>(
  (ref) => throw UnimplementedError(
    'channelRepositoryProvider : fourni par appProviderOverrides '
    '(app/providers.dart).',
  ),
);

/// Fourni par `app/providers.dart` (drift), ou par une doublure en test.
final historyRepositoryProvider = Provider<HistoryRepository>(
  (ref) => throw UnimplementedError(
    'historyRepositoryProvider : fourni par appProviderOverrides '
    '(app/providers.dart).',
  ),
);

/// Groupes des sources actives ; `null` = « Sans groupe », en dernier.
final channelGroupsProvider = StreamProvider.autoDispose<List<String?>>(
  (ref) => ref.watch(channelRepositoryProvider).watchGroups(),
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
      url == null || url.isEmpty ? null : CachedLogoImage(url, cache);
});
