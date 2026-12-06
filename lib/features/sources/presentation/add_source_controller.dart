import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_log.dart';
import '../../epg/domain/epg_importer.dart';
import '../../epg/presentation/epg_providers.dart';
import '../domain/playlist_importer.dart';
import '../domain/playlist_loader.dart';
import '../domain/source_naming.dart';
import '../domain/xtream_importer.dart';
import '../domain/xtream_server.dart';
import 'sources_providers.dart';

/// Origine de la source, dans l'ordre des segments (PC-02, MO-02).
enum AddSourceMode { url, xtream, file }

/// Étape de l'ajout d'une source.
enum AddSourcePhase {
  idle,

  /// Lecture du compte Xtream.
  connecting,

  /// Téléchargement de la playlist M3U.
  downloading,

  /// Téléchargement du catalogue Xtream.
  catalog,
  reading,
  analysing,
  inserting,

  /// Téléchargement et lecture du guide (Xtream, `url-tvg`, fichier local).
  guide,
  done,
}

/// Demande d'ajout, validée par l'écran (URL bien formée, fichier choisi).
final class AddSourceRequest {
  const AddSourceRequest({
    required this.mode,
    required this.untitledName,
    this.name = '',
    this.url = '',
    this.file,
    this.epgUrl = '',
    this.guideFile,
    this.userAgent = '',
    this.referer = '',
    this.server = '',
    this.username = '',
    this.password = '',
  });

  final AddSourceMode mode;

  /// Nom saisi ; vide = nom proposé (hôte ou nom du fichier, suffixé s'il
  /// est pris).
  final String name;
  final String url;
  final PickedPlaylistFile? file;
  final String epgUrl;

  /// Guide XMLTV choisi sur l'appareil (US04), à la place de [epgUrl].
  final PickedGuideFile? guideFile;
  final String userAgent;
  final String referer;

  /// Compte Xtream (US05) : serveur saisi, identifiant et mot de passe.
  final String server;
  final String username;
  final String password;

  /// « Chaîne {n} », traduit.
  final String untitledName;

  @override
  String toString() => 'AddSourceRequest(${mode.name})';
}

/// État de l'écran d'ajout de source.
final class AddSourceState {
  const AddSourceState({
    this.phase = AddSourcePhase.idle,
    this.progress = 0,
    this.receivedBytes = 0,
    this.totalBytes,
    this.inserted = 0,
    this.total = 0,
    this.error,
    this.report,
    this.sourceName,
  });

  final AddSourcePhase phase;

  /// Avancement global de 0 à 1 : téléchargement jusqu'à 30 %, analyse,
  /// puis insertion de 35 à 100 %.
  final double progress;
  final int receivedBytes;

  /// Taille annoncée par le serveur ; `null` si inconnue.
  final int? totalBytes;
  final int inserted;
  final int total;

  /// Dernier échec, affiché sous le champ concerné.
  final PlaylistImportException? error;

  /// Rapport d'import, à l'étape [AddSourcePhase.done].
  final ImportReport? report;

  /// Nom retenu pour la source.
  final String? sourceName;

  /// Import en cours : formulaire remplacé par la progression.
  bool get busy => phase != AddSourcePhase.idle && phase != AddSourcePhase.done;

  /// Seuls les téléchargements s'annulent (décision US01) : l'analyse et
  /// l'insertion durent quelques secondes et vont jusqu'au bout.
  bool get cancellable =>
      phase == AddSourcePhase.downloading ||
      phase == AddSourcePhase.connecting ||
      phase == AddSourcePhase.catalog;
}

/// Part du téléchargement dans la barre de progression.
const double downloadShare = 0.3;

/// Début de l'insertion dans la barre de progression.
const double insertStart = 0.35;

/// Ajoute une source M3U (téléchargement ou lecture du fichier, puis import
/// dans la base, US01) ou un compte Xtream (US05).
class AddSourceController extends Notifier<AddSourceState> {
  PlaylistDownload? _download;
  ImportCancellation? _cancellation;

  @override
  AddSourceState build() {
    ref.onDispose(() {
      _download?.cancel();
      _cancellation?.cancel();
    });
    return const AddSourceState();
  }

  /// Lance l'ajout. Sans effet si un import est déjà en cours.
  Future<void> submit(AddSourceRequest request) async {
    if (state.busy) return;
    if (request.mode == AddSourceMode.xtream) return _submitXtream(request);
    final fromFile = request.mode == AddSourceMode.file;
    state = AddSourceState(
      phase: fromFile ? AddSourcePhase.reading : AddSourcePhase.downloading,
    );
    try {
      final name = await _sourceName(request);
      if (!ref.mounted) return;
      final bytes = fromFile ? await _read(request) : await _fetch(request);
      if (!ref.mounted) return;
      state = AddSourceState(
        phase: AddSourcePhase.analysing,
        progress: downloadShare,
        sourceName: name,
      );
      final report = await ref
          .read(playlistImporterProvider)
          .importNewSource(
            draft: M3uSourceDraft(
              name: name,
              url: fromFile
                  ? localFileSourceUrl(request.file!.name)
                  : request.url.trim(),
              epgUrl: _guideUrl(request),
              userAgent: _filled(request.userAgent),
              referer: _filled(request.referer),
            ),
            bytes: bytes,
            untitledName: request.untitledName,
            onProgress: (progress) => _onImportProgress(progress, name),
          )
          .then((report) => _withGuideFile(report, request, name));
      if (!ref.mounted) return;
      state = AddSourceState(
        phase: AddSourcePhase.done,
        progress: 1,
        inserted: report.channelCount,
        total: report.channelCount,
        report: report,
        sourceName: name,
      );
    } on PlaylistImportException catch (error) {
      if (!ref.mounted) return;
      state = AddSourceState(
        error: error.failure == PlaylistImportFailure.cancelled ? null : error,
      );
    } catch (error, stackTrace) {
      AppLog.error(
        'Ajout de source : échec inattendu',
        error: error,
        stackTrace: stackTrace,
      );
      if (!ref.mounted) return;
      state = const AddSourceState(
        error: PlaylistImportException(PlaylistImportFailure.storage),
      );
    } finally {
      _download = null;
    }
  }

  /// Connexion Xtream : compte, chaînes, coffre, guide (US05).
  Future<void> _submitXtream(AddSourceRequest request) async {
    state = const AddSourceState(phase: AddSourcePhase.connecting);
    final cancellation = _cancellation = ImportCancellation();
    try {
      final name = await _sourceName(request);
      if (!ref.mounted) return;
      final server = normalizeXtreamServer(request.server);
      if (server == null) {
        throw const PlaylistImportException(PlaylistImportFailure.notXtream);
      }
      final report = await ref
          .read(xtreamImporterProvider)
          .importNewSource(
            draft: XtreamSourceDraft(
              name: name,
              server: server,
              credentials: SourceCredentials(
                username: request.username.trim(),
                password: request.password,
              ),
              epgUrl: _guideUrl(request),
              userAgent: _filled(request.userAgent),
              referer: _filled(request.referer),
            ),
            untitledName: request.untitledName,
            cancellation: cancellation,
            onProgress: (progress) => _onXtreamProgress(progress, name),
          )
          .then((report) => _withGuideFile(report, request, name));
      if (!ref.mounted) return;
      state = AddSourceState(
        phase: AddSourcePhase.done,
        progress: 1,
        inserted: report.channelCount,
        total: report.channelCount,
        report: report,
        sourceName: name,
      );
    } on PlaylistImportException catch (error) {
      if (!ref.mounted) return;
      state = AddSourceState(
        error: error.failure == PlaylistImportFailure.cancelled ? null : error,
      );
    } catch (error, stackTrace) {
      AppLog.error(
        'Ajout Xtream : échec inattendu',
        error: error,
        stackTrace: stackTrace,
        secrets: [request.password, request.username],
      );
      if (!ref.mounted) return;
      state = const AddSourceState(
        error: PlaylistImportException(PlaylistImportFailure.storage),
      );
    } finally {
      _cancellation = null;
    }
  }

  void _onXtreamProgress(XtreamImportProgress progress, String name) {
    if (!ref.mounted || !state.busy) return;
    state = AddSourceState(
      phase: switch (progress.step) {
        XtreamImportStep.account => AddSourcePhase.connecting,
        XtreamImportStep.catalog => AddSourcePhase.catalog,
        XtreamImportStep.inserting => AddSourcePhase.inserting,
        XtreamImportStep.guide => AddSourcePhase.guide,
      },
      progress: progress.progress,
      inserted: progress.inserted,
      total: progress.total,
      sourceName: name,
    );
  }

  /// Importe le guide local de [request] (US04), une fois la source créée.
  /// Un échec est noté dans le rapport, sans faire échouer l'ajout.
  Future<ImportReport> _withGuideFile(
    ImportReport report,
    AddSourceRequest request,
    String name,
  ) async {
    final file = request.guideFile;
    if (file == null || !ref.mounted) return report;
    void guideProgress(double? progress) {
      if (!ref.mounted) return;
      state = AddSourceState(
        phase: AddSourcePhase.guide,
        progress: progress ?? state.progress,
        sourceName: name,
      );
    }

    guideProgress(0);
    try {
      final programmes = await ref
          .read(epgImporterProvider)
          .importFileForSource(
            sourceId: report.sourceId,
            path: file.path,
            onProgress: guideProgress,
          );
      return report.withGuide(GuideOutcome.imported(programmes));
    } on EpgImportException catch (error) {
      AppLog.warning('Guide local indisponible', error: error);
      return report.withGuide(const GuideOutcome.failed());
    }
  }

  /// Interrompt le téléchargement en cours.
  void cancel() {
    if (!state.cancellable) return;
    _download?.cancel();
    _cancellation?.cancel();
  }

  /// Efface l'erreur affichée (l'utilisateur corrige sa saisie).
  void clearError() {
    if (state.error != null && !state.busy) state = const AddSourceState();
  }

  Future<String> _sourceName(AddSourceRequest request) async {
    final repository = ref.read(sourceRepositoryProvider);
    final typed = request.name.trim();
    if (typed.isNotEmpty) {
      if (await repository.isNameTaken(typed)) {
        throw const PlaylistImportException(PlaylistImportFailure.nameTaken);
      }
      return typed;
    }
    final proposed = switch (request.mode) {
      AddSourceMode.file => proposedNameForFile(request.file!.name),
      AddSourceMode.url => proposedNameForUrl(request.url),
      AddSourceMode.xtream => proposedNameForXtream(request.server),
    };
    return repository.availableName(
      proposed ?? (request.mode == AddSourceMode.xtream ? 'Xtream' : 'M3U'),
    );
  }

  Future<Uint8List> _read(AddSourceRequest request) =>
      request.file!.readBytes();

  Future<Uint8List> _fetch(AddSourceRequest request) {
    final download = ref
        .read(playlistLoaderProvider)
        .download(
          Uri.parse(request.url.trim()),
          userAgent: _filled(request.userAgent),
          referer: _filled(request.referer),
          onProgress: _onDownloadProgress,
        );
    _download = download;
    return download.bytes;
  }

  void _onDownloadProgress(int received, int? total) {
    if (!ref.mounted || state.phase != AddSourcePhase.downloading) return;
    state = AddSourceState(
      phase: AddSourcePhase.downloading,
      progress: total == null ? 0 : downloadShare * received / total,
      receivedBytes: received,
      totalBytes: total,
    );
  }

  void _onImportProgress(ImportProgress progress, String name) {
    if (!ref.mounted) return;
    final (int inserted, int total) progressOf;
    switch (progress) {
      case ImportParsed(:final total):
        progressOf = (0, total);
      case ImportInserted(:final inserted, :final total):
        progressOf = (inserted, total);
      case ImportGuide():
        // Guide de la playlist (US04) : barre pleine, libellé du guide.
        state = AddSourceState(
          phase: AddSourcePhase.guide,
          progress: 1,
          sourceName: name,
        );
        return;
    }
    final (inserted, total) = progressOf;
    state = AddSourceState(
      phase: AddSourcePhase.inserting,
      progress: insertStart + (1 - insertStart) * inserted / total,
      inserted: inserted,
      total: total,
      sourceName: name,
    );
  }
}

/// Guide enregistré sur la source : le nom du fichier local choisi, sinon
/// l'URL saisie.
String? _guideUrl(AddSourceRequest request) {
  final file = request.guideFile;
  return file != null ? localFileSourceUrl(file.name) : _filled(request.epgUrl);
}

String? _filled(String value) {
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

final addSourceControllerProvider =
    NotifierProvider.autoDispose<AddSourceController, AddSourceState>(
      AddSourceController.new,
    );
