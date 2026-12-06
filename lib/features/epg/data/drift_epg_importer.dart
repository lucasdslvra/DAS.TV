import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/database/app_database.dart';
import '../../../core/network/network_client.dart';
import '../../../core/network/secret_masker.dart';
import '../../../core/utils/app_log.dart';
import '../../../core/utils/name_normalizer.dart';
import '../domain/epg_importer.dart';
import 'xmltv_parser.dart';

/// Exécute [computation] sur une copie de [db] dans un isolate de courte
/// durée (`computeWithDatabase` par défaut, remplacé dans les tests).
typedef EpgDatabaseCompute = Future<R> Function<R>(
  AppDatabase db,
  FutureOr<R> Function(AppDatabase db) computation,
);

/// Taille des lots d'insertion (spec § Règles d'implémentation).
const int epgInsertBatchSize = 500;

Future<R> _computeWithDatabase<R>(
  AppDatabase db,
  FutureOr<R> Function(AppDatabase db) computation,
) => db.computeWithDatabase(computation: computation, connect: AppDatabase.new);

/// Fenêtre gardée par RG5 : de minuit la veille à minuit dans 3 jours, en
/// heure locale, bornes en UTC.
({DateTime from, DateTime to}) epgWindow(DateTime now) {
  final local = now.toLocal();
  return (
    from: DateTime(local.year, local.month, local.day - 1).toUtc(),
    to: DateTime(local.year, local.month, local.day + 3).toUtc(),
  );
}

/// Guide XMLTV d'une source dans drift (US05, ADR 0024).
///
/// Le fichier est d'abord écrit en flux dans le dossier temporaire (il peut
/// peser des centaines de Mo), puis relu dans un isolate relié à la base :
/// décompression si besoin (`.xml.gz`), lecture élément par élément,
/// filtre sur les chaînes de la source (`tvg_id`, ou nom normalisé), et
/// insertion par lots de [epgInsertBatchSize] dans une transaction qui
/// remplace le guide précédent de la source. Les programmes hors de la
/// fenêtre RG5 ne sont pas gardés, et la purge RG5 suit chaque import.
final class DriftEpgImporter implements EpgImporter {
  DriftEpgImporter(
    this._db,
    this._client, {
    EpgDatabaseCompute? compute,
    Future<Directory> Function()? temporaryDirectory,
    DateTime Function()? clock,
  }) : _compute = compute ?? _computeWithDatabase,
       _temporaryDirectory = temporaryDirectory ?? getTemporaryDirectory,
       _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final NetworkClient _client;
  final EpgDatabaseCompute _compute;
  final Future<Directory> Function() _temporaryDirectory;
  final DateTime Function() _clock;

  @override
  Future<int> importForSource({
    required int sourceId,
    required Uri url,
    String? userAgent,
    String? referer,
    Iterable<String> secrets = const [],
    Future<void>? cancelled,
    EpgProgressListener? onProgress,
  }) async {
    final directory = await _temporaryDirectory();
    final file = File(
      '${directory.path}${Platform.pathSeparator}'
      'dastv-guide-$sourceId-${Random().nextInt(1 << 32)}.xml',
    );
    try {
      await _download(
        url,
        SourceHeaders(userAgent: userAgent, referer: referer),
        file,
        cancelled,
        onProgress,
      );
      final window = epgWindow(_clock());
      final path = file.path;
      final from = window.from;
      final to = window.to;
      final EpgOutcome outcome;
      try {
        outcome = await _compute(
          _db,
          (db) => runEpgImport(db, sourceId, path, from: from, to: to),
        );
      } catch (error, stackTrace) {
        AppLog.error(
          'Guide : échec inattendu',
          error: error,
          stackTrace: stackTrace,
          secrets: secrets,
        );
        throw const EpgImportException(EpgImportFailure.storage);
      }
      switch (outcome) {
        case EpgImported(:final programmes, :final channels, :final truncated):
          AppLog.info(
            'Guide : $channels chaînes, $programmes programmes'
            '${truncated ? ' (fichier incomplet)' : ''}',
          );
          return programmes;
        case EpgFailed(:final failure, :final detail):
          if (detail != null) {
            AppLog.error(
              'Guide : échec (${failure.name})',
              error: detail,
              secrets: secrets,
            );
          } else {
            AppLog.warning('Guide : refusé (${failure.name})');
          }
          throw EpgImportException(failure);
      }
    } finally {
      try {
        if (file.existsSync()) file.deleteSync();
      } on FileSystemException {
        // Fichier temporaire : le système le retirera.
      }
    }
  }

  Future<void> _download(
    Uri url,
    SourceHeaders headers,
    File file,
    Future<void>? cancelled,
    EpgProgressListener? onProgress,
  ) async {
    final token = CancelToken();
    unawaited(cancelled?.then((_) => token.cancel()));
    IOSink? sink;
    try {
      final stream = await _client.getStream(
        url,
        headers: headers,
        cancelToken: token,
        onReceiveProgress: onProgress == null
            ? null
            : (received, total) =>
                  onProgress(total == null ? null : min(1, received / total)),
      );
      sink = file.openWrite();
      await sink.addStream(stream);
    } on NetworkException catch (error) {
      // NetworkException ne porte que `schéma://hôte:port/…` (ADR 0002).
      AppLog.warning('Guide : téléchargement en échec', error: error);
      throw const EpgImportException(EpgImportFailure.download);
    } on FileSystemException catch (error) {
      AppLog.warning('Guide : écriture du fichier en échec', error: error);
      throw const EpgImportException(EpgImportFailure.storage);
    } finally {
      await sink?.close();
    }
  }
}

/// Issue d'un import de guide, renvoyée par l'isolate.
sealed class EpgOutcome {
  const EpgOutcome();
}

final class EpgImported extends EpgOutcome {
  const EpgImported({
    required this.programmes,
    required this.channels,
    this.truncated = false,
  });

  final int programmes;
  final int channels;

  /// Fichier tronqué ou mal formé : ce qui précède l'erreur est gardé.
  final bool truncated;
}

final class EpgFailed extends EpgOutcome {
  const EpgFailed(this.failure, {this.detail});

  final EpgImportFailure failure;

  /// Erreur inattendue, déjà masquée.
  final String? detail;
}

/// Fichier sans aucun élément XMLTV lisible.
final class _NothingRead implements Exception {
  const _NothingRead();
}

/// Lit le XMLTV [path] et remplace le guide de la source [sourceId] dans
/// [db] : tourne dans l'isolate de l'import. Ne lève pas : toute erreur
/// devient un [EpgFailed].
Future<EpgOutcome> runEpgImport(
  AppDatabase db,
  int sourceId,
  String path, {
  required DateTime from,
  required DateTime to,
}) async {
  try {
    final source = await (db.select(
      db.sources,
    )..where((s) => s.id.equals(sourceId))).getSingleOrNull();
    if (source == null) return const EpgFailed(EpgImportFailure.storage);

    final channels =
        await (db.selectOnly(db.channels)
              ..addColumns([db.channels.tvgId, db.channels.nomNormalise])
              ..where(db.channels.sourceId.equals(sourceId)))
            .get();
    final tvgIds = <String>{
      for (final row in channels) ?row.read(db.channels.tvgId),
    };
    final names = <String>{
      for (final row in channels) row.read(db.channels.nomNormalise)!,
    };

    final outcome = await db.transaction(() async {
      await db.customStatement(
        'DELETE FROM programmes WHERE epg_channel_id IN '
        '(SELECT id FROM epg_channels WHERE source_id = ?)',
        [sourceId],
      );
      await (db.delete(
        db.epgChannels,
      )..where((c) => c.sourceId.equals(sourceId))).go();

      final kept = <String, int>{};
      final pending = <ProgrammesCompanion>[];
      var programmes = 0;
      var truncated = false;
      var read = 0;

      Future<int> keepChannel(String id, {String? name, String? logo}) async {
        final rowId = await db
            .into(db.epgChannels)
            .insert(
              EpgChannelsCompanion.insert(
                sourceId: Value(sourceId),
                tvgId: id,
                nom: Value(name),
                logo: Value(logo),
              ),
            );
        return kept[id] = rowId;
      }

      Future<void> flush() async {
        if (pending.isEmpty) return;
        final batch = [...pending];
        pending.clear();
        await db.batch((b) => b.insertAll(db.programmes, batch));
      }

      final items = StreamIterator(parseXmltv(_openText(path)));
      try {
        while (true) {
          final bool more;
          try {
            more = await items.moveNext();
          } on Exception {
            // Fichier tronqué, mal formé ou compressé de travers : on garde
            // ce qui précède (aucun plantage, US04).
            if (read == 0) throw const _NothingRead();
            truncated = true;
            break;
          }
          if (!more) break;
          read++;
          switch (items.current) {
            case XmltvChannel(:final id, :final name, :final logo):
              if (kept.containsKey(id)) continue;
              final wanted =
                  tvgIds.contains(id) ||
                  (name != null && names.contains(normalizeName(name)));
              if (wanted) await keepChannel(id, name: name, logo: logo);
            case final XmltvProgramme programme:
              var channelId = kept[programme.channelId];
              // Programme d'une chaîne non déclarée par un `<channel>`.
              if (channelId == null && tvgIds.contains(programme.channelId)) {
                channelId = await keepChannel(programme.channelId);
              }
              if (channelId == null) continue;
              if (!programme.stop.isAfter(from) ||
                  !programme.start.isBefore(to)) {
                continue;
              }
              pending.add(
                ProgrammesCompanion.insert(
                  epgChannelId: channelId,
                  debutUtc: programme.start,
                  finUtc: programme.stop,
                  titre: programme.title,
                  description: Value(programme.description),
                  categorie: Value(programme.category),
                  image: Value(programme.image),
                ),
              );
              programmes++;
              if (pending.length >= epgInsertBatchSize) await flush();
          }
        }
      } finally {
        await items.cancel();
      }
      // Ni `<channel>` ni `<programme>` (page HTML, fichier vide) : pas un
      // guide ; la transaction est annulée, l'ancien guide reste.
      if (read == 0) throw const _NothingRead();
      await flush();
      return EpgImported(
        programmes: programmes,
        channels: kept.length,
        truncated: truncated,
      );
    });

    // Purge RG5, toutes sources confondues.
    await (db.delete(db.programmes)..where(
          (p) =>
              p.finUtc.isSmallerOrEqualValue(from) |
              p.debutUtc.isBiggerOrEqualValue(to),
        ))
        .go();
    return outcome;
  } on _NothingRead {
    return const EpgFailed(EpgImportFailure.invalid);
  } catch (error, stackTrace) {
    // `SqliteException` recopie les paramètres : détail masqué avant de
    // quitter l'isolate.
    return EpgFailed(
      EpgImportFailure.storage,
      detail: maskSecrets('$error\n$stackTrace'),
    );
  }
}

/// Texte du fichier [path], décompressé s'il commence par l'en-tête gzip.
Stream<String> _openText(String path) async* {
  final file = File(path);
  final head = await file
      .openRead(0, 2)
      .fold<List<int>>([], (bytes, chunk) => bytes..addAll(chunk));
  final gzipped = head.length == 2 && head[0] == 0x1f && head[1] == 0x8b;
  final bytes = gzipped
      ? file.openRead().transform(gzip.decoder)
      : file.openRead();
  yield* bytes.transform(const Utf8Decoder(allowMalformed: true));
}
