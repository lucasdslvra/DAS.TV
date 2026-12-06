import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/name_normalizer.dart';
import '../../channels/data/drift_channel_repository.dart';
import '../domain/epg_repository.dart';
import '../domain/programme.dart';
import 'drift_epg_importer.dart';

/// Guide des programmes dans drift (US04, ADR 0025).
///
/// Les requêtes passent par l'index `(epg_channel_id, debut_utc)`. Un
/// programme en cours a commencé au plus [maxProgrammeLength] avant : la
/// recherche du programme en cours reste bornée.
final class DriftEpgRepository implements EpgRepository {
  DriftEpgRepository(this._db);

  final AppDatabase _db;

  /// Durée au-delà de laquelle un programme n'est plus cherché comme « en
  /// cours » (garde-fou de performance).
  static const Duration maxProgrammeLength = Duration(hours: 24);

  @override
  Stream<List<Programme>> watchProgrammes(
    int guideId, {
    required DateTime from,
    required DateTime to,
  }) {
    final p = _db.programmes;
    final query = _db.select(p)
      ..where(
        (p) =>
            p.epgChannelId.equals(guideId) &
            p.debutUtc.isBiggerThanValue(from.subtract(maxProgrammeLength)) &
            p.debutUtc.isSmallerThanValue(to) &
            p.finUtc.isBiggerThanValue(from),
      )
      ..orderBy([(p) => OrderingTerm.asc(p.debutUtc)]);
    return query.watch().map((rows) => [for (final row in rows) _of(row)]);
  }

  @override
  Stream<List<Programme>> watchUpcoming(
    int guideId, {
    required DateTime now,
    int limit = 3,
  }) {
    final query = _db.select(_db.programmes)
      ..where(
        (p) =>
            p.epgChannelId.equals(guideId) &
            p.debutUtc.isBiggerThanValue(now.subtract(maxProgrammeLength)) &
            p.finUtc.isBiggerThanValue(now),
      )
      ..orderBy([(p) => OrderingTerm.asc(p.debutUtc)])
      ..limit(limit);
    return query.watch().map((rows) => [for (final row in rows) _of(row)]);
  }

  @override
  Stream<bool> watchHasGuide() => _db
      .customSelect(
        'SELECT EXISTS (SELECT 1 FROM channels c '
        'INNER JOIN sources s ON s.id = c.source_id '
        'INNER JOIN programmes p ON p.epg_channel_id = c.epg_channel_id '
        'WHERE s.active = 1) AS present',
        readsFrom: {_db.channels, _db.sources, _db.programmes},
      )
      .map((row) => row.read<bool>('present'))
      .watchSingle();

  @override
  Stream<List<ProgrammeMatch>> watchSearch(
    String query, {
    required DateTime now,
    int limit = 30,
  }) {
    final needle = normalizeName(query);
    if (needle.isEmpty) return Stream.value(const []);
    final channels = _db.channels;
    final sources = _db.sources;
    final programmes = _db.programmes;
    final select =
        _db.select(programmes).join([
            innerJoin(
              channels,
              channels.epgChannelId.equalsExp(programmes.epgChannelId),
            ),
            innerJoin(sources, sources.id.equalsExp(channels.sourceId)),
          ])
          ..where(
            sources.active.equals(true) &
                programmes.finUtc.isBiggerThanValue(now) &
                programmes.titreNormalise.like(
                  '%${_escapeLike(needle)}%',
                  escapeChar: _likeEscape,
                ),
          )
          ..orderBy([
            OrderingTerm.asc(programmes.debutUtc),
            OrderingTerm.asc(channels.sourceId),
            OrderingTerm.asc(channels.position),
          ])
          ..limit(limit);
    return select.watch().map(
      (rows) => [
        for (final row in rows)
          ProgrammeMatch(
            channel: channelFromRows(
              row.readTable(channels),
              row.readTable(sources),
            ),
            programme: _of(row.readTable(programmes)),
          ),
      ],
    );
  }

  @override
  Future<void> purge(DateTime now) async {
    final window = epgWindow(now);
    await (_db.delete(_db.programmes)..where(
          (p) =>
              p.finUtc.isSmallerOrEqualValue(window.from) |
              p.debutUtc.isBiggerOrEqualValue(window.to),
        ))
        .go();
  }

  static Programme _of(ProgrammeRow row) => Programme(
    title: row.titre,
    start: row.debutUtc.toUtc(),
    end: row.finUtc.toUtc(),
    description: row.description,
    category: row.categorie,
    image: row.image,
  );

  static const _likeEscape = r'\';

  static String _escapeLike(String text) => text.replaceAllMapped(
    RegExp(r'[\\%_]'),
    (match) => '$_likeEscape${match[0]}',
  );
}
