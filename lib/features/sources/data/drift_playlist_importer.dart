import 'dart:async';
import 'dart:isolate';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/app_log.dart';
import '../../../core/utils/name_normalizer.dart';
import '../domain/playlist_importer.dart';
import 'm3u_parser.dart';

/// Lance un calcul hors de l'isolate principal (`Isolate.run` par défaut ;
/// remplacé dans les tests pour vérifier l'appel).
typedef IsolateRunner = Future<R> Function<R>(FutureOr<R> Function() task);

/// Au-delà de ce nombre de lignes, le parsing passe dans un isolate (spec §
/// Règles d'implémentation).
const int isolateLineThreshold = 1000;

/// Taille des lots d'insertion (spec § Règles d'implémentation).
const int insertBatchSize = 500;

/// Import M3U dans drift (T07, repris par US01).
///
/// 1. Parsing et préparation des lignes (`nom_normalise`, position) dans un
///    isolate au-delà de [isolateLineThreshold] lignes.
/// 2. Insertion par lots de [insertBatchSize], tous dans une seule
///    transaction : l'import est tout ou rien, et [ImportProgress] est
///    appelé après chaque lot. La base de l'app tourne déjà dans son propre
///    isolate (`NativeDatabase.createInBackground`) : l'isolate principal ne
///    fait qu'envoyer les lots.
final class DriftPlaylistImporter implements PlaylistImporter {
  DriftPlaylistImporter(this._db, {IsolateRunner? runIsolate})
    : _runIsolate = runIsolate ?? Isolate.run;

  final AppDatabase _db;
  final IsolateRunner _runIsolate;

  @override
  Future<ImportReport> importM3u({
    required int sourceId,
    required String content,
    ImportProgress? onProgress,
  }) async {
    final clock = Stopwatch()..start();
    final List<ChannelsCompanion> rows;
    try {
      rows = exceedsLines(content, isolateLineThreshold)
          ? await _runIsolate(_preparation(content, sourceId))
          : prepareChannels(content, sourceId);
    } catch (error, stackTrace) {
      AppLog.error(
        'Import M3U : échec du parsing',
        error: error,
        stackTrace: stackTrace,
      );
      throw const PlaylistImportException(ImportStage.parse);
    }
    final parseDuration = clock.elapsed;

    clock
      ..reset()
      ..start();
    try {
      await _db.transaction(() async {
        for (var start = 0; start < rows.length; start += insertBatchSize) {
          final end = start + insertBatchSize < rows.length
              ? start + insertBatchSize
              : rows.length;
          final batch = rows.sublist(start, end);
          await _db.batch((b) => b.insertAll(_db.channels, batch));
          onProgress?.call(end, rows.length);
        }
      });
    } catch (error, stackTrace) {
      // `SqliteException` recopie les paramètres, donc les URL : AppLog les
      // masque, et l'exception levée n'en porte aucune.
      AppLog.error(
        'Import M3U : échec de l\'insertion',
        error: error,
        stackTrace: stackTrace,
      );
      throw const PlaylistImportException(ImportStage.insert);
    }
    final report = ImportReport(
      channelCount: rows.length,
      parseDuration: parseDuration,
      insertDuration: clock.elapsed,
    );
    AppLog.info(
      'Import M3U : ${report.channelCount} chaînes, '
      'parsing ${report.parseDuration.inMilliseconds} ms, '
      'insertion ${report.insertDuration.inMilliseconds} ms',
    );
    return report;
  }
}

/// Tâche d'isolate construite hors de toute méthode d'instance : la closure
/// ne capture que [content] et [sourceId], jamais la base.
FutureOr<List<ChannelsCompanion>> Function() _preparation(
  String content,
  int sourceId,
) =>
    () => prepareChannels(content, sourceId);

/// Parse [content] et prépare les lignes de `channels` de la source
/// [sourceId], dans l'ordre de la playlist.
List<ChannelsCompanion> prepareChannels(String content, int sourceId) {
  final entries = parseM3u(content);
  return [
    for (final (index, entry) in entries.indexed)
      ChannelsCompanion.insert(
        sourceId: sourceId,
        streamUrl: entry.url,
        nom: entry.name,
        nomNormalise: normalizeName(entry.name),
        position: index,
        tvgId: Value(entry.tvgId),
        logo: Value(entry.logo),
        groupe: Value(entry.group),
        catchupJours: Value(entry.catchupDays),
        userAgent: Value(entry.userAgent),
        referer: Value(entry.referer),
      ),
  ];
}

/// Vrai si [content] compte plus de [limit] lignes. S'arrête dès la limite
/// franchie : coût négligeable sur l'isolate principal.
bool exceedsLines(String content, int limit) {
  var lines = 1;
  for (var i = 0; i < content.length; i++) {
    if (content.codeUnitAt(i) == 0x0A && ++lines > limit) return true;
  }
  return false;
}
