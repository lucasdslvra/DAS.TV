import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/migrations.dart';
import '../../../core/network/network_client.dart';
import '../../../core/network/secret_masker.dart';
import '../../../core/utils/app_log.dart';
import '../../../core/utils/app_version.dart';
import '../../../core/utils/epg_key.dart';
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

/// Début du nom des fichiers de guide téléchargés dans le dossier
/// temporaire, supprimés après lecture ([DriftEpgImporter.deleteTemporaryFiles]
/// rattrape ceux d'un import interrompu).
const String epgTemporaryFilePrefix = 'dastv-guide-';

/// Part du téléchargement dans la progression du guide par défaut ; la
/// lecture fait le reste.
const double _defaultDownloadShare = 0.5;

/// Place libre minimale pour lancer un `VACUUM` après un import de guide.
const int epgReclaimMinBytes = 8 * 1024 * 1024;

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
/// filtre sur les chaînes de la source (`tvg_id`, ou clé RG3 du nom), et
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
      '$epgTemporaryFilePrefix$sourceId-${Random().nextInt(1 << 32)}.xml',
    );
    try {
      await _download(
        url,
        SourceHeaders(userAgent: userAgent, referer: referer),
        file,
        cancelled,
        onProgress,
      );
      return await _importFile(sourceId, file.path, secrets: secrets);
    } finally {
      _deleteQuietly(file);
    }
  }

  @override
  Future<int> importFileForSource({
    required int sourceId,
    required String path,
    EpgProgressListener? onProgress,
  }) async {
    try {
      final file = File(path);
      if (!file.existsSync()) {
        throw const FileSystemException('Fichier absent');
      }
      // Lisible ? (droits, fichier déplacé entre le choix et l'import)
      await file.openRead(0, 1).drain<void>();
    } on FileSystemException catch (error) {
      AppLog.warning('Guide local : fichier illisible', error: error);
      throw const EpgImportException(EpgImportFailure.unreadable);
    }
    if (onProgress == null) return _importFile(sourceId, path);
    // Avancement de la lecture, envoyé depuis l'isolate de l'import.
    final port = ReceivePort();
    port.listen((message) {
      if (message is double) onProgress(message);
    });
    try {
      return await _importFile(sourceId, path, progress: port.sendPort);
    } finally {
      port.close();
    }
  }

  @override
  Future<DefaultGuideImport> importDefaultGuide({
    required Uri url,
    String? etag,
    Future<void>? cancelled,
    EpgProgressListener? onProgress,
  }) async {
    final directory = await _temporaryDirectory();
    final file = File(
      '${directory.path}${Platform.pathSeparator}'
      '${epgTemporaryFilePrefix}default-${Random().nextInt(1 << 32)}.xml',
    );
    ReceivePort? port;
    try {
      final fresh = await _downloadIfChanged(
        url,
        etag,
        file,
        cancelled,
        onProgress == null
            ? null
            : (progress) => onProgress(
                progress == null ? null : progress * _defaultDownloadShare,
              ),
      );
      if (fresh == null) {
        AppLog.info('Guide par défaut : inchangé');
        return const DefaultGuideUnchanged();
      }
      if (onProgress != null) {
        port = ReceivePort()
          ..listen((message) {
            if (message is double) {
              onProgress(
                _defaultDownloadShare + (1 - _defaultDownloadShare) * message,
              );
            }
          });
      }
      final outcome = await _readDefaultGuide(file.path, port?.sendPort);
      return DefaultGuideImported(
        programmes: _programmesOf(outcome, 'Guide par défaut'),
        etag: fresh.etag,
      );
    } finally {
      port?.close();
      _deleteQuietly(file);
    }
  }

  /// Lit le guide par défaut [path] dans l'isolate de la base.
  ///
  /// Méthode à part, qui ne reçoit que des valeurs transférables : la
  /// fonction envoyée à l'isolate emporte tout son contexte, et celui de
  /// [importDefaultGuide] tient l'écouteur de progression de l'interface
  /// (contrôleur Riverpod), qu'un isolate ne peut pas recevoir.
  Future<EpgOutcome> _readDefaultGuide(String path, SendPort? progress) async {
    final window = epgWindow(_clock());
    final from = window.from;
    final to = window.to;
    try {
      return await _compute(
        _db,
        (db) => runDefaultGuideImport(
          db,
          path,
          from: from,
          to: to,
          progress: progress,
        ),
      );
    } catch (error, stackTrace) {
      AppLog.error(
        'Guide par défaut : échec inattendu',
        error: error,
        stackTrace: stackTrace,
      );
      throw const EpgImportException(EpgImportFailure.storage);
    }
  }

  @override
  Future<void> clearDefaultGuide() async {
    await _db.transaction(() async {
      await _db.customStatement(
        'DELETE FROM programmes WHERE epg_channel_id IN '
        '(SELECT id FROM epg_channels WHERE source_id IS NULL)',
      );
      await _db.customStatement(
        'DELETE FROM epg_channels WHERE source_id IS NULL',
      );
      await _db.customStatement(matchChannelsToGuideSql());
    });
    await reclaimFreeSpace(_db);
    _db.notifyUpdates({
      TableUpdate.onTable(_db.programmes),
      TableUpdate.onTable(_db.epgChannels),
      TableUpdate.onTable(_db.channels),
    });
  }

  @override
  Future<void> deleteTemporaryFiles() async {
    try {
      final directory = await _temporaryDirectory();
      if (!directory.existsSync()) return;
      for (final entity in directory.listSync()) {
        final name = entity.uri.pathSegments.lastOrNull ?? '';
        if (entity is File && name.startsWith(epgTemporaryFilePrefix)) {
          _deleteQuietly(entity);
        }
      }
    } on FileSystemException catch (error) {
      AppLog.warning('Guide : dossier temporaire illisible', error: error);
    }
  }

  static void _deleteQuietly(File file) {
    try {
      if (file.existsSync()) file.deleteSync();
    } on FileSystemException {
      // Fichier temporaire : le système le retirera.
    }
  }

  /// Programmes d'un import réussi, ou [EpgImportException].
  static int _programmesOf(EpgOutcome outcome, String label) {
    switch (outcome) {
      case EpgImported(:final programmes, :final channels, :final truncated):
        AppLog.info(
          '$label : $channels chaînes, $programmes programmes'
          '${truncated ? ' (fichier incomplet)' : ''}',
        );
        return programmes;
      case EpgFailed(:final failure, :final detail):
        if (detail != null) {
          AppLog.error('$label : échec (${failure.name})', error: detail);
        } else {
          AppLog.warning('$label : refusé (${failure.name})');
        }
        throw EpgImportException(failure);
    }
  }

  /// Lit le XMLTV [path] dans l'isolate de la base et remplace le guide de
  /// la source ; lève [EpgImportException].
  Future<int> _importFile(
    int sourceId,
    String path, {
    Iterable<String> secrets = const [],
    SendPort? progress,
  }) async {
    final window = epgWindow(_clock());
    final from = window.from;
    final to = window.to;
    final EpgOutcome outcome;
    try {
      outcome = await _compute(
        _db,
        (db) => runEpgImport(
          db,
          sourceId,
          path,
          from: from,
          to: to,
          progress: progress,
        ),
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
  }

  Future<void> _download(
    Uri url,
    SourceHeaders headers,
    File file,
    Future<void>? cancelled,
    EpgProgressListener? onProgress,
  ) async {
    await _save(
      file,
      cancelled,
      (token) async => ConditionalStream(
        await _client.getStream(
          url,
          headers: headers,
          cancelToken: token,
          onReceiveProgress: _progressOf(onProgress),
        ),
      ),
    );
  }

  /// Télécharge le guide par défaut dans [file], sauf s'il n'a pas changé
  /// depuis [etag] : rend alors `null`. Sans les en-têtes des réglages
  /// (service tiers), avec le User-Agent générique de l'app.
  Future<ConditionalStream?> _downloadIfChanged(
    Uri url,
    String? etag,
    File file,
    Future<void>? cancelled,
    EpgProgressListener? onProgress,
  ) => _save(
    file,
    cancelled,
    (token) => _client.getStreamIfChanged(
      url,
      etag: etag,
      headers: const SourceHeaders(userAgent: defaultUserAgent),
      cancelToken: token,
      onReceiveProgress: _progressOf(onProgress),
    ),
  );

  static void Function(int, int?)? _progressOf(EpgProgressListener? listener) =>
      listener == null
      ? null
      : (received, total) =>
            listener(total == null ? null : min(1, received / total));

  /// Écrit en flux dans [file] le corps ouvert par [open] ; rend `null`
  /// sans rien écrire si [open] rend `null` (contenu inchangé).
  Future<ConditionalStream?> _save(
    File file,
    Future<void>? cancelled,
    Future<ConditionalStream?> Function(CancelToken token) open,
  ) async {
    final token = CancelToken();
    unawaited(cancelled?.then((_) => token.cancel()));
    IOSink? sink;
    try {
      final body = await open(token);
      if (body == null) return null;
      sink = file.openWrite();
      await sink.addStream(body.stream);
      return body;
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

/// Passe chaque élément du XMLTV [path] à [onItem], dans l'ordre. Un
/// programme que [keepProgramme] refuse est sauté sans être lu (ADR 0034).
/// Un fichier tronqué ou mal formé s'arrête à l'erreur, en gardant ce qui
/// précède (aucun plantage, US04) ; lève [_NothingRead] si rien n'a pu être
/// lu (page HTML, fichier vide). Rend le nombre d'éléments lus, sautés
/// compris, et `true` si la lecture s'est arrêtée sur une erreur.
Future<({int read, bool truncated})> _forEachItem(
  String path,
  SendPort? progress,
  XmltvProgrammeFilter keepProgramme,
  Future<void> Function(XmltvItem item) onItem,
) async {
  final chunks = StreamIterator(_openText(path, progress));
  final scanner = XmltvScanner(keepProgramme: keepProgramme);
  var truncated = false;
  try {
    while (true) {
      final bool more;
      try {
        more = await chunks.moveNext();
        if (!more) scanner.close();
      } on Exception {
        // Décompression ou lecture en échec, fichier tronqué ou mal formé.
        if (scanner.elements == 0) throw const _NothingRead();
        truncated = true;
        break;
      }
      if (!more) break;
      // Parcours paresseux : le filtre d'un programme voit les chaînes
      // retenues juste avant lui.
      for (final item in scanner.add(chunks.current)) {
        await onItem(item);
      }
    }
  } finally {
    await chunks.cancel();
  }
  if (scanner.elements == 0) throw const _NothingRead();
  return (read: scanner.elements, truncated: truncated);
}

/// Vrai si [programme] recoupe la fenêtre RG5 [from]–[to].
bool _inWindow(XmltvProgramme programme, DateTime from, DateTime to) =>
    programme.stop.isAfter(from) && programme.start.isBefore(to);

/// Purge RG5, toutes sources confondues.
Future<void> _purgeOutside(AppDatabase db, DateTime from, DateTime to) =>
    (db.delete(db.programmes)..where(
          (p) =>
              p.finUtc.isSmallerOrEqualValue(from) |
              p.debutUtc.isBiggerOrEqualValue(to),
        ))
        .go();

/// Rend à l'appareil la place des programmes supprimés (`VACUUM`) quand
/// plus d'un quart de la base est libre et qu'il y a au moins [minBytes]
/// à gagner : sans lui, SQLite garde cette place pour plus tard (ADR 0026).
/// Hors transaction ; un échec (base occupée) est seulement noté. Rend
/// `true` si le `VACUUM` a eu lieu.
Future<bool> reclaimFreeSpace(
  AppDatabase db, {
  int minBytes = epgReclaimMinBytes,
}) async {
  try {
    Future<int> pragma(String name) async =>
        (await db.customSelect('PRAGMA $name').getSingle()).read<int>(name);
    final pages = await pragma('page_count');
    final free = await pragma('freelist_count');
    final pageSize = await pragma('page_size');
    if (free * 4 <= pages || free * pageSize < minBytes) return false;
    await db.customStatement('VACUUM');
    AppLog.info('Base compactée : ${free * pageSize ~/ 1024} Ko rendus');
    return true;
  } on Object catch (error) {
    AppLog.warning('Base non compactée', error: maskSecrets('$error'));
    return false;
  }
}

/// Lit le XMLTV [path] et remplace le guide de la source [sourceId] dans
/// [db] : tourne dans l'isolate de l'import. Ne lève pas : toute erreur
/// devient un [EpgFailed]. [progress] reçoit la part du fichier lue, de 0
/// à 1 (guide local).
Future<EpgOutcome> runEpgImport(
  AppDatabase db,
  int sourceId,
  String path, {
  required DateTime from,
  required DateTime to,
  SendPort? progress,
}) async {
  try {
    final source = await (db.select(
      db.sources,
    )..where((s) => s.id.equals(sourceId))).getSingleOrNull();
    if (source == null) return const EpgFailed(EpgImportFailure.storage);

    final channels =
        await (db.selectOnly(db.channels)
              ..addColumns([db.channels.tvgId, db.channels.cleEpg])
              ..where(db.channels.sourceId.equals(sourceId)))
            .get();
    final tvgIds = <String>{
      for (final row in channels) ?row.read(db.channels.tvgId),
    };
    final keys = <String>{
      for (final row in channels) ?row.read(db.channels.cleEpg),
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

      Future<int> keepChannel(String id, {String? name, String? logo}) async {
        final rowId = await db
            .into(db.epgChannels)
            .insert(
              EpgChannelsCompanion.insert(
                sourceId: Value(sourceId),
                tvgId: id,
                nom: Value(name),
                logo: Value(logo),
                cle: Value(name == null ? null : epgNameKey(name)),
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

      // Une erreur de lecture sans rien lu annule la transaction : l'ancien
      // guide reste.
      bool keepProgramme(String id, DateTime start, DateTime stop) =>
          (kept.containsKey(id) || tvgIds.contains(id)) &&
          stop.isAfter(from) &&
          start.isBefore(to);

      final read = await _forEachItem(path, progress, keepProgramme, (
        item,
      ) async {
        switch (item) {
          case XmltvChannel(:final id, :final name, :final logo):
            if (kept.containsKey(id)) return;
            final key = name == null ? null : epgNameKey(name);
            final wanted =
                tvgIds.contains(id) || (key != null && keys.contains(key));
            if (wanted) await keepChannel(id, name: name, logo: logo);
          case final XmltvProgramme programme:
            var channelId = kept[programme.channelId];
            // Programme d'une chaîne non déclarée par un `<channel>`.
            if (channelId == null && tvgIds.contains(programme.channelId)) {
              channelId = await keepChannel(programme.channelId);
            }
            if (channelId == null || !_inWindow(programme, from, to)) return;
            pending.add(
              ProgrammesCompanion.insert(
                epgChannelId: channelId,
                debutUtc: programme.start,
                finUtc: programme.stop,
                titre: programme.title,
                description: Value(programme.description),
                categorie: Value(programme.category),
                image: Value(programme.image),
                titreNormalise: Value(normalizeName(programme.title)),
              ),
            );
            programmes++;
            if (pending.length >= epgInsertBatchSize) await flush();
        }
      });
      await flush();
      // Rapprochement RG3 des chaînes de la source avec ce guide (ADR 0025).
      await db.customStatement(matchChannelsToGuideSql(forSource: true), [
        sourceId,
      ]);
      return EpgImported(
        programmes: programmes,
        channels: kept.length,
        truncated: read.truncated,
      );
    });

    await _purgeOutside(db, from, to);
    await reclaimFreeSpace(db);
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

/// Lit le guide par défaut [path] et le met à la place du précédent
/// (`source_id` NULL, ADR 0026) : tourne dans l'isolate de l'import. Ne
/// lève pas : toute erreur devient un [EpgFailed].
///
/// Seules comptent les chaînes qui n'ont pas trouvé de guide dans leur
/// source. La lecture, qui peut durer plusieurs minutes, remplit des tables
/// temporaires propres à la connexion de l'isolate, sans verrouiller la
/// base. Une courte transaction remplace ensuite l'ancien guide, rapproche
/// les chaînes, puis retire les chaînes du guide qu'aucune chaîne n'a
/// retenues (homonymes d'autres pays) et leurs programmes.
Future<EpgOutcome> runDefaultGuideImport(
  AppDatabase db,
  String path, {
  required DateTime from,
  required DateTime to,
  SendPort? progress,
}) async {
  try {
    final wanted = await db
        .customSelect(
          'SELECT c.tvg_id, c.cle_epg FROM channels c '
          'LEFT JOIN epg_channels e ON e.id = c.epg_channel_id '
          'WHERE e.id IS NULL OR e.source_id IS NULL',
          readsFrom: {db.channels, db.epgChannels},
        )
        .get();
    final tvgIds = <String>{
      for (final row in wanted) ?row.read<String?>('tvg_id'),
    };
    final keys = <String>{
      for (final row in wanted) ?row.read<String?>('cle_epg'),
    };

    // Noms propres à cet import : la connexion est partagée, un autre
    // import ne touche jamais à ces tables.
    final suffix = Random().nextInt(1 << 32);
    final channelsTable = 'temp.guide_import_channels_$suffix';
    final programmesTable = 'temp.guide_import_programmes_$suffix';
    try {
      await db.customStatement(
        'CREATE TABLE $channelsTable ('
        'tvg_id TEXT NOT NULL PRIMARY KEY, nom TEXT, logo TEXT, cle TEXT)',
      );
      await db.customStatement(
        'CREATE TABLE $programmesTable ('
        'tvg_id TEXT NOT NULL, debut_utc INTEGER NOT NULL, '
        'fin_utc INTEGER NOT NULL, titre TEXT NOT NULL, description TEXT, '
        'categorie TEXT, image TEXT, titre_normalise TEXT)',
      );

      final kept = <String>{};
      final channelRows = <List<Object?>>[];
      final programmeRows = <List<Object?>>[];

      Future<void> flush() async {
        if (channelRows.isEmpty && programmeRows.isEmpty) return;
        final channelsBatch = [...channelRows];
        final programmesBatch = [...programmeRows];
        channelRows.clear();
        programmeRows.clear();
        await db.batch((b) {
          for (final row in channelsBatch) {
            b.customStatement(
              'INSERT OR IGNORE INTO $channelsTable '
              '(tvg_id, nom, logo, cle) VALUES (?, ?, ?, ?)',
              row,
            );
          }
          for (final row in programmesBatch) {
            b.customStatement(
              'INSERT INTO $programmesTable (tvg_id, debut_utc, '
              'fin_utc, titre, description, categorie, image, '
              'titre_normalise) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
              row,
            );
          }
        });
      }

      void keepChannel(String id, {String? name, String? logo}) {
        kept.add(id);
        channelRows.add([
          id,
          name,
          logo,
          name == null ? null : epgNameKey(name),
        ]);
      }

      bool keepProgramme(String id, DateTime start, DateTime stop) =>
          (kept.contains(id) || tvgIds.contains(id)) &&
          stop.isAfter(from) &&
          start.isBefore(to);

      final read = await _forEachItem(path, progress, keepProgramme, (
        item,
      ) async {
        switch (item) {
          case XmltvChannel(:final id, :final name, :final logo):
            if (kept.contains(id)) return;
            final key = name == null ? null : epgNameKey(name);
            if (tvgIds.contains(id) || (key != null && keys.contains(key))) {
              keepChannel(id, name: name, logo: logo);
            }
          case final XmltvProgramme programme:
            final id = programme.channelId;
            if (!kept.contains(id)) {
              // Programme d'une chaîne non déclarée par un `<channel>`.
              if (!tvgIds.contains(id)) return;
              keepChannel(id);
            }
            if (!_inWindow(programme, from, to)) return;
            programmeRows.add([
              id,
              _seconds(programme.start),
              _seconds(programme.stop),
              programme.title,
              programme.description,
              programme.category,
              programme.image,
              normalizeName(programme.title),
            ]);
        }
        if (channelRows.length + programmeRows.length >= epgInsertBatchSize) {
          await flush();
        }
      });
      await flush();

      final (programmes, channels) = await db.transaction(() async {
        await db.customStatement(
          'DELETE FROM programmes WHERE epg_channel_id IN '
          '(SELECT id FROM epg_channels WHERE source_id IS NULL)',
        );
        await db.customStatement(
          'DELETE FROM epg_channels WHERE source_id IS NULL',
        );
        await db.customStatement(
          'INSERT INTO epg_channels (source_id, tvg_id, nom, logo, cle) '
          'SELECT NULL, tvg_id, nom, logo, cle '
          'FROM $channelsTable',
        );
        await db.customStatement(
          'INSERT INTO programmes (epg_channel_id, debut_utc, fin_utc, '
          'titre, description, categorie, image, titre_normalise) '
          'SELECT e.id, p.debut_utc, p.fin_utc, p.titre, p.description, '
          'p.categorie, p.image, p.titre_normalise '
          'FROM $programmesTable p '
          'JOIN epg_channels e ON ifnull(e.source_id, 0) = 0 '
          'AND e.tvg_id = p.tvg_id',
        );
        await db.customStatement(matchChannelsToGuideSql());
        // Chaînes du guide qu'aucune chaîne n'a retenues : retirées avec
        // leurs programmes, pour ne garder que l'utile.
        const unused =
            'SELECT id FROM epg_channels WHERE source_id IS NULL '
            'AND id NOT IN (SELECT epg_channel_id FROM channels '
            'WHERE epg_channel_id IS NOT NULL)';
        await db.customStatement(
          'DELETE FROM programmes WHERE epg_channel_id IN ($unused)',
        );
        await db.customStatement(
          'DELETE FROM epg_channels WHERE id IN ($unused)',
        );
        final counts = await db
            .customSelect(
              'SELECT (SELECT count(*) FROM programmes WHERE epg_channel_id '
              'IN (SELECT id FROM epg_channels WHERE source_id IS NULL)) '
              'AS programmes, (SELECT count(*) FROM epg_channels '
              'WHERE source_id IS NULL) AS chaines',
            )
            .getSingle();
        return (counts.read<int>('programmes'), counts.read<int>('chaines'));
      });
      db.notifyUpdates({
        TableUpdate.onTable(db.programmes),
        TableUpdate.onTable(db.epgChannels),
        TableUpdate.onTable(db.channels),
      });

      await _purgeOutside(db, from, to);
      return EpgImported(
        programmes: programmes,
        channels: channels,
        truncated: read.truncated,
      );
    } finally {
      await db.customStatement('DROP TABLE IF EXISTS $channelsTable');
      await db.customStatement('DROP TABLE IF EXISTS $programmesTable');
      await reclaimFreeSpace(db);
    }
  } on _NothingRead {
    return const EpgFailed(EpgImportFailure.invalid);
  } catch (error, stackTrace) {
    return EpgFailed(
      EpgImportFailure.storage,
      detail: maskSecrets('$error\n$stackTrace'),
    );
  }
}

/// Date en secondes Unix, comme drift range les `DateTimeColumn`.
int _seconds(DateTime date) => date.millisecondsSinceEpoch ~/ 1000;

/// Texte du fichier [path], décompressé s'il commence par l'en-tête gzip.
/// [progress] reçoit la part du fichier lue, par pas de 1 %.
Stream<String> _openText(String path, [SendPort? progress]) async* {
  final file = File(path);
  final head = await file
      .openRead(0, 2)
      .fold<List<int>>([], (bytes, chunk) => bytes..addAll(chunk));
  final gzipped = head.length == 2 && head[0] == 0x1f && head[1] == 0x8b;
  Stream<List<int>> raw = file.openRead();
  if (progress != null) {
    final length = file.lengthSync();
    var read = 0;
    var sent = -1;
    raw = raw.map((chunk) {
      read += chunk.length;
      final percent = length == 0 ? 100 : read * 100 ~/ length;
      if (percent != sent) {
        sent = percent;
        progress.send(percent / 100);
      }
      return chunk;
    });
  }
  final bytes = gzipped ? raw.transform(gzip.decoder) : raw;
  yield* bytes.transform(const Utf8Decoder(allowMalformed: true));
}
