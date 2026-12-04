/// Une entrée de playlist M3U telle que le parseur la lit (T07, complétée
/// par US01).
///
/// [url] est l'URL de flux telle quelle : pour une playlist M3U elle peut
/// contenir des identifiants (ADR 0002) et ne doit jamais être journalisée.
final class PlaylistEntry {
  const PlaylistEntry({
    required this.name,
    required this.url,
    this.tvgId,
    this.logo,
    this.group,
    this.catchupDays,
    this.userAgent,
    this.referer,
  });

  /// Nom affiché : texte après la virgule de `#EXTINF`, ou `tvg-name`.
  final String name;
  final String url;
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
}
