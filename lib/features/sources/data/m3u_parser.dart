import 'dart:convert';

import '../domain/m3u_classifier.dart';
import '../domain/playlist_entry.dart';

/// Résultat de la lecture d'une playlist M3U.
final class M3uPlaylist {
  const M3uPlaylist({
    required this.isM3u,
    required this.entries,
    this.epgUrl,
    this.ignoredCount = 0,
  });

  /// Faux si le contenu ne ressemble pas à une playlist M3U : pas
  /// d'en-tête `#EXTM3U` en tête, ni de `#EXTINF` dans les
  /// [headerlessProbeLines] premières lignes non vides (page HTML, texte…).
  final bool isM3u;

  /// Entrées avec une URL, live et VOD, dans l'ordre de la playlist.
  final List<PlaylistEntry> entries;

  /// Première URL de `url-tvg` ou `x-tvg-url` dans l'en-tête `#EXTM3U`.
  final String? epgUrl;

  /// `#EXTINF` sans URL valide derrière : ignorées et comptées (spec §
  /// Playlist M3U).
  final int ignoredCount;
}

/// Lignes non vides examinées pour reconnaître une playlist sans en-tête
/// `#EXTM3U` (décision US01).
const int headerlessProbeLines = 20;

/// Attribut `clé="valeur"`, `clé='valeur'` ou `clé=valeur` : guillemets
/// manquants ou non fermés tolérés.
final RegExp _attribute = RegExp(
  r'''([A-Za-z][\w-]*)=(?:"([^"]*)"?|'([^']*)'?|([^\s"']+))''',
);

/// Lit une playlist M3U (spec § Playlist M3U).
///
/// Fonction de haut niveau, sans état : elle s'exécute telle quelle dans un
/// isolate. Lit l'en-tête `url-tvg` / `x-tvg-url`, les attributs `tvg-id`,
/// `tvg-name`, `tvg-logo`, `group-title`, `catchup-days`, les lignes
/// `#EXTGRP` et `#EXTVLCOPT` (`http-user-agent`, `http-referrer`), et classe
/// chaque entrée selon RG7 avec [vodGroupPrefixes].
///
/// Tolérances : BOM UTF-8, fins de ligne CRLF, guillemets manquants. Une
/// entrée sans URL valide (ligne qui ne contient pas `://`) est comptée dans
/// [M3uPlaylist.ignoredCount] ; une URL sans `#EXTINF` est ignorée.
M3uPlaylist parseM3u(
  String content, {
  List<String> vodGroupPrefixes = defaultVodGroupPrefixes,
}) {
  final entries = <PlaylistEntry>[];
  var ignored = 0;
  String? epgUrl;
  var sawHeader = false;
  var sawExtinf = false;
  var nonEmptyLines = 0;

  String? extinf;
  String? extgrp;
  String? userAgent;
  String? referer;

  for (var line in const LineSplitter().convert(content)) {
    line = line.trim();
    if (line.isEmpty) continue;
    if (line.codeUnitAt(0) == 0xFEFF) line = line.substring(1).trim();
    if (line.isEmpty) continue;
    nonEmptyLines++;

    if (line.startsWith('#')) {
      final upper = line.length >= 8
          ? line.substring(0, 8).toUpperCase()
          : line.toUpperCase();
      if (upper.startsWith('#EXTM3U')) {
        if (nonEmptyLines == 1) sawHeader = true;
        epgUrl ??= _headerEpgUrl(line);
      } else if (upper.startsWith('#EXTINF:')) {
        if (extinf != null) ignored++;
        if (nonEmptyLines <= headerlessProbeLines) sawExtinf = true;
        extinf = line;
        extgrp = null;
        userAgent = null;
        referer = null;
      } else if (upper.startsWith('#EXTGRP:')) {
        extgrp = line.substring(8).trim();
      } else if (line.startsWith('#EXTVLCOPT:')) {
        final option = line.substring(11).trim();
        if (option.startsWith('http-user-agent=')) {
          userAgent = option.substring(16).trim();
        } else if (option.startsWith('http-referrer=')) {
          referer = option.substring(14).trim();
        } else if (option.startsWith('http-referer=')) {
          referer = option.substring(13).trim();
        }
      }
      continue;
    }

    final info = extinf;
    if (info == null) continue;
    extinf = null;
    if (!line.contains('://')) {
      ignored++;
      continue;
    }
    entries.add(
      _entry(
        info,
        url: line,
        extgrp: extgrp,
        userAgent: userAgent,
        referer: referer,
        vodGroupPrefixes: vodGroupPrefixes,
      ),
    );
  }
  if (extinf != null) ignored++;

  return M3uPlaylist(
    isM3u: sawHeader || sawExtinf,
    entries: entries,
    epgUrl: epgUrl,
    ignoredCount: ignored,
  );
}

PlaylistEntry _entry(
  String extinf, {
  required String url,
  required List<String> vodGroupPrefixes,
  String? extgrp,
  String? userAgent,
  String? referer,
}) {
  final comma = _titleComma(extinf);
  final head = comma < 0 ? extinf : extinf.substring(0, comma);
  final title = comma < 0 ? '' : extinf.substring(comma + 1).trim();
  final attributes = _attributes(head);
  String? attribute(String key) => _nonEmpty(attributes[key]);

  final tvgId = attribute('tvg-id');
  final group = attribute('group-title') ?? _nonEmpty(extgrp);
  // Jamais l'URL comme nom : elle peut contenir des identifiants.
  final name = title.isNotEmpty
      ? title
      : (attribute('tvg-name') ?? tvgId ?? '');
  return PlaylistEntry(
    name: name,
    url: url,
    kind: classifyM3uEntry(
      url: url,
      group: group,
      name: name,
      vodGroupPrefixes: vodGroupPrefixes,
    ),
    durationSeconds: _duration(head),
    tvgId: tvgId,
    logo: attribute('tvg-logo'),
    group: group,
    catchupDays: int.tryParse(attribute('catchup-days') ?? ''),
    userAgent: _nonEmpty(userAgent),
    referer: _nonEmpty(referer),
  );
}

/// Durée de `#EXTINF:<durée> …` si elle est positive.
int? _duration(String head) {
  final match = _extinfDuration.firstMatch(head);
  final value = match == null ? null : double.tryParse(match.group(1)!);
  if (value == null || value <= 0) return null;
  return value.round();
}

final RegExp _extinfDuration = RegExp(
  r'^#EXTINF:\s*(-?[\d.]+)',
  caseSensitive: false,
);

Map<String, String> _attributes(String text) => {
  for (final match in _attribute.allMatches(text))
    match.group(1)!.toLowerCase():
        (match.group(2) ?? match.group(3) ?? match.group(4)!).trim(),
};

/// `url-tvg` ou `x-tvg-url` de l'en-tête ; la première URL si la valeur en
/// liste plusieurs, séparées par des virgules.
String? _headerEpgUrl(String header) {
  final attributes = _attributes(header);
  final value =
      _nonEmpty(attributes['url-tvg']) ?? _nonEmpty(attributes['x-tvg-url']);
  if (value == null) return null;
  return _nonEmpty(value.split(',').first.trim());
}

/// Position de la virgule qui sépare les attributs du titre : la première
/// hors guillemets. Si un guillemet n'est jamais refermé, la dernière
/// virgule de la ligne.
int _titleComma(String extinf) {
  var quoted = false;
  for (var i = 0; i < extinf.length; i++) {
    final unit = extinf.codeUnitAt(i);
    if (unit == 0x22) {
      quoted = !quoted;
    } else if (unit == 0x2C && !quoted) {
      return i;
    }
  }
  return quoted ? extinf.lastIndexOf(',') : -1;
}

String? _nonEmpty(String? value) =>
    value == null || value.isEmpty ? null : value;
