import 'package:xml/xml.dart';
import 'package:xml/xml_events.dart';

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

/// Lit [text] (XMLTV) élément par élément, sans charger le fichier entier
/// (spec § EPG, API événementielle de `xml`).
///
/// Un programme sans chaîne, sans titre ou aux horaires illisibles est
/// ignoré. Un fichier tronqué ou mal formé lève une [XmlException] après
/// les éléments déjà lus : à l'appelant de garder ce qui précède.
Stream<XmltvItem> parseXmltv(Stream<String> text) => text
    .toXmlEvents()
    .normalizeEvents()
    .selectSubtreeEvents(
      (event) => event.localName == 'channel' || event.localName == 'programme',
    )
    .toXmlNodes()
    .expand((nodes) => nodes)
    .where((node) => node is XmlElement)
    .map((node) => xmltvItemOf(node as XmlElement))
    .where((item) => item != null)
    .cast<XmltvItem>();

/// Élément `<channel>` ou `<programme>` lu ; `null` s'il est inutilisable.
XmltvItem? xmltvItemOf(XmlElement element) {
  switch (element.localName) {
    case 'channel':
      final id = _clean(element.getAttribute('id'));
      if (id == null) return null;
      return XmltvChannel(
        id: id,
        name: _childText(element, 'display-name'),
        logo: _clean(element.getElement('icon')?.getAttribute('src')),
      );
    case 'programme':
      final channel = _clean(element.getAttribute('channel'));
      final start = parseXmltvTime(element.getAttribute('start'));
      final stop = parseXmltvTime(element.getAttribute('stop'));
      final title = _childText(element, 'title');
      if (channel == null || start == null || title == null) return null;
      return XmltvProgramme(
        channelId: channel,
        start: start,
        // Sans fin annoncée : une heure, le temps que le suivant prenne le
        // relais à l'affichage (US04).
        stop: stop != null && stop.isAfter(start)
            ? stop
            : start.add(const Duration(hours: 1)),
        title: title,
        description: _childText(element, 'desc'),
        category: _childText(element, 'category'),
        image: _clean(element.getElement('icon')?.getAttribute('src')),
      );
  }
  return null;
}

final _time = RegExp(
  r'^(\d{4})(\d{2})(\d{2})(\d{2})?(\d{2})?(\d{2})?\s*(?:([+-])(\d{2}):?(\d{2}))?',
);

/// Horaire XMLTV `20261127203000 +0100` converti en UTC. Sans décalage,
/// l'heure est prise comme UTC (DTD XMLTV). `null` si illisible.
DateTime? parseXmltvTime(String? value) {
  final match = _time.firstMatch(value?.trim() ?? '');
  if (match == null) return null;
  int part(int group) => int.parse(match.group(group) ?? '0');
  final month = part(2);
  final day = part(3);
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  var time = DateTime.utc(part(1), month, day, part(4), part(5), part(6));
  final sign = match.group(7);
  if (sign != null) {
    final offset = Duration(hours: part(8), minutes: part(9));
    // 20:30 à +01:00 = 19:30 UTC.
    time = sign == '+' ? time.subtract(offset) : time.add(offset);
  }
  return time;
}

/// Texte du premier enfant [name], s'il n'est pas vide.
String? _childText(XmlElement element, String name) =>
    _clean(element.getElement(name)?.innerText);

String? _clean(String? value) {
  final text = value?.trim();
  return text == null || text.isEmpty ? null : text;
}
