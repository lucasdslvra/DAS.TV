import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/network/source_headers.dart';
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
  Stream<List<Channel>> watchChannels(ChannelFilter filter) {
    final channels = _db.channels;
    final query =
        _db.select(channels).join([
            innerJoin(_db.sources, _db.sources.id.equalsExp(channels.sourceId)),
          ])
          ..where(_db.sources.active.equals(true))
          ..orderBy([
            OrderingTerm.asc(channels.sourceId),
            OrderingTerm.asc(channels.position),
          ]);
    if (filter case GroupChannels(:final group)) {
      query.where(
        group == null
            ? channels.groupe.isNull()
            : channels.groupe.equals(group),
      );
    }
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          _channel(row.readTable(channels), row.readTable(_db.sources)),
      ],
    );
  }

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

  /// En-têtes de la chaîne (`#EXTVLCOPT`), à défaut ceux de la source
  /// (décision US02) ; le réglage par défaut s'applique à la lecture.
  static Channel _channel(ChannelRow row, SourceRow source) {
    final headers =
        SourceHeaders(
          userAgent: source.userAgent,
          referer: source.referer,
        ).overriddenBy(
          SourceHeaders(userAgent: row.userAgent, referer: row.referer),
        );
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
    );
  }
}
