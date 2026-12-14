import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/network/source_headers.dart';
import '../../../core/utils/name_normalizer.dart';
import '../domain/channel.dart';
import '../domain/channel_repository.dart';

/// Chaînes dans drift, limitées aux sources actives.
final class DriftChannelRepository implements ChannelRepository {
  DriftChannelRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<String?>> watchGroups() => _db
      .customSelect(
        'SELECT c.groupe AS groupe FROM channels c '
        'INNER JOIN sources s ON s.id = c.source_id '
        'WHERE s.active = 1 '
        'GROUP BY c.groupe '
        'ORDER BY c.groupe IS NULL, MIN(c.source_id), MIN(c.position)',
        readsFrom: {_db.channels, _db.sources},
      )
      .map((row) => row.readNullable<String>('groupe'))
      .watch();

  @override
  Stream<List<ChannelGroupCount>> watchGroupCounts() => _db
      .customSelect(
        'SELECT c.groupe AS groupe, COUNT(*) AS nombre FROM channels c '
        'INNER JOIN sources s ON s.id = c.source_id '
        'WHERE s.active = 1 '
        'GROUP BY c.groupe '
        'ORDER BY c.groupe IS NULL, MIN(c.source_id), MIN(c.position)',
        readsFrom: {_db.channels, _db.sources},
      )
      .map(
        (row) => ChannelGroupCount(
          row.readNullable<String>('groupe'),
          row.read<int>('nombre'),
        ),
      )
      .watch();

  @override
  Stream<List<Channel>> watchChannels(ChannelFilter filter) {
    final channels = _db.channels;
    final sources = _db.sources;
    final favorites = _db.favorites;
    final query = _db.select(channels).join([
      innerJoin(sources, sources.id.equalsExp(channels.sourceId)),
      // Favoris : jointure interne, un favori sans chaîne reste masqué.
      if (filter is FavoriteChannels)
        innerJoin(
          favorites,
          favorites.sourceId.equalsExp(channels.sourceId) &
              favorites.streamUrl.equalsExp(channels.streamUrl),
          useColumns: false,
        ),
    ])..where(sources.active.equals(true));
    final playlistOrder = [
      OrderingTerm.asc(channels.sourceId),
      OrderingTerm.asc(channels.position),
    ];
    switch (filter) {
      case AllChannels():
        query.orderBy(playlistOrder);
      case GroupChannels(:final group):
        query
          ..where(
            group == null
                ? channels.groupe.isNull()
                : channels.groupe.equals(group),
          )
          ..orderBy(playlistOrder);
      case SearchChannels(isActive: false):
        return Stream.value(const []);
      case SearchChannels(query: final text):
        query
          ..where(
            channels.nomNormalise.like(
              '%${_escapeLike(normalizeName(text))}%',
              escapeChar: _likeEscape,
            ),
          )
          ..orderBy(playlistOrder);
      case FavoriteChannels():
        query.orderBy([OrderingTerm.asc(favorites.ajouteLe), ...playlistOrder]);
    }
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          channelFromRows(row.readTable(channels), row.readTable(sources)),
      ],
    );
  }

  static const _likeEscape = r'\';

  /// Protège les jokers de `LIKE` : « 50% » cherche « 50% », pas « 50 ».
  static String _escapeLike(String text) => text.replaceAllMapped(
    RegExp(r'[\\%_]'),
    (match) => '$_likeEscape${match[0]}',
  );

  @override
  Stream<int> watchCount() {
    final count = _db.channels.id.count();
    final query =
        _db.selectOnly(_db.channels).join([
            innerJoin(
              _db.sources,
              _db.sources.id.equalsExp(_db.channels.sourceId),
              useColumns: false,
            ),
          ])
          ..addColumns([count])
          ..where(_db.sources.active.equals(true));
    return query.watchSingle().map((row) => row.read(count) ?? 0);
  }
}

/// Chaîne d'une ligne de `channels` et de sa source.
///
/// En-têtes de la chaîne (`#EXTVLCOPT`), à défaut ceux de la source
/// (décision US02) ; le réglage par défaut s'applique à la lecture.
Channel channelFromRows(ChannelRow row, SourceRow source) {
  final headers = SourceHeaders(
    userAgent: source.userAgent,
    referer: source.referer,
  ).overriddenBy(SourceHeaders(userAgent: row.userAgent, referer: row.referer));
  return Channel(
    sourceId: row.sourceId,
    streamUrl: row.streamUrl,
    name: row.nom,
    position: row.position,
    group: row.groupe,
    logo: row.logo,
    tvgId: row.tvgId,
    userAgent: headers.userAgent,
    referer: headers.referer,
    sourceName: source.nom,
    guideId: row.epgChannelId,
  );
}
