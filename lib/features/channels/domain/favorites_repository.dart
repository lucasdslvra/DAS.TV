import 'channel.dart';

/// Chaînes favorites (table `favorites`), sur la clé stable [ChannelKey].
///
/// Un favori survit au rafraîchissement de sa source (RG4) : si sa chaîne
/// disparaît, il reste en base et réapparaît avec elle. Il part avec sa
/// source. La liste des chaînes favorites passe par `FavoriteChannels`.
abstract interface class FavoritesRepository {
  /// Clés de tous les favoris, même ceux dont la chaîne a disparu.
  Stream<Set<ChannelKey>> watchKeys();

  /// Ajoute [key] aux favoris à [at] (UTC) ; sans effet si elle y est déjà.
  Future<void> add(ChannelKey key, {required DateTime at});

  /// Retire [key] des favoris ; sans effet si elle n'y est pas.
  Future<void> remove(ChannelKey key);
}
