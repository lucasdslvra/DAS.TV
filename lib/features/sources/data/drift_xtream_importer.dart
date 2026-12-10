import 'dart:async';
import 'dart:typed_data';

import '../../../core/database/app_database.dart';
import '../../../core/network/network_client.dart';
import '../../../core/security/secure_vault.dart';
import '../../../core/utils/app_log.dart';
import '../../epg/domain/epg_importer.dart';
import '../domain/playlist_importer.dart';
import '../domain/source_naming.dart';
import '../domain/xtream_importer.dart';
import '../domain/xtream_server.dart';
import 'drift_playlist_importer.dart';
import 'xtream_api.dart';

/// Parts de la barre de progression : compte jusqu'à 5 %, chaînes jusqu'à
/// 20 %, films jusqu'à 27 %, séries jusqu'à 30 %, insertion jusqu'à 80 %,
/// guide jusqu'à 100 %.
const double _accountEnd = 0.05;
const double _liveEnd = 0.2;
const double _moviesEnd = 0.27;
const double _catalogEnd = 0.3;
const double _insertEnd = 0.8;

/// Connexion Xtream (US05) : compte, chaînes live, films (US06) et séries
/// (US07) dans drift, identifiants dans le coffre (RG6), guide `xmltv.php`
/// par [EpgImporter].
///
/// Un échec de la lecture des films ou des séries ne fait pas échouer
/// l'import : ceux déjà en base restent (décisions US06, US07).
///
/// Les chaînes passent par le même import que les M3U
/// ([DriftPlaylistImporter.run] : transaction unique, lots de 500, isolate
/// pour un gros catalogue) avec des URL de flux sans identifiants
/// (ADR 0002).
final class DriftXtreamImporter implements XtreamImporter {
  DriftXtreamImporter(
    this._db,
    this._api,
    this._vault,
    this._epg, {
    DriftPlaylistImporter? playlists,
    DateTime Function()? clock,
  }) : _playlists = playlists ?? DriftPlaylistImporter(_db, clock: clock),
       _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final XtreamApi _api;
  final SecureVault _vault;
  final EpgImporter _epg;
  final DriftPlaylistImporter _playlists;
  final DateTime Function() _clock;

  @override
  Future<ImportReport> importNewSource({
    required XtreamSourceDraft draft,
    required String untitledName,
    XtreamProgressListener? onProgress,
    ImportCancellation? cancellation,
  }) async {
    final credentials = draft.credentials;
    final headers = SourceHeaders(
      userAgent: draft.userAgent,
      referer: draft.referer,
    );
    final report = await _importChannels(
      server: draft.server,
      credentials: credentials,
      headers: headers,
      untitledName: untitledName,
      onProgress: onProgress,
      cancellation: cancellation,
      job: (catalog) => ImportJob(
        draft: NewSourceRow(
          name: draft.name,
          kind: SourceKind.xtream,
          url: xtreamServerUrl(draft.server),
          epgUrl: draft.epgUrl,
          userAgent: draft.userAgent,
          referer: draft.referer,
        ),
        untitledName: untitledName,
        vodGroupPrefixes: const [],
        importedAt: _clock().toUtc(),
        xtream: catalog,
      ),
    );
    try {
      await _vault.write(report.sourceId, credentials);
    } on VaultException catch (error) {
      // Sans identifiants, la source ne servirait à rien : on la retire.
      AppLog.warning('Ajout Xtream : coffre inaccessible', error: error);
      await (_db.delete(
        _db.sources,
      )..where((s) => s.id.equals(report.sourceId))).go();
      throw const PlaylistImportException(PlaylistImportFailure.vault);
    }
    return _withGuide(
      report,
      server: draft.server,
      credentials: credentials,
      epgUrl: draft.epgUrl,
      headers: headers,
      onProgress: onProgress,
      cancellation: cancellation,
    );
  }

  @override
  Future<ImportReport> refreshSource({
    required int sourceId,
    required String untitledName,
    XtreamProgressListener? onProgress,
    ImportCancellation? cancellation,
  }) async {
    final source = await (_db.select(
      _db.sources,
    )..where((s) => s.id.equals(sourceId))).getSingleOrNull();
    if (source == null) {
      throw const PlaylistImportException(PlaylistImportFailure.sourceMissing);
    }
    final server = normalizeXtreamServer(source.url);
    if (server == null) {
      throw const PlaylistImportException(PlaylistImportFailure.notXtream);
    }
    final SourceCredentials? credentials;
    try {
      credentials = await _vault.read(sourceId);
    } on VaultException catch (error) {
      AppLog.warning(
        'Rafraîchissement Xtream : coffre inaccessible',
        error: error,
      );
      throw const PlaylistImportException(PlaylistImportFailure.vault);
    }
    if (credentials == null) {
      throw const PlaylistImportException(
        PlaylistImportFailure.credentialsMissing,
      );
    }
    final headers = SourceHeaders(
      userAgent: source.userAgent,
      referer: source.referer,
    );
    final report = await _importChannels(
      server: server,
      credentials: credentials,
      headers: headers,
      untitledName: untitledName,
      onProgress: onProgress,
      cancellation: cancellation,
      job: (catalog) => ImportJob(
        refresh: RefreshTarget(sourceId),
        untitledName: untitledName,
        vodGroupPrefixes: const [],
        importedAt: _clock().toUtc(),
        xtream: catalog,
      ),
    );
    return _withGuide(
      report,
      server: server,
      credentials: credentials,
      epgUrl: source.epgUrl,
      headers: headers,
      onProgress: onProgress,
      cancellation: cancellation,
    );
  }

  /// Compte, catalogue, puis insertion des chaînes.
  Future<ImportReport> _importChannels({
    required Uri server,
    required SourceCredentials credentials,
    required SourceHeaders headers,
    required String untitledName,
    required ImportJob Function(XtreamCatalogJob catalog) job,
    XtreamProgressListener? onProgress,
    ImportCancellation? cancellation,
  }) async {
    final token = CancelToken();
    cancellation?.onCancel(token.cancel);

    onProgress?.call(const XtreamImportProgress(XtreamImportStep.account, 0));
    final account = await _api.account(
      server,
      credentials,
      headers: headers,
      cancelToken: token,
    );
    AppLog.info('Compte Xtream : ${account.status.name}');

    onProgress?.call(
      const XtreamImportProgress(XtreamImportStep.catalog, _accountEnd),
    );
    final categories = await _api.liveCategories(
      server,
      credentials,
      headers: headers,
      cancelToken: token,
    );
    final Uint8List streams = await _api.liveStreams(
      server,
      credentials,
      headers: headers,
      cancelToken: token,
      onReceiveProgress: (received, total) {
        if (total == null || total == 0) return;
        onProgress?.call(
          XtreamImportProgress(
            XtreamImportStep.catalog,
            _accountEnd +
                (_liveEnd - _accountEnd) * (received / total).clamp(0, 1),
          ),
        );
      },
    );
    if (cancellation?.isCancelled ?? false) {
      throw const PlaylistImportException(PlaylistImportFailure.cancelled);
    }
    onProgress?.call(
      const XtreamImportProgress(XtreamImportStep.catalog, _liveEnd),
    );
    final (vodCategories, vodStreams) = await _movies(
      server,
      credentials,
      headers: headers,
      token: token,
      onProgress: onProgress,
    );
    if (cancellation?.isCancelled ?? false) {
      throw const PlaylistImportException(PlaylistImportFailure.cancelled);
    }
    final (seriesCategories, seriesStreams) = await _series(
      server,
      credentials,
      headers: headers,
      token: token,
      onProgress: onProgress,
    );
    if (cancellation?.isCancelled ?? false) {
      throw const PlaylistImportException(PlaylistImportFailure.cancelled);
    }

    return _playlists.run(
      job(
        XtreamCatalogJob(
          categories: categories,
          extension: account.liveExtension,
          account: account,
          vodCategories: vodCategories,
          vodStreams: vodStreams,
          seriesCategories: seriesCategories,
          seriesStreams: seriesStreams,
        ),
      ),
      streams,
      (progress) {
        final (inserted, total) = switch (progress) {
          ImportParsed(:final total) => (0, total),
          ImportInserted(:final inserted, :final total) => (inserted, total),
          // Le guide Xtream a sa propre étape ([_withGuide]).
          ImportGuide() => (null, null),
        };
        if (inserted == null || total == null) return;
        onProgress?.call(
          XtreamImportProgress(
            XtreamImportStep.inserting,
            _catalogEnd +
                (_insertEnd - _catalogEnd) *
                    (total == 0 ? 1 : inserted / total),
            inserted: inserted,
            total: total,
          ),
        );
      },
    );
  }

  /// Catalogue des films (`get_vod_categories`, `get_vod_streams`) ;
  /// `(null, null)` en cas d'échec, sauf annulation, qui est relevée.
  Future<(Uint8List?, Uint8List?)> _movies(
    Uri server,
    SourceCredentials credentials, {
    required SourceHeaders headers,
    required CancelToken token,
    XtreamProgressListener? onProgress,
  }) async {
    try {
      final categories = await _api.vodCategories(
        server,
        credentials,
        headers: headers,
        cancelToken: token,
      );
      final streams = await _api.vodStreams(
        server,
        credentials,
        headers: headers,
        cancelToken: token,
        onReceiveProgress: (received, total) {
          if (total == null || total == 0) return;
          onProgress?.call(
            XtreamImportProgress(
              XtreamImportStep.catalog,
              _liveEnd +
                  (_moviesEnd - _liveEnd) * (received / total).clamp(0, 1),
            ),
          );
        },
      );
      return (categories, streams);
    } on PlaylistImportException catch (error) {
      if (error.failure == PlaylistImportFailure.cancelled) rethrow;
      AppLog.warning('Films Xtream indisponibles (${error.failure.name})');
      return (null, null);
    }
  }

  /// Catalogue des séries (`get_series_categories`, `get_series`, US07) ;
  /// `(null, null)` en cas d'échec, sauf annulation, qui est relevée.
  Future<(Uint8List?, Uint8List?)> _series(
    Uri server,
    SourceCredentials credentials, {
    required SourceHeaders headers,
    required CancelToken token,
    XtreamProgressListener? onProgress,
  }) async {
    try {
      final categories = await _api.seriesCategories(
        server,
        credentials,
        headers: headers,
        cancelToken: token,
      );
      final streams = await _api.series(
        server,
        credentials,
        headers: headers,
        cancelToken: token,
        onReceiveProgress: (received, total) {
          if (total == null || total == 0) return;
          onProgress?.call(
            XtreamImportProgress(
              XtreamImportStep.catalog,
              _moviesEnd +
                  (_catalogEnd - _moviesEnd) * (received / total).clamp(0, 1),
            ),
          );
        },
      );
      return (categories, streams);
    } on PlaylistImportException catch (error) {
      if (error.failure == PlaylistImportFailure.cancelled) rethrow;
      AppLog.warning('Séries Xtream indisponibles (${error.failure.name})');
      return (null, null);
    }
  }

  /// Importe le guide de la source : URL saisie, sinon `xmltv.php` ; rien
  /// pour un guide local. Un échec est noté dans le rapport, sans faire
  /// échouer l'import.
  Future<ImportReport> _withGuide(
    ImportReport report, {
    required Uri server,
    required SourceCredentials credentials,
    required String? epgUrl,
    required SourceHeaders headers,
    XtreamProgressListener? onProgress,
    ImportCancellation? cancellation,
  }) async {
    // Guide choisi sur l'appareil (US04) : importé à part, jamais relu ici.
    if (epgUrl != null && isLocalFileSourceUrl(epgUrl)) return report;
    final typed = epgUrl == null ? null : Uri.tryParse(epgUrl);
    final url = typed != null && typed.hasScheme
        ? typed
        : xtreamXmltvUrl(server, credentials);
    final cancelled = Completer<void>();
    cancellation?.onCancel(() {
      if (!cancelled.isCompleted) cancelled.complete();
    });
    onProgress?.call(
      const XtreamImportProgress(XtreamImportStep.guide, _insertEnd),
    );
    try {
      final programmes = await _epg.importForSource(
        sourceId: report.sourceId,
        url: url,
        userAgent: headers.userAgent,
        referer: headers.referer,
        secrets: [credentials.password, credentials.username],
        cancelled: cancelled.future,
        onProgress: (progress) {
          if (progress == null) return;
          onProgress?.call(
            XtreamImportProgress(
              XtreamImportStep.guide,
              _insertEnd + (1 - _insertEnd) * progress,
            ),
          );
        },
      );
      return report.withGuide(GuideOutcome.imported(programmes));
    } on EpgImportException catch (error) {
      AppLog.warning('Guide de la source indisponible', error: error);
      return report.withGuide(const GuideOutcome.failed());
    }
  }
}
