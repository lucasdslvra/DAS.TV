/// Élément utile d'un fichier XMLTV.
sealed class XmltvItem {
  const XmltvItem();
}

/// `<channel id="…">` : nom (`display-name`) et logo (`icon src`).
final class XmltvChannel extends XmltvItem {
  const XmltvChannel({required this.id, this.name, this.logo});

  final String id;
  final String? name;
  final String? logo;
}

/// `<programme channel="…" start="…" stop="…">`, horaires en UTC.
final class XmltvProgramme extends XmltvItem {
  const XmltvProgramme({
    required this.channelId,
    required this.start,
    required this.stop,
    required this.title,
    this.description,
    this.category,
    this.image,
  });

  final String channelId;
  final DateTime start;
  final DateTime stop;
  final String title;
  final String? description;
  final String? category;
  final String? image;
}

/// Fichier XMLTV tronqué ou qui n'en est pas un. Levée à la fin du texte,
/// après les éléments complets déjà rendus.
final class XmltvFormatException implements Exception {
  const XmltvFormatException(this.message);

  final String message;

  @override
  String toString() => 'XmltvFormatException: $message';
}

/// Dit si un programme mérite d'être lu, d'après sa chaîne et ses horaires
/// en UTC (fin déjà complétée d'une heure si absente). Un programme refusé
/// est sauté sans analyser son contenu.
typedef XmltvProgrammeFilter = bool Function(
  String channelId,
  DateTime start,
  DateTime stop,
);

/// Lit [text] (XMLTV) élément par élément, sans charger le fichier entier.
///
/// [keepProgramme] écarte les programmes inutiles avant d'analyser leur
/// contenu (ADR 0034). Un programme sans chaîne, sans titre ou aux horaires
/// illisibles est ignoré. Un fichier tronqué ou mal formé lève une
/// [XmltvFormatException] après les éléments déjà lus : à l'appelant de
/// garder ce qui précède.
Stream<XmltvItem> parseXmltv(
  Stream<String> text, {
  XmltvProgrammeFilter? keepProgramme,
}) async* {
  final scanner = XmltvScanner(keepProgramme: keepProgramme);
  await for (final chunk in text) {
    for (final item in scanner.add(chunk)) {
      yield item;
    }
  }
  scanner.close();
}

/// Lecteur XMLTV par morceaux, écrit à la main pour la vitesse (ADR 0034).
///
/// Seuls `<channel>` et `<programme>` comptent, à toute profondeur ; les
/// autres balises sont traversées. Un programme que [keepProgramme] refuse
/// est sauté d'un bond jusqu'à `</programme>`, sans lire son contenu : la
/// plupart des programmes d'un gros guide appartiennent à des chaînes
/// absentes de la playlist.
///
/// [add] rend un itérable paresseux : le filtre d'un programme est consulté
/// au moment où l'itération l'atteint, donc après le traitement des
/// éléments qui le précèdent (une chaîne retenue juste avant compte). Le
/// parcourir entièrement avant l'appel suivant.
final class XmltvScanner {
  XmltvScanner({this.keepProgramme});

  final XmltvProgrammeFilter? keepProgramme;

  String _buffer = '';
  int _pos = 0;
  bool _rootOpened = false;
  bool _rootClosed = false;
  int _elements = 0;

  /// `<channel>` et `<programme>` complets rencontrés, sautés compris.
  int get elements => _elements;

  /// Ajoute [chunk] au texte lu et rend les éléments désormais complets.
  Iterable<XmltvItem> add(String chunk) {
    _buffer = _pos >= _buffer.length
        ? chunk
        : '${_buffer.substring(_pos)}$chunk';
    _pos = 0;
    return _drain();
  }

  /// Fin du texte : lève [XmltvFormatException] si un élément reste
  /// incomplet ou si la racine `<tv>` manque ou n'est pas refermée.
  void close() {
    final rest = _buffer.substring(_pos).trim();
    _buffer = '';
    _pos = 0;
    if (rest.isNotEmpty) {
      throw const XmltvFormatException('élément incomplet');
    }
    if (!_rootOpened) throw const XmltvFormatException('racine <tv> absente');
    if (!_rootClosed) {
      throw const XmltvFormatException('racine <tv> non refermée');
    }
  }

  Iterable<XmltvItem> _drain() sync* {
    final s = _buffer;
    while (true) {
      final lt = s.indexOf('<', _pos);
      if (lt < 0) {
        // Texte entre les éléments (blancs) : sans intérêt.
        _pos = s.length;
        return;
      }
      _pos = lt;
      if (lt + 1 >= s.length) return;
      final next = s.codeUnitAt(lt + 1);
      if (next == _question) {
        final end = s.indexOf('?>', lt + 2);
        if (end < 0) return;
        _pos = end + 2;
        continue;
      }
      if (next == _bang) {
        final end = _declarationEnd(s, lt);
        if (end < 0) return;
        _pos = end;
        continue;
      }
      if (next == _slash) {
        final end = s.indexOf('>', lt);
        if (end < 0) return;
        if (_localName(s, lt + 2) == 'tv') _rootClosed = true;
        _pos = end + 1;
        continue;
      }
      final tagEnd = _startTagEnd(s, lt);
      if (tagEnd < 0) return;
      final nameEnd = _nameEnd(s, lt + 1);
      final qualified = s.substring(lt + 1, nameEnd);
      final name = _stripPrefix(qualified);
      final isChannel = name == 'channel';
      if (!isChannel && name != 'programme') {
        if (name == 'tv') _rootOpened = true;
        _pos = tagEnd + 1;
        continue;
      }
      final selfClosing = s.codeUnitAt(tagEnd - 1) == _slash;
      final attributes = _attributes(
        s,
        nameEnd,
        selfClosing ? tagEnd - 1 : tagEnd,
      );
      final int bodyStart = tagEnd + 1;
      final int bodyEnd;
      final int after;
      if (selfClosing) {
        bodyEnd = bodyStart;
        after = bodyStart;
      } else {
        final close = _closingTag(s, qualified, bodyStart);
        if (close == null) return;
        bodyEnd = close.start;
        after = close.end;
      }
      _pos = after;
      _elements++;
      final item = isChannel
          ? _channel(s, attributes, bodyStart, bodyEnd)
          : _programme(s, attributes, bodyStart, bodyEnd);
      if (item != null) yield item;
    }
  }

  XmltvChannel? _channel(
    String s,
    Map<String, String> attributes,
    int start,
    int end,
  ) {
    final id = _clean(attributes['id']);
    if (id == null) return null;
    final children = _Children(s, start, end, const {'display-name', 'icon'});
    return XmltvChannel(
      id: id,
      name: children.text('display-name'),
      logo: children.attribute('icon', 'src'),
    );
  }

  XmltvProgramme? _programme(
    String s,
    Map<String, String> attributes,
    int start,
    int end,
  ) {
    final channel = _clean(attributes['channel']);
    final begin = parseXmltvTime(attributes['start']);
    if (channel == null || begin == null) return null;
    final announced = parseXmltvTime(attributes['stop']);
    // Sans fin annoncée : une heure, le temps que le suivant prenne le
    // relais à l'affichage (US04).
    final stop = announced != null && announced.isAfter(begin)
        ? announced
        : begin.add(const Duration(hours: 1));
    if (keepProgramme != null && !keepProgramme!(channel, begin, stop)) {
      return null;
    }
    final children = _Children(s, start, end, const {
      'title',
      'desc',
      'category',
      'icon',
    });
    final title = children.text('title');
    if (title == null) return null;
    return XmltvProgramme(
      channelId: channel,
      start: begin,
      stop: stop,
      title: title,
      description: children.text('desc'),
      category: children.text('category'),
      image: children.attribute('icon', 'src'),
    );
  }
}

/// Premiers enfants directs d'un élément, parmi [wanted] : balise ouvrante
/// et contenu, lus à la demande.
final class _Children {
  _Children(this._s, int start, int end, Set<String> wanted) {
    var depth = 0;
    String? current;
    var currentTag = 0;
    var currentTagEnd = 0;
    var contentStart = 0;
    var p = start;
    while (p < end) {
      final lt = _s.indexOf('<', p);
      if (lt < 0 || lt >= end) break;
      final next = lt + 1 < end ? _s.codeUnitAt(lt + 1) : 0;
      if (next == _bang || next == _question) {
        final close = next == _bang
            ? _declarationEnd(_s, lt)
            : _s.indexOf('?>', lt) + 2;
        if (close <= lt) break;
        p = close;
        continue;
      }
      final gt = next == _slash ? _s.indexOf('>', lt) : _startTagEnd(_s, lt);
      if (gt < 0 || gt >= end) break;
      if (next == _slash) {
        depth--;
        if (depth == 0 && current != null) {
          _found[current] ??= (
            tag: currentTag,
            tagEnd: currentTagEnd,
            content: contentStart,
            contentEnd: lt,
          );
          current = null;
        }
      } else {
        final selfClosing = _s.codeUnitAt(gt - 1) == _slash;
        if (depth == 0) {
          final nameEnd = _nameEnd(_s, lt + 1);
          final name = _stripPrefix(_s.substring(lt + 1, nameEnd));
          final keep = wanted.contains(name) && !_found.containsKey(name);
          if (selfClosing) {
            if (keep) {
              _found[name] = (
                tag: nameEnd,
                tagEnd: gt - 1,
                content: gt + 1,
                contentEnd: gt + 1,
              );
            }
          } else {
            current = keep ? name : null;
            currentTag = nameEnd;
            currentTagEnd = gt;
            contentStart = gt + 1;
          }
        }
        if (!selfClosing) depth++;
      }
      p = gt + 1;
    }
  }

  final String _s;
  final _found =
      <String, ({int tag, int tagEnd, int content, int contentEnd})>{};

  /// Texte du premier enfant [name], s'il n'est pas vide.
  String? text(String name) {
    final child = _found[name];
    if (child == null) return null;
    return _clean(_innerText(_s, child.content, child.contentEnd));
  }

  /// Attribut [attribute] du premier enfant [name], s'il n'est pas vide.
  String? attribute(String name, String attribute) {
    final child = _found[name];
    if (child == null) return null;
    return _clean(_attributes(_s, child.tag, child.tagEnd)[attribute]);
  }
}

const int _bang = 0x21; // !
const int _quote = 0x22; // "
const int _amp = 0x26; // &
const int _apostrophe = 0x27; // '
const int _slash = 0x2F; // /
const int _equals = 0x3D; // =
const int _gt = 0x3E; // >
const int _question = 0x3F; // ?

bool _isSpace(int c) => c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0D;

/// Fin (exclue) d'une déclaration `<!…>` commençant en [lt] : commentaire,
/// CDATA ou DOCTYPE avec ou sans sous-ensemble interne ; -1 si incomplète.
int _declarationEnd(String s, int lt) {
  if (s.startsWith('<!--', lt)) {
    final end = s.indexOf('-->', lt + 4);
    return end < 0 ? -1 : end + 3;
  }
  if (s.startsWith('<![CDATA[', lt)) {
    final end = s.indexOf(']]>', lt + 9);
    return end < 0 ? -1 : end + 3;
  }
  final gt = s.indexOf('>', lt);
  if (gt < 0) return -1;
  final bracket = s.indexOf('[', lt);
  if (bracket < 0 || bracket > gt) return gt + 1;
  final close = s.indexOf(']', bracket);
  if (close < 0) return -1;
  final end = s.indexOf('>', close);
  return end < 0 ? -1 : end + 1;
}

/// Position du `>` qui ferme la balise ouvrante commençant en [lt], hors
/// valeurs d'attributs ; -1 si elle n'est pas encore complète.
int _startTagEnd(String s, int lt) {
  var quote = 0;
  for (var i = lt + 1; i < s.length; i++) {
    final c = s.codeUnitAt(i);
    if (quote != 0) {
      if (c == quote) quote = 0;
    } else if (c == _quote || c == _apostrophe) {
      quote = c;
    } else if (c == _gt) {
      return i;
    }
  }
  return -1;
}

/// Fin du nom de balise qui commence en [start].
int _nameEnd(String s, int start) {
  var i = start;
  while (i < s.length) {
    final c = s.codeUnitAt(i);
    if (_isSpace(c) || c == _slash || c == _gt) break;
    i++;
  }
  return i;
}

String _localName(String s, int start) =>
    _stripPrefix(s.substring(start, _nameEnd(s, start)));

String _stripPrefix(String name) {
  final colon = name.indexOf(':');
  return colon < 0 ? name : name.substring(colon + 1);
}

/// Balise fermante `</[qualified]>` après [from] ; `null` si elle n'est
/// pas encore lue.
({int start, int end})? _closingTag(String s, String qualified, int from) {
  final needle = '</$qualified';
  var at = from;
  while (true) {
    final start = s.indexOf(needle, at);
    if (start < 0) return null;
    var i = start + needle.length;
    while (i < s.length && _isSpace(s.codeUnitAt(i))) {
      i++;
    }
    if (i >= s.length) return null;
    if (s.codeUnitAt(i) == _gt) return (start: start, end: i + 1);
    at = start + needle.length;
  }
}

/// Attributs entre [start] et [end] (intérieur d'une balise ouvrante, nom
/// exclu), valeurs décodées.
Map<String, String> _attributes(String s, int start, int end) {
  final attributes = <String, String>{};
  var i = start;
  while (i < end) {
    while (i < end && _isSpace(s.codeUnitAt(i))) {
      i++;
    }
    final nameStart = i;
    while (i < end) {
      final c = s.codeUnitAt(i);
      if (c == _equals || _isSpace(c)) break;
      i++;
    }
    if (i == nameStart) {
      i++;
      continue;
    }
    final name = _stripPrefix(s.substring(nameStart, i));
    while (i < end && _isSpace(s.codeUnitAt(i))) {
      i++;
    }
    if (i >= end || s.codeUnitAt(i) != _equals) continue;
    i++;
    while (i < end && _isSpace(s.codeUnitAt(i))) {
      i++;
    }
    if (i >= end) break;
    final quote = s.codeUnitAt(i);
    if (quote != _quote && quote != _apostrophe) continue;
    final close = s.indexOf(String.fromCharCode(quote), i + 1);
    if (close < 0 || close >= end) break;
    attributes[name] = _decode(s.substring(i + 1, close));
    i = close + 1;
  }
  return attributes;
}

/// Texte entre [start] et [end] : balises internes retirées, commentaires
/// ignorés, CDATA tel quel, entités décodées.
String _innerText(String s, int start, int end) {
  final lt = s.indexOf('<', start);
  if (lt < 0 || lt >= end) return _decode(s.substring(start, end));
  final out = StringBuffer();
  var p = start;
  while (p < end) {
    final next = s.indexOf('<', p);
    if (next < 0 || next >= end) {
      out.write(_decode(s.substring(p, end)));
      break;
    }
    out.write(_decode(s.substring(p, next)));
    if (s.startsWith('<![CDATA[', next)) {
      final close = s.indexOf(']]>', next + 9);
      if (close < 0 || close > end) break;
      out.write(s.substring(next + 9, close));
      p = close + 3;
    } else if (s.startsWith('<!--', next)) {
      final close = s.indexOf('-->', next + 4);
      if (close < 0 || close > end) break;
      p = close + 3;
    } else {
      final close = s.indexOf('>', next);
      if (close < 0 || close > end) break;
      p = close + 1;
    }
  }
  return out.toString();
}

const _namedEntities = {
  'amp': '&',
  'lt': '<',
  'gt': '>',
  'quot': '"',
  'apos': "'",
};

/// Entités XML décodées ; une entité inconnue reste telle quelle.
String _decode(String text) {
  if (!text.contains('&')) return text;
  final out = StringBuffer();
  var p = 0;
  while (p < text.length) {
    final amp = text.indexOf('&', p);
    if (amp < 0) {
      out.write(text.substring(p));
      break;
    }
    out.write(text.substring(p, amp));
    final semicolon = text.indexOf(';', amp + 1);
    if (semicolon < 0 || semicolon - amp > 12) {
      out.writeCharCode(_amp);
      p = amp + 1;
      continue;
    }
    final entity = text.substring(amp + 1, semicolon);
    String? value;
    if (entity.startsWith('#x') || entity.startsWith('#X')) {
      final code = int.tryParse(entity.substring(2), radix: 16);
      if (code != null && code <= 0x10FFFF) value = String.fromCharCode(code);
    } else if (entity.startsWith('#')) {
      final code = int.tryParse(entity.substring(1));
      if (code != null && code <= 0x10FFFF) value = String.fromCharCode(code);
    } else {
      value = _namedEntities[entity];
    }
    if (value == null) {
      out.write(text.substring(amp, semicolon + 1));
    } else {
      out.write(value);
    }
    p = semicolon + 1;
  }
  return out.toString();
}

/// Horaire XMLTV `20261127203000 +0100` converti en UTC. Sans décalage,
/// l'heure est prise comme UTC (DTD XMLTV). `null` si illisible.
///
/// Lu à la main, sans expression régulière : appelé deux fois par
/// programme, y compris pour ceux que le filtre écarte.
DateTime? parseXmltvTime(String? value) {
  if (value == null) return null;
  var i = 0;
  final n = value.length;
  while (i < n && _isSpace(value.codeUnitAt(i))) {
    i++;
  }
  int? digits(int count) {
    if (i + count > n) return null;
    var result = 0;
    for (var k = 0; k < count; k++) {
      final d = value.codeUnitAt(i + k) - 0x30;
      if (d < 0 || d > 9) return null;
      result = result * 10 + d;
    }
    i += count;
    return result;
  }

  final year = digits(4);
  final month = digits(2);
  final day = digits(2);
  if (year == null || month == null || day == null) return null;
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  final hour = digits(2) ?? 0;
  final minute = digits(2) ?? 0;
  final second = digits(2) ?? 0;
  final time = DateTime.utc(year, month, day, hour, minute, second);
  // Fraction de seconde éventuelle, puis blancs avant le décalage.
  while (i < n && !_isSign(value.codeUnitAt(i))) {
    final c = value.codeUnitAt(i);
    if (!_isSpace(c) && c != 0x2E && (c < 0x30 || c > 0x39)) return time;
    i++;
  }
  if (i >= n) return time;
  final sign = value.codeUnitAt(i);
  i++;
  final offsetHours = digits(2);
  if (offsetHours == null) return time;
  if (i < n && value.codeUnitAt(i) == 0x3A) i++;
  final offsetMinutes = digits(2);
  if (offsetMinutes == null) return time;
  final offset = Duration(hours: offsetHours, minutes: offsetMinutes);
  // 20:30 à +01:00 = 19:30 UTC.
  return sign == 0x2B ? time.subtract(offset) : time.add(offset);
}

bool _isSign(int c) => c == 0x2B || c == 0x2D;

String? _clean(String? value) {
  final text = value?.trim();
  return text == null || text.isEmpty ? null : text;
}
