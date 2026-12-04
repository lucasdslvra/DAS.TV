/// Lettres accentuées et ligatures courantes, en minuscules, vers leur forme
/// sans accent.
const Map<String, String> _folded = {
  'à': 'a', 'á': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a', 'ā': 'a', //
  'ç': 'c', 'ć': 'c', 'č': 'c', //
  'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e', 'ē': 'e', 'ė': 'e', 'ę': 'e', //
  'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i', 'ī': 'i', //
  'ł': 'l', 'ñ': 'n', 'ń': 'n', //
  'ò': 'o', 'ó': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', 'ø': 'o', 'ō': 'o', //
  'š': 's', 'ś': 's', 'ß': 'ss', //
  'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u', 'ū': 'u', //
  'ý': 'y', 'ÿ': 'y', 'ž': 'z', 'ź': 'z', 'ż': 'z', //
  'æ': 'ae', 'œ': 'oe',
};

final RegExp _spaces = RegExp(r'\s+');

/// Forme de comparaison d'un nom de chaîne (`channels.nom_normalise`) :
/// minuscules, sans accents, espaces regroupés.
///
/// Version du prototype d'import (T07) ; US03 l'affinera si la recherche le
/// demande.
String normalizeName(String name) {
  final lower = name.toLowerCase().trim();
  final buffer = StringBuffer();
  for (final rune in lower.runes) {
    final char = String.fromCharCode(rune);
    buffer.write(_folded[char] ?? char);
  }
  return buffer.toString().replaceAll(_spaces, ' ');
}
