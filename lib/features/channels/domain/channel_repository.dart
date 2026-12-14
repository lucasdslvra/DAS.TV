import 'channel.dart';

/// Chaînes des sources actives.
abstract interface class ChannelRepository {
  /// Groupes dans l'ordre de leur première apparition dans les playlists ;
  /// `null` (« Sans groupe ») en dernier s'il existe.
  Stream<List<String?>> watchGroups();

  /// Groupes dans le même ordre que [watchGroups], avec leur nombre de
  /// chaînes (Direct TV, T10).
  Stream<List<ChannelGroupCount>> watchGroupCounts();

  /// Chaînes de [filter], dans l'ordre des playlists ; favoris dans l'ordre
  /// d'ajout ([FavoriteChannels]).
  Stream<List<Channel>> watchChannels(ChannelFilter filter);

  /// Nombre total de chaînes.
  Stream<int> watchCount();
}
