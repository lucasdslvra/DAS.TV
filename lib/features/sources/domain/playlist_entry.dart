import 'm3u_classifier.dart';

/// Une entrée de playlist M3U telle que le parseur la lit (T07, US01).
///
/// [url] est l'URL de flux telle quelle : pour une playlist M3U elle peut
/// contenir des identifiants (ADR 0002) et ne doit jamais être journalisée.
final class PlaylistEntry {
  const PlaylistEntry({
    required this.name,
    required this.url,
    this.kind = PlaylistEntryKind.live,
    this.tvgId,
    this.logo,
    this.group,
    this.catchupDays,
    this.userAgent,
    this.referer,
    this.durationSeconds,
  });

  /// Nom affiché : texte après la virgule de `#EXTINF`, ou `tvg-name`, ou
  /// `tvg-id`. Vide si la playlist n'en donne aucun : l'import choisit alors
  /// « Chaîne N » (jamais l'URL, qui peut contenir des identifiants).
  final String name;
  final String url;

  /// Classement RG7 et RG8.
  final PlaylistEntryKind kind;
  final String? tvgId;
  final String? logo;

  /// `group-title`, ou à défaut `#EXTGRP`.
  final String? group;

  /// `catchup-days`.
  final int? catchupDays;

  /// En-têtes propres au flux (`#EXTVLCOPT:http-user-agent=` et
  /// `http-referrer=`).
  final String? userAgent;
  final String? referer;

  /// Durée de `#EXTINF:<durée>` quand elle est positive (films) ; `null`
  /// pour `-1` (direct) ou une valeur illisible.
  final int? durationSeconds;
}
