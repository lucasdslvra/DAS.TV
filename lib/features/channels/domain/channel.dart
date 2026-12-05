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
  });

  final int sourceId;
  final String streamUrl;
  final String name;

  /// Rang dans la playlist de sa source, à partir de 0.
  final int position;

  /// `group-title` ; `null` pour « Sans groupe ».
  final String? group;

  /// URL du logo (`tvg-logo`).
  final String? logo;
  final String? tvgId;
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
