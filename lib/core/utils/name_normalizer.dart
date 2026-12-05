/// Lettres accentuées et ligatures des alphabets latins, en minuscules, vers
/// leur forme sans accent.
const Map<String, String> _folded = {
  'à': 'a', 'á': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a', 'ā': 'a', //
  'ă': 'a', 'ą': 'a', //
  'ç': 'c', 'ć': 'c', 'č': 'c', 'ĉ': 'c', 'ċ': 'c', //
  'ď': 'd', 'đ': 'd', 'ð': 'd', //
  'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e', 'ē': 'e', 'ė': 'e', 'ę': 'e', //
  'ě': 'e', 'ĕ': 'e', //
  'ğ': 'g', 'ĝ': 'g', 'ġ': 'g', 'ģ': 'g', //
  'ĥ': 'h', 'ħ': 'h', //
  'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i', 'ī': 'i', 'ı': 'i', 'į': 'i', //
  'ĩ': 'i', 'ĭ': 'i', //
  'ĵ': 'j', 'ķ': 'k', //
  'ł': 'l', 'ľ': 'l', 'ĺ': 'l', 'ļ': 'l', 'ŀ': 'l', //
  'ñ': 'n', 'ń': 'n', 'ň': 'n', 'ņ': 'n', //
  'ò': 'o', 'ó': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', 'ø': 'o', 'ō': 'o', //
  'ő': 'o', 'ŏ': 'o', //
  'ŕ': 'r', 'ř': 'r', 'ŗ': 'r', //
  'š': 's', 'ś': 's', 'ş': 's', 'ș': 's', 'ŝ': 's', 'ß': 'ss', //
  'ť': 't', 'ţ': 't', 'ț': 't', 'ŧ': 't', 'þ': 'th', //
  'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u', 'ū': 'u', 'ů': 'u', 'ű': 'u', //
  'ų': 'u', 'ũ': 'u', 'ŭ': 'u', //
  'ŵ': 'w', 'ý': 'y', 'ÿ': 'y', 'ŷ': 'y', //
  'ž': 'z', 'ź': 'z', 'ż': 'z', //
  'æ': 'ae', 'œ': 'oe',
};

final RegExp _spaces = RegExp(r'\s+');

/// Accents combinants (U+0300 à U+036F) : un nom décomposé (« e » suivi de
/// U+0301, fréquent dans les fichiers venus de macOS) et le « i » pointé que
/// `toLowerCase` tire de « İ » perdent ainsi leur accent.
bool _isCombiningMark(int rune) => rune >= 0x0300 && rune <= 0x036F;

/// Forme de comparaison d'un nom de chaîne (`channels.nom_normalise`) et
/// d'une recherche (US03) : minuscules, sans accents, espaces regroupés.
///
/// Partagée avec le rapprochement EPG (RG3). Tout changement de résultat
/// demande une migration qui recalcule `nom_normalise`
/// (`renormalizeChannelNames`, `core/database/migrations.dart`).
String normalizeName(String name) {
  final lower = name.toLowerCase().trim();
  final buffer = StringBuffer();
  for (final rune in lower.runes) {
    if (_isCombiningMark(rune)) continue;
    final char = String.fromCharCode(rune);
    buffer.write(_folded[char] ?? char);
  }
  return buffer.toString().replaceAll(_spaces, ' ');
}
