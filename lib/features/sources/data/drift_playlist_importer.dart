import 'dart:async';
import 'dart:convert';
import 'dart:isolate';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/network/secret_masker.dart';
import '../../../core/utils/app_log.dart';
import '../../../core/utils/name_normalizer.dart';
import '../domain/m3u_classifier.dart';
import '../domain/playlist_entry.dart';
import '../domain/playlist_importer.dart';
import 'm3u_parser.dart';

/// Exécute [computation] sur une copie de [db] dans un isolate de courte
/// durée (`computeWithDatabase` de drift par défaut ; remplacé dans les
/// tests pour vérifier l'appel).
typedef DatabaseCompute = Future<R> Function<R>(
  AppDatabase db,
  FutureOr<R> Function(AppDatabase db) computation,
);

/// Au-delà de ce nombre de lignes, l'import quitte l'isolate principal
/// (spec § Règles d'implémentation).
const int isolateLineThreshold = 1000;

/// Taille des lots d'insertion (spec § Règles d'implémentation).
const int insertBatchSize = 500;

Future<R> _computeWithDatabase<R>(
  AppDatabase db,
  FutureOr<R> Function(AppDatabase db) computation,
) => db.computeWithDatabase(computation: computation, connect: AppDatabase.new);

/// Import M3U dans drift (T07, repris par US01).
///
/// Au-delà de [isolateLineThreshold] lignes, tout l'import quitte l'isolate
/// principal : les octets partent sans copie (`TransferableTypedData`) vers
/// un isolate relié à la base (`computeWithDatabase`), qui décode, parse,
/// classe (RG7), dédoublonne (RG2) et insère par lots de
/// [insertBatchSize]. L'avancement revient par un `SendPort`. Création de
/// la source et insertion des chaînes forment une seule transaction : un
/// échec ne laisse aucune source à moitié créée.
final class DriftPlaylistImporter implements PlaylistImporter {
  DriftPlaylistImporter(
    this._db, {
    DatabaseCompute? compute,
    this.vodGroupPrefixes = defaultVodGroupPrefixes,
    DateTime Function()? clock,
  }) : _compute = compute ?? _computeWithDatabase,
       _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DatabaseCompute _compute;
  final DateTime Function() _clock;

  /// Préfixes de groupe des films et séries (RG7).
  final List<String> vodGroupPrefixes;

  @override
  Future<ImportReport> importNewSource({
    required M3uSourceDraft draft,
    required Uint8List bytes,
    required String untitledName,
    ImportProgressListener? onProgress,
  }) async {
    final job = ImportJob(
      draft: draft,
      untitledName: untitledName,
      vodGroupPrefixes: vodGroupPrefixes,
      importedAt: _clock().toUtc(),
    );

    final ImportOutcome outcome;
    if (!exceedsLines(bytes, isolateLineThreshold)) {
      outcome = await runImportJob(_db, job, bytes, onProgress);
    } else {
      outcome = await _runInIsolate(job, bytes, onProgress);
    }

    return switch (outcome) {
      ImportSucceeded(:final report) => _logged(report),
      ImportFailed(:final failure, :final detail) => throw _logFailure(
        failure,
        detail,
      ),
    };
  }

  Future<ImportOutcome> _runInIsolate(
    ImportJob job,
    Uint8List bytes,
    ImportProgressListener? onProgress,
  ) async {
    final port = ReceivePort();
    final finished = Completer<void>();
    port.listen((message) {
      if (message == _doneMessage) {
        finished.complete();
      } else if (decodeProgress(message) case final progress?) {
        onProgress?.call(progress);
      }
    });
    try {
      final outcome = await _compute(
        _db,
        _isolateTask(
          job,
          TransferableTypedData.fromList([bytes]),
          port.sendPort,
        ),
      );
      // Les messages d'avancement passent par un autre port que le
      // résultat : on attend le dernier avant de rendre la main.
      await finished.future;
      return outcome;
    } catch (error, stackTrace) {
      return ImportFailed(
        PlaylistImportFailure.storage,
        detail: maskSecrets('$error\n$stackTrace'),
      );
    } finally {
      port.close();
    }
  }

  ImportReport _logged(ImportReport report) {
    AppLog.info(
      'Import M3U : ${report.channelCount} chaînes, '
      '${report.hiddenVodCount} films et séries masqués, '
      '${report.ignoredCount} entrées ignorées, '
      '${report.duplicateCount} doublons, '
      'parsing ${report.parseDuration.inMilliseconds} ms, '
      'insertion ${report.insertDuration.inMilliseconds} ms',
    );
    return report;
  }

  PlaylistImportException _logFailure(
    PlaylistImportFailure failure,
    String? detail,
  ) {
    if (detail != null) {
      AppLog.error('Import M3U : échec (${failure.name})', error: detail);
    } else {
      AppLog.warning('Import M3U : refusé (${failure.name})');
    }
    return PlaylistImportException(failure);
  }
}

const int _doneMessage = -1;

/// Tâche d'isolate construite hors de toute méthode d'instance : la closure
/// ne capture que des valeurs transmissibles, jamais la base de l'appelant.
FutureOr<ImportOutcome> Function(AppDatabase db) _isolateTask(
  ImportJob job,
  TransferableTypedData transferable,
  SendPort progress,
) => (db) async {
  try {
    final bytes = transferable.materialize().asUint8List();
    return await runImportJob(
      db,
      job,
      bytes,
      (event) => progress.send(encodeProgress(event)),
    );
  } finally {
    progress.send(_doneMessage);
  }
};

/// Paramètres d'un import, transmissibles à un isolate.
final class ImportJob {
  const ImportJob({
    required this.draft,
    required this.untitledName,
    required this.vodGroupPrefixes,
    required this.importedAt,
  });

  final M3uSourceDraft draft;
  final String untitledName;
  final List<String> vodGroupPrefixes;

  /// `maj_le` de la source, en UTC.
  final DateTime importedAt;
}

/// Issue d'un import, renvoyée par l'isolate : les erreurs y sont déjà
/// traduites et leur détail masqué (ADR 0002), pour être journalisées par
/// l'isolate principal.
sealed class ImportOutcome {
  const ImportOutcome();
}

final class ImportSucceeded extends ImportOutcome {
  const ImportSucceeded(this.report);

  final ImportReport report;
}

final class ImportFailed extends ImportOutcome {
  const ImportFailed(this.failure, {this.detail});

  final PlaylistImportFailure failure;

  /// Erreur inattendue, déjà masquée ; `null` pour un refus attendu
  /// (contenu non M3U, nom pris…).
  final String? detail;
}

/// Décode, parse et insère [bytes] dans une nouvelle source de [db].
///
/// Tourne dans l'isolate de l'import (ou sur place pour une petite
/// playlist). Ne lève pas : toute erreur devient un [ImportFailed].
Future<ImportOutcome> runImportJob(
  AppDatabase db,
  ImportJob job,
  Uint8List bytes,
  ImportProgressListener? onProgress,
) async {
  final clock = Stopwatch()..start();
  final PreparedPlaylist prepared;
  try {
    final playlist = parseM3u(
      utf8.decode(bytes, allowMalformed: true),
      vodGroupPrefixes: job.vodGroupPrefixes,
    );
    if (!playlist.isM3u) {
      return const ImportFailed(PlaylistImportFailure.notM3u);
    }
    prepared = preparePlaylist(playlist, untitledName: job.untitledName);
  } catch (error, stackTrace) {
    return ImportFailed(
      PlaylistImportFailure.storage,
      detail: maskSecrets('$error\n$stackTrace'),
    );
  }
  if (prepared.channels.isEmpty) {
    return ImportFailed(
      prepared.hiddenVodCount > 0
          ? PlaylistImportFailure.onlyVod
          : PlaylistImportFailure.empty,
    );
  }
  final total = prepared.channels.length;
  onProgress?.call(ImportParsed(total));
  final parseDuration = clock.elapsed;

  clock
    ..reset()
    ..start();
  final draft = job.draft;
  final epgUrl = draft.epgUrl ?? prepared.epgUrl;
  try {
    final sourceId = await db.transaction(() async {
      if (await isSourceNameTaken(db, draft.name)) {
        throw const PlaylistImportException(PlaylistImportFailure.nameTaken);
      }
      final sourceId = await db
          .into(db.sources)
          .insert(
            SourcesCompanion.insert(
              nom: draft.name,
              type: SourceKind.m3u,
              url: draft.url,
              epgUrl: Value(epgUrl),
              userAgent: Value(draft.userAgent),
              referer: Value(draft.referer),
              majLe: Value(job.importedAt),
            ),
          );
      for (var start = 0; start < total; start += insertBatchSize) {
        final end = start + insertBatchSize < total
            ? start + insertBatchSize
            : total;
        final batch = [
          for (var i = start; i < end; i++)
            channelRow(sourceId, i, prepared.channels[i]),
        ];
        await db.batch((b) => b.insertAll(db.channels, batch));
        onProgress?.call(ImportInserted(end, total));
      }
      return sourceId;
    });
    return ImportSucceeded(
      ImportReport(
        sourceId: sourceId,
        channelCount: total,
        hiddenVodCount: prepared.hiddenVodCount,
        ignoredCount: prepared.ignoredCount,
        duplicateCount: prepared.duplicateCount,
        epgUrl: epgUrl,
        parseDuration: parseDuration,
        insertDuration: clock.elapsed,
      ),
    );
  } on PlaylistImportException catch (error) {
    return ImportFailed(error.failure);
  } catch (error, stackTrace) {
    // `SqliteException` recopie les paramètres, donc les URL : le détail est
    // masqué avant de quitter l'isolate.
    return ImportFailed(
      PlaylistImportFailure.storage,
      detail: maskSecrets('$error\n$stackTrace'),
    );
  }
}

/// Vrai si une source porte déjà [name], sans tenir compte de la casse
/// (même règle que l'index `sources_nom_unique`).
Future<bool> isSourceNameTaken(AppDatabase db, String name) async {
  final row = await db
      .customSelect(
        'SELECT COUNT(*) AS n FROM sources WHERE nom = ?1 COLLATE NOCASE',
        variables: [Variable.withString(name)],
        readsFrom: {db.sources},
      )
      .getSingle();
  return row.read<int>('n') > 0;
}

/// Ligne `channels` de l'entrée [entry], à la position [position].
ChannelsCompanion channelRow(int sourceId, int position, PlaylistEntry entry) =>
    ChannelsCompanion.insert(
      sourceId: sourceId,
      streamUrl: entry.url,
      nom: entry.name,
      nomNormalise: normalizeName(entry.name),
      position: position,
      tvgId: Value(entry.tvgId),
      logo: Value(entry.logo),
      groupe: Value(entry.group),
      catchupJours: Value(entry.catchupDays),
      userAgent: Value(entry.userAgent),
      referer: Value(entry.referer),
    );

/// Chaînes d'une playlist prêtes à insérer, et décompte du rapport.
final class PreparedPlaylist {
  const PreparedPlaylist({
    required this.channels,
    required this.hiddenVodCount,
    required this.ignoredCount,
    required this.duplicateCount,
    this.epgUrl,
  });

  /// Entrées live, dédoublonnées, toutes nommées, dans l'ordre.
  final List<PlaylistEntry> channels;
  final int hiddenVodCount;
  final int ignoredCount;
  final int duplicateCount;
  final String? epgUrl;
}

/// Garde les entrées live de [playlist] (RG7), sans doublon d'URL (RG2 : la
/// première occurrence est gardée), et nomme celles qui n'ont pas de nom
/// d'après [untitledName] (`{n}` = position dans la liste, à partir de 1).
PreparedPlaylist preparePlaylist(
  M3uPlaylist playlist, {
  required String untitledName,
}) {
  final channels = <PlaylistEntry>[];
  final seen = <String>{};
  var hidden = 0;
  var duplicates = 0;
  for (final entry in playlist.entries) {
    if (entry.kind == PlaylistEntryKind.vod) {
      hidden++;
      continue;
    }
    if (!seen.add(entry.url)) {
      duplicates++;
      continue;
    }
    channels.add(
      entry.name.isNotEmpty
          ? entry
          : _renamed(
              entry,
              untitledName.replaceAll('{n}', '${channels.length + 1}'),
            ),
    );
  }
  return PreparedPlaylist(
    channels: channels,
    hiddenVodCount: hidden,
    ignoredCount: playlist.ignoredCount,
    duplicateCount: duplicates,
    epgUrl: playlist.epgUrl,
  );
}

PlaylistEntry _renamed(PlaylistEntry entry, String name) => PlaylistEntry(
  name: name,
  url: entry.url,
  kind: entry.kind,
  tvgId: entry.tvgId,
  logo: entry.logo,
  group: entry.group,
  catchupDays: entry.catchupDays,
  userAgent: entry.userAgent,
  referer: entry.referer,
);

/// Vrai si [bytes] compte plus de [limit] lignes. S'arrête dès la limite
/// franchie : coût négligeable sur l'isolate principal.
bool exceedsLines(Uint8List bytes, int limit) {
  var lines = 1;
  for (var i = 0; i < bytes.length; i++) {
    if (bytes[i] == 0x0A && ++lines > limit) return true;
  }
  return false;
}

/// Avancement sous forme transmissible par un `SendPort`.
List<int> encodeProgress(ImportProgress progress) => switch (progress) {
  ImportParsed(:final total) => [0, total],
  ImportInserted(:final inserted, :final total) => [1, inserted, total],
};

/// Inverse de [encodeProgress] ; `null` pour un message inconnu.
ImportProgress? decodeProgress(Object? message) => switch (message) {
  [0, final int total] => ImportParsed(total),
  [1, final int inserted, final int total] => ImportInserted(inserted, total),
  _ => null,
};
