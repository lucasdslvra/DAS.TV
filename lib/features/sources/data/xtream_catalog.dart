import 'dart:convert';
import 'dart:typed_data';

import '../domain/playlist_entry.dart';
import 'm3u_parser.dart';

/// Chaînes live d'un compte Xtream (US05), lues dans les réponses JSON de
/// `get_live_streams` et `get_live_categories`, sous la forme d'une playlist
/// prête pour `preparePlaylist` (même dédoublonnage, mêmes noms par défaut).
///
/// Chaque URL de flux est stockée **sans identifiants** :
/// `/live/{stream_id}.{extension}` (ADR 0002), reconstruite à la lecture.
/// `epg_channel_id` devient `tvg_id`, `stream_icon` le logo, le nom de la
/// catégorie le groupe et `tv_archive_duration` les jours de catch-up.
///
/// Renvoie `null` si [streams] n'est pas une liste JSON (serveur qui ne
/// répond pas comme Xtream Codes). Une entrée sans `stream_id` est ignorée
/// et comptée.
M3uPlaylist? prepareXtreamCatalog({
  required Uint8List streams,
  required Uint8List categories,
  required String extension,
}) {
  final Object? decoded;
  try {
    decoded = jsonDecode(utf8.decode(streams, allowMalformed: true));
  } on FormatException {
    return null;
  }
  if (decoded is! List) return null;
  final groups = parseXtreamCategories(categories);
  final entries = <PlaylistEntry>[];
  var ignored = 0;
  for (final item in decoded) {
    if (item is! Map) {
      ignored++;
      continue;
    }
    final id = _id(item['stream_id']);
    // Toujours numérique chez Xtream : rien d'autre n'entre dans le chemin.
    if (id == null || !_digits.hasMatch(id)) {
      ignored++;
      continue;
    }
    final archive = _int(item['tv_archive']) == 1
        ? _int(item['tv_archive_duration'])
        : null;
    entries.add(
      PlaylistEntry(
        name: _text(item['name']) ?? '',
        url: '/live/$id.$extension',
        tvgId: _text(item['epg_channel_id']),
        logo: _text(item['stream_icon']),
        group: groups[_id(item['category_id'])],
        catchupDays: archive != null && archive > 0 ? archive : null,
      ),
    );
  }
  return M3uPlaylist(isM3u: true, entries: entries, ignoredCount: ignored);
}

/// `category_id` → `category_name` ; vide si la réponse est illisible.
Map<String, String> parseXtreamCategories(Uint8List bytes) {
  final Object? decoded;
  try {
    decoded = jsonDecode(utf8.decode(bytes, allowMalformed: true));
  } on FormatException {
    return const {};
  }
  if (decoded is! List) return const {};
  final groups = <String, String>{};
  for (final item in decoded) {
    if (item is! Map) continue;
    final id = _id(item['category_id']);
    final name = _text(item['category_name']);
    if (id != null && name != null) groups[id] = name;
  }
  return groups;
}

final _digits = RegExp(r'^\d+$');

/// Identifiant écrit en nombre ou en texte par le serveur.
String? _id(Object? value) => switch (value) {
  int() => '$value',
  num() when value == value.truncate() => '${value.toInt()}',
  String() when value.trim().isNotEmpty => value.trim(),
  _ => null,
};

int? _int(Object? value) => switch (value) {
  int() => value,
  num() => value.toInt(),
  String() => int.tryParse(value.trim()),
  _ => null,
};

String? _text(Object? value) {
  if (value is! String) return null;
  final text = value.trim();
  return text.isEmpty ? null : text;
}
