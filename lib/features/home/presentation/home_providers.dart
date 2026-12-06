import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../channels/domain/channel.dart';
import '../../channels/presentation/channels_providers.dart';

/// Dernière chaîne regardée parmi les sources actives.
final lastWatchedChannelProvider = StreamProvider.autoDispose<Channel?>(
  (ref) => ref.watch(historyRepositoryProvider).watchLastWatched(),
);

/// Chaînes regardées parmi les sources actives, la plus récente d'abord
/// (rangée « Récemment regardées », US12).
final recentChannelsProvider = StreamProvider.autoDispose<List<Channel>>(
  (ref) => ref.watch(historyRepositoryProvider).watchRecent(),
);

/// Chaîne du hero de l'Accueil (US14) : la dernière regardée, à défaut le
/// premier favori (le plus anciennement ajouté), sinon aucune.
///
/// En chargement tant que l'historique, puis au besoin les favoris, n'ont
/// pas répondu. Un historique illisible compte comme vide.
final homeHeroProvider = Provider.autoDispose<AsyncValue<Channel?>>((ref) {
  final last = ref.watch(lastWatchedChannelProvider);
  if (last.value case final channel?) return AsyncData(channel);
  if (last.isLoading && !last.hasValue) return const AsyncLoading();
  return ref
      .watch(channelsProvider(const FavoriteChannels()))
      .whenData((favorites) => favorites.firstOrNull);
});
