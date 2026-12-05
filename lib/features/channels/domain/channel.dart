/// Clé stable d'une chaîne : source + URL de flux (RG2). Favoris, historique
/// et progression pointent vers elle, jamais vers l'id interne.
///
/// [streamUrl] peut contenir des identifiants (ADR 0002) : [toString] ne
/// l'affiche pas.
final class ChannelKey {
  const ChannelKey(this.sourceId, this.streamUrl);

  final int sourceId;
  final String streamUrl;

  @override
  bool operator ==(Object other) =>
      other is ChannelKey &&
      other.sourceId == sourceId &&
      other.streamUrl == streamUrl;

  @override
  int get hashCode => Object.hash(sourceId, streamUrl);

  @override
  String toString() => 'ChannelKey($sourceId, …)';
}

/// Chaîne live, identifiée par sa source et son URL de flux (RG2).
///
/// [streamUrl] peut contenir des identifiants (ADR 0002) : jamais dans un
/// journal ni à l'écran.
final class Channel {
  const Channel({
    required this.sourceId,
    required this.streamUrl,
    required this.name,
    required this.position,
    this.group,
    this.logo,
    this.tvgId,
    this.userAgent,
    this.referer,
  });

  final int sourceId;
  final String streamUrl;
  final String name;

  ChannelKey get key => ChannelKey(sourceId, streamUrl);

  /// Rang dans la playlist de sa source, à partir de 0.
  final int position;

  /// `group-title` ; `null` pour « Sans groupe ».
  final String? group;

  /// URL du logo (`tvg-logo`).
  final String? logo;
  final String? tvgId;

  /// En-tête `User-Agent` de la chaîne (`#EXTVLCOPT`), à défaut celui de sa
  /// source ; `null` : réglage par défaut.
  final String? userAgent;

  /// En-tête `Referer` de la chaîne, à défaut celui de sa source.
  final String? referer;

  @override
  String toString() => 'Channel($sourceId, $name)';
}

/// Filtre de la liste des chaînes.
sealed class ChannelFilter {
  const ChannelFilter();
}

/// Toutes les chaînes des sources actives, dans l'ordre des playlists.
final class AllChannels extends ChannelFilter {
  const AllChannels();

  @override
  bool operator ==(Object other) => other is AllChannels;

  @override
  int get hashCode => (AllChannels).hashCode;
}

/// Chaînes d'un groupe ; [group] `null` = « Sans groupe ».
final class GroupChannels extends ChannelFilter {
  const GroupChannels(this.group);

  final String? group;

  @override
  bool operator ==(Object other) =>
      other is GroupChannels && other.group == group;

  @override
  int get hashCode => Object.hash(GroupChannels, group);
}
