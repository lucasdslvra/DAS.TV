/// Cache disque des images (logos de chaîne, affiches en v1.2), vidé depuis
/// Réglages › Stockage (US15).
///
/// Ne touche jamais à la base : sources, favoris et historique restent.
abstract interface class ImageCacheStore {
  /// Place occupée, en octets.
  Future<int> size();

  /// Supprime les images en cache et rend la place libérée, en octets.
  Future<int> clear();
}
