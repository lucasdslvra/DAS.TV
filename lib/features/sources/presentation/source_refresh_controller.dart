import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_log.dart';
import '../domain/playlist_importer.dart';
import '../domain/playlist_loader.dart';
import '../domain/refresh_policy.dart';
import '../domain/source.dart';
import '../domain/source_naming.dart';
import '../domain/xtream_importer.dart';
import 'add_source_controller.dart' show downloadShare, insertStart;
import 'sources_providers.dart';

/// État d'une source pendant ou après un rafraîchissement (US11). Une
/// source absente de l'état est au repos : « À jour » ou « Désactivée ».
sealed class SourceActivity {
  const SourceActivity();
}

/// En file d'attente ou en cours ; [progress] de 0 à 1.
final class SourceRefreshing extends SourceActivity {
  const SourceRefreshing([this.progress = 0]);

  final double progress;
}

/// Dernier rafraîchissement en échec : les chaînes déjà importées restent.
final class SourceFailed extends SourceActivity {
  const SourceFailed(this.error);

  final PlaylistImportException error;
}

/// Issue d'une demande de rafraîchissement, pour le toast de l'écran.
sealed class RefreshOutcome {
  const RefreshOutcome();
}

final class RefreshSucceeded extends RefreshOutcome {
  const RefreshSucceeded(this.sourceName, this.report);

  final String sourceName;
  final ImportReport report;
}

final class RefreshFailed extends RefreshOutcome {
  const RefreshFailed(this.error);

  final PlaylistImportException error;
}

/// Rien n'a été fait : sélecteur de fichier fermé, source supprimée entre
/// temps, ou déjà en cours de rafraîchissement.
final class RefreshSkipped extends RefreshOutcome {
  const RefreshSkipped();
}

/// Rafraîchit les sources (US11, RG4), une à la fois : une seule file pour
/// les demandes de l'utilisateur et les rafraîchissements du lancement,
/// pour limiter la charge réseau et base.
///
/// L'état (en cours, erreur) ne vit qu'en mémoire : au lancement suivant,
/// une source de plus de 24 h est de toute façon réessayée.
class SourceRefreshController extends Notifier<Map<int, SourceActivity>> {
  Future<void> _queue = Future.value();
  final Map<int, Future<RefreshOutcome>> _pending = {};
  int? _current;
  PlaylistDownload? _download;
  ImportCancellation? _cancellation;
  final Set<int> _forgotten = {};

  @override
  Map<int, SourceActivity> build() {
    ref.onDispose(() {
      _download?.cancel();
      _cancellation?.cancel();
    });
    return const {};
  }

  /// Rafraîchit [source] maintenant (« Rafraîchir », « Réessayer »).
  ///
  /// Une source issue d'un fichier local redemande le fichier ; fermer le
  /// sélecteur ne change rien. [untitledName] nomme les entrées sans nom
  /// (« Chaîne {n} »).
  Future<RefreshOutcome> refresh(
    Source source, {
    required String untitledName,
  }) async {
    final pending = _pending[source.id];
    if (pending != null) return const RefreshSkipped();
    PickedPlaylistFile? file;
    if (source.isLocalFile) {
      file = await ref.read(playlistFilePickerProvider)();
      if (file == null || !ref.mounted) return const RefreshSkipped();
    }
    return _enqueue(source, untitledName, file);
  }

  /// Rafraîchit en arrière-plan, l'une après l'autre, les sources actives
  /// mises à jour il y a plus de 24 h (RG4). Ne bloque pas l'appelant
  /// au-delà de la lecture de la liste.
  Future<void> refreshStale({
    required String untitledName,
    DateTime? now,
  }) async {
    final sources = await ref
        .read(sourceRepositoryProvider)
        .watchSources()
        .first;
    if (!ref.mounted) return;
    final stale = sourcesToRefreshAtStartup(
      sources,
      now ?? DateTime.now().toUtc(),
    );
    if (stale.isNotEmpty) {
      AppLog.info('Sources à rafraîchir au lancement : ${stale.length}');
    }
    for (final source in stale) {
      if (_pending.containsKey(source.id)) continue;
      unawaited(_enqueue(source, untitledName, null));
    }
  }

  /// Oublie [sourceId] (source supprimée) : son téléchargement s'arrête, sa
  /// demande en attente est abandonnée, son état disparaît.
  void forget(int sourceId) {
    _forgotten.add(sourceId);
    if (_current == sourceId) {
      _download?.cancel();
      _cancellation?.cancel();
    }
    _set(sourceId, null);
  }

  Future<RefreshOutcome> _enqueue(
    Source source,
    String untitledName,
    PickedPlaylistFile? file,
  ) {
    _forgotten.remove(source.id);
    _set(source.id, const SourceRefreshing());
    final outcome = _queue.then((_) => _run(source.id, untitledName, file));
    _pending[source.id] = outcome;
    _queue = outcome.then((_) {});
    return outcome;
  }

  Future<RefreshOutcome> _run(
    int sourceId,
    String untitledName,
    PickedPlaylistFile? file,
  ) async {
    try {
      if (!ref.mounted || _forgotten.contains(sourceId)) {
        return const RefreshSkipped();
      }
      // Relue au dernier moment : « Modifier » a pu changer l'URL entre
      // temps, ou la suppression l'avoir retirée.
      final source = await ref.read(sourceRepositoryProvider).find(sourceId);
      if (source == null || !ref.mounted) return const RefreshSkipped();
      _current = sourceId;
      if (source.isXtream) {
        final report = await _refreshXtream(source, untitledName);
        _set(sourceId, null);
        return RefreshSucceeded(source.name, report);
      }
      final bytes = file != null
          ? await file.readBytes()
          : await _fetch(source);
      if (!ref.mounted || _forgotten.contains(sourceId)) {
        return const RefreshSkipped();
      }
      _set(sourceId, const SourceRefreshing(downloadShare));
      final report = await ref
          .read(playlistImporterProvider)
          .refreshSource(
            sourceId: sourceId,
            bytes: bytes,
            untitledName: untitledName,
            url: file == null ? null : localFileSourceUrl(file.name),
            onProgress: (progress) => _onImportProgress(sourceId, progress),
          );
      _set(sourceId, null);
      return RefreshSucceeded(source.name, report);
    } on PlaylistImportException catch (error) {
      final gone =
          error.failure == PlaylistImportFailure.sourceMissing ||
          _forgotten.contains(sourceId);
      if (gone) {
        _set(sourceId, null);
        return const RefreshSkipped();
      }
      // Hors ligne ou serveur en panne : les chaînes restent, la source
      // passe en erreur.
      _set(sourceId, SourceFailed(error));
      return RefreshFailed(error);
    } catch (error, stackTrace) {
      AppLog.error(
        'Rafraîchissement de la source : échec inattendu',
        error: error,
        stackTrace: stackTrace,
      );
      const failure = PlaylistImportException(PlaylistImportFailure.storage);
      _set(sourceId, const SourceFailed(failure));
      return const RefreshFailed(failure);
    } finally {
      _current = null;
      _download = null;
      _cancellation = null;
      _pending.removeWhere((id, _) => id == sourceId);
    }
  }

  /// Compte, chaînes et guide d'une source Xtream (US05).
  Future<ImportReport> _refreshXtream(Source source, String untitledName) {
    final cancellation = _cancellation = ImportCancellation();
    return ref
        .read(xtreamImporterProvider)
        .refreshSource(
          sourceId: source.id,
          untitledName: untitledName,
          cancellation: cancellation,
          onProgress: (progress) {
            if (_forgotten.contains(source.id)) return;
            _set(source.id, SourceRefreshing(progress.progress));
          },
        );
  }

  Future<Uint8List> _fetch(Source source) {
    final download = ref
        .read(playlistLoaderProvider)
        .download(
          Uri.parse(source.url),
          userAgent: source.userAgent,
          referer: source.referer,
          onProgress: (received, total) {
            if (total == null || total == 0) return;
            _set(source.id, SourceRefreshing(downloadShare * received / total));
          },
        );
    _download = download;
    return download.bytes;
  }

  void _onImportProgress(int sourceId, ImportProgress progress) {
    final (inserted, total) = switch (progress) {
      ImportParsed(:final total) => (0, total),
      ImportInserted(:final inserted, :final total) => (inserted, total),
    };
    if (total == 0) return;
    _set(
      sourceId,
      SourceRefreshing(insertStart + (1 - insertStart) * inserted / total),
    );
  }

  void _set(int sourceId, SourceActivity? activity) {
    if (!ref.mounted) return;
    final next = {...state};
    if (activity == null) {
      if (!next.containsKey(sourceId)) return;
      next.remove(sourceId);
    } else {
      next[sourceId] = activity;
    }
    state = next;
  }
}

/// Rafraîchissements en cours et erreurs, pour toute l'app : ceux du
/// lancement continuent quel que soit l'écran affiché.
final sourceRefreshControllerProvider =
    NotifierProvider<SourceRefreshController, Map<int, SourceActivity>>(
      SourceRefreshController.new,
    );
