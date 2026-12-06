import 'name_normalizer.dart';

/// Mentions de qualité retirées du nom avant le rapprochement (RG3,
/// décision du 30/11/2026).
const Set<String> _qualityTokens = {
  'hd',
  'fhd',
  'sd',
  'uhd',
  '4k',
  '1080p',
  '720p',
  'hevc',
};

/// Tout ce qui n'est ni lettre, ni chiffre, ni `+` sépare les mots.
final RegExp _separators = RegExp(r'[^\p{L}\p{N}+]+', unicode: true);

/// Clé de rapprochement d'un nom de chaîne avec le guide (RG3) : minuscules,
/// sans accents, sans mention de qualité (HD, FHD, SD, UHD, 4K, 1080p, 720p,
/// HEVC), sans ponctuation ni espaces. `+` est gardé : « Canal+ » et
/// « Canal +1 » restent distinctes de « Canal ».
///
/// « Canal Nord HD », « CANAL NORD » et « Canal-Nord » donnent `canalnord` ;
/// `null` si rien ne reste (nom vide ou fait de mentions de qualité).
String? epgNameKey(String name) {
  final words = normalizeName(name)
      .split(_separators)
      .where((word) => word.isNotEmpty && !_qualityTokens.contains(word));
  final key = words.join();
  return key.isEmpty ? null : key;
}
