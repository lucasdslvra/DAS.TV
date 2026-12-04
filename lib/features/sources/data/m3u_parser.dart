import 'dart:convert';

import '../domain/playlist_entry.dart';

final RegExp _attribute = RegExp(r'([\w-]+)="([^"]*)"');

/// Lit une playlist M3U (spec § Playlist M3U).
///
/// Fonction de haut niveau, sans état : elle s'exécute telle quelle dans
/// `Isolate.run`. Lit les attributs `tvg-id`, `tvg-name`, `tvg-logo`,
/// `group-title` et `catchup-days`, les lignes `#EXTGRP` et `#EXTVLCOPT`
/// (`http-user-agent`, `http-referrer`), et accepte le BOM UTF-8 et les fins
/// de ligne CRLF. Une ligne d'URL sans `#EXTINF` est ignorée.
///
/// Prototype de T07 : US01 ajoute les autres tolérances (guillemets
/// manquants…), l'en-tête `url-tvg` et le décompte des entrées ignorées.
List<PlaylistEntry> parseM3u(String content) {
  final entries = <PlaylistEntry>[];
  String? extinf;
  String? extgrp;
  String? userAgent;
  String? referer;

  for (var line in const LineSplitter().convert(content)) {
    line = line.trim();
    if (line.isEmpty) continue;
    if (line.codeUnitAt(0) == 0xFEFF) line = line.substring(1).trim();

    if (line.startsWith('#')) {
      if (line.startsWith('#EXTINF:')) {
        extinf = line;
        extgrp = null;
        userAgent = null;
        referer = null;
      } else if (line.startsWith('#EXTGRP:')) {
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
    entries.add(
      _entry(
        info,
        url: line,
        extgrp: extgrp,
        userAgent: userAgent,
        referer: referer,
      ),
    );
    extinf = null;
  }
  return entries;
}

PlaylistEntry _entry(
  String extinf, {
  required String url,
  String? extgrp,
  String? userAgent,
  String? referer,
}) {
  final comma = _titleComma(extinf);
  final head = comma < 0 ? extinf : extinf.substring(0, comma);
  final title = comma < 0 ? '' : extinf.substring(comma + 1).trim();
  final attributes = {
    for (final match in _attribute.allMatches(head))
      match.group(1)!.toLowerCase(): match.group(2)!.trim(),
  };
  String? attribute(String key) {
    final value = attributes[key];
    return value == null || value.isEmpty ? null : value;
  }

  return PlaylistEntry(
    // Jamais l'URL comme nom : elle peut contenir des identifiants.
    name: title.isNotEmpty ? title : (attribute('tvg-name') ?? ''),
    url: url,
    tvgId: attribute('tvg-id'),
    logo: attribute('tvg-logo'),
    group: attribute('group-title') ?? _nonEmpty(extgrp),
    catchupDays: int.tryParse(attribute('catchup-days') ?? ''),
    userAgent: _nonEmpty(userAgent),
    referer: _nonEmpty(referer),
  );
}

/// Position de la virgule qui sépare les attributs du titre : la première
/// hors guillemets.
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
  return -1;
}

String? _nonEmpty(String? value) =>
    value == null || value.isEmpty ? null : value;
