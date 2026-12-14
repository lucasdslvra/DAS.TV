import '../../../core/utils/name_normalizer.dart';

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
    this.sourceName,
    this.guideId,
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

  /// Nom de la source, affiché quand plusieurs sources sont actives
  /// (recherche globale, US16) ; `null` s'il n'est pas connu.
  final String? sourceName;

  /// Chaîne du guide rapprochée (RG3, US04) ; `null` : aucun programme.
  /// Identifiant interne, recalculé à chaque import : jamais mémorisé.
  final int? guideId;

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

/// Nombre de caractères à partir duquel la recherche filtre (US03).
const int minSearchLength = 2;

/// Recherche sur le nom, dans toutes les chaînes des sources actives quel
/// que soit le groupe (décision US03), dans l'ordre des playlists.
///
/// La comparaison ignore la casse et les accents. Une recherche de moins de
/// [minSearchLength] caractères utiles ne renvoie rien : l'écran garde alors
/// la liste du groupe choisi.
final class SearchChannels extends ChannelFilter {
  const SearchChannels(this.query);

  /// Texte saisi, tel quel.
  final String query;

  /// Au moins [minSearchLength] caractères, sans tenir compte des espaces
  /// de bord : en dessous, la recherche ne filtre pas.
  bool get isActive => normalizeName(query).length >= minSearchLength;

  @override
  bool operator ==(Object other) =>
      other is SearchChannels && other.query == query;

  @override
  int get hashCode => Object.hash(SearchChannels, query);
}

/// Chaînes favorites des sources actives, de la plus anciennement ajoutée à
/// la plus récente (décision US03). Un favori dont la chaîne a disparu est
/// masqué, pas supprimé.
final class FavoriteChannels extends ChannelFilter {
  const FavoriteChannels();

  @override
  bool operator ==(Object other) => other is FavoriteChannels;

  @override
  int get hashCode => (FavoriteChannels).hashCode;
}

/// Groupe de chaînes et son nombre de chaînes dans les sources actives ;
/// [group] `null` = « Sans groupe » (Direct TV, T10).
final class ChannelGroupCount {
  const ChannelGroupCount(this.group, this.count);

  final String? group;
  final int count;

  @override
  bool operator ==(Object other) =>
      other is ChannelGroupCount &&
      other.group == group &&
      other.count == count;

  @override
  int get hashCode => Object.hash(group, count);

  @override
  String toString() => 'ChannelGroupCount($group, $count)';
}
