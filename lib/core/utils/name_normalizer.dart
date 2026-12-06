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

final RegExp _space = RegExp(r'\s');

/// Partie de [name] trouvée par [query], selon les règles de [normalizeName]
/// (casse, accents, espaces) : indices de début et de fin (exclue) dans
/// [name] tel qu'affiché, pour la mettre en évidence (US16). `null` si
/// [query] est vide après normalisation ou n'apparaît pas dans le nom.
///
/// La normalisation peut changer la longueur (« ß » → « ss », « e » suivi
/// d'un accent combinant → « e », espaces regroupés) : chaque caractère
/// normalisé garde la plage du caractère d'origine qui l'a produit.
(int, int)? findNormalizedMatch(String name, String query) {
  final needle = normalizeName(query);
  if (needle.isEmpty) return null;

  // Unités de code du nom normalisé, chacune avec sa plage dans [name].
  final units = StringBuffer();
  final starts = <int>[];
  final ends = <int>[];
  void add(String text, int start, int end) {
    units.write(text);
    for (var i = 0; i < text.length; i++) {
      starts.add(start);
      ends.add(end);
    }
  }

  var offset = 0;
  // Début et fin de l'espace en attente, `null` hors d'un espace.
  int? spaceStart;
  var spaceEnd = 0;
  for (final rune in name.runes) {
    final original = String.fromCharCode(rune);
    final start = offset;
    offset += original.length;
    if (_space.hasMatch(original)) {
      spaceStart ??= start;
      spaceEnd = offset;
      continue;
    }
    if (_isCombiningMark(rune)) {
      // L'accent suit la lettre qu'il modifie : on ne coupe pas entre eux.
      for (var i = ends.length - 1; i >= 0 && ends[i] == start; i--) {
        ends[i] = offset;
      }
      continue;
    }
    for (final lowerRune in original.toLowerCase().runes) {
      if (_isCombiningMark(lowerRune)) continue;
      final char = String.fromCharCode(lowerRune);
      // Espaces regroupés en un seul, retirés en début de nom.
      if (spaceStart != null && units.isNotEmpty) {
        add(' ', spaceStart, spaceEnd);
      }
      spaceStart = null;
      add(_folded[char] ?? char, start, offset);
    }
  }

  final index = units.toString().indexOf(needle);
  if (index < 0) return null;
  return (starts[index], ends[index + needle.length - 1]);
}
