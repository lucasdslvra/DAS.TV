import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_log.dart';
import '../domain/default_guide.dart';
import '../domain/epg_importer.dart';
import 'epg_providers.dart';

/// Guide par défaut, vu par l'interface : état enregistré et mise à jour
/// en cours.
final class DefaultGuideState {
  const DefaultGuideState({
    this.status = DefaultGuideStatus.initial,
    this.loaded = false,
    this.updating = false,
    this.progress,
    this.waitingForWifi = false,
  });

  final DefaultGuideStatus status;

  /// [status] lu en base.
  final bool loaded;

  /// Mise à jour en cours (téléchargement puis lecture).
  final bool updating;

  /// Avancement de la mise à jour, de 0 à 1 ; `null` s'il est inconnu.
  final double? progress;

  /// Mise à jour due, en attente du Wi-Fi (téléphone, données mobiles non
  /// permises).
  final bool waitingForWifi;

  /// La proposition « Ajouter le guide par défaut ? » reste à faire.
  bool get shouldOffer => loaded && !status.enabled && !status.offered;

  DefaultGuideState copyWith({
    DefaultGuideStatus? status,
    bool? loaded,
    bool? updating,
    double? Function()? progress,
    bool? waitingForWifi,
  }) => DefaultGuideState(
    status: status ?? this.status,
    loaded: loaded ?? this.loaded,
    updating: updating ?? this.updating,
    progress: progress == null ? this.progress : progress(),
    waitingForWifi: waitingForWifi ?? this.waitingForWifi,
  );
}

final defaultGuideControllerProvider =
    NotifierProvider<DefaultGuideController, DefaultGuideState>(
      DefaultGuideController.new,
    );

/// Guide par défaut (US04, ADR 0026) : accord de l'utilisateur, mise à
/// jour quotidienne app ouverte, en Wi-Fi sur téléphone, retrait.
///
/// [start] le lance au démarrage, après le rafraîchissement des sources :
/// mise à jour si la dernière a plus de [defaultGuideMaxAge], puis
/// vérification toutes les [defaultGuideCheckInterval]. Une seule mise à
/// jour à la fois.
class DefaultGuideController extends Notifier<DefaultGuideState> {
  Timer? _timer;
  Future<void>? _running;
  Completer<void>? _cancel;
  Future<void>? _loading;

  /// Compte les demandes de relecture (nouvelle source, nouvelle adresse) :
  /// une demande arrivée pendant une mise à jour, que celle-ci n'a pas vue,
  /// en relance une autre à sa fin.
  int _staleMarks = 0;
  bool _rerun = false;

  @override
  DefaultGuideState build() {
    ref.onDispose(() {
      _timer?.cancel();
      _cancelRun();
    });
    return const DefaultGuideState();
  }

  DefaultGuideStore get _store => ref.read(defaultGuideStoreProvider);

  /// Lit l'état enregistré (une fois).
  Future<void> load() {
    if (!ref.mounted || state.loaded) return Future.value();
    return _loading ??= () async {
      final status = await _store.load();
      if (!ref.mounted) return;
      state = state.copyWith(status: status, loaded: true);
    }();
  }

  /// Démarrage de l'app : pays de l'appareil pour le rapprochement, mise à
  /// jour si elle est due, puis vérification régulière.
  Future<void> start() async {
    await load();
    if (!ref.mounted) return;
    await _store.saveCountry(ref.read(deviceCountryProvider)());
    if (!ref.mounted) return;
    _timer ??= Timer.periodic(
      defaultGuideCheckInterval,
      (_) => unawaited(updateIfDue()),
    );
    await updateIfDue();
  }

  /// Met à jour si la dernière mise à jour a plus de 24 h (ou si des
  /// chaînes sont arrivées), et si le réseau le permet.
  Future<void> updateIfDue() => _update(manual: false);

  /// « Mettre à jour maintenant » : sans attendre 24 h ni le Wi-Fi, que
  /// l'utilisateur vient de demander, et fichier relu même inchangé.
  Future<void> updateNow() => _update(manual: true);

  /// Accord de l'utilisateur : première mise à jour aussitôt que possible.
  Future<void> enable() async {
    await load();
    if (!ref.mounted) return;
    await _save(state.status.copyWith(enabled: true, offered: true));
    unawaited(updateIfDue());
  }

  /// « Plus tard » : la proposition n'est plus faite.
  Future<void> decline() async {
    await load();
    if (!ref.mounted) return;
    await _save(state.status.copyWith(offered: true));
  }

  /// Retire l'accord : mise à jour en cours abandonnée, guide par défaut
  /// effacé de l'appareil.
  Future<void> disable() async {
    await load();
    if (!ref.mounted) return;
    _cancelRun();
    await _save(
      state.status.copyWith(
        enabled: false,
        offered: true,
        etag: () => null,
        updatedAt: () => null,
        programmeCount: () => null,
        failure: () => null,
        stale: false,
      ),
    );
    await _clear();
  }

  /// Nouvelle adresse : relue à la prochaine mise à jour, lancée aussitôt.
  Future<void> setUrl(String url) async {
    await load();
    if (!ref.mounted) return;
    final trimmed = url.trim();
    final next = trimmed.isEmpty ? defaultGuideUrl : trimmed;
    if (next == state.status.url) return;
    _staleMarks++;
    await _save(
      state.status.copyWith(url: next, etag: () => null, stale: true),
    );
    unawaited(updateIfDue());
  }

  /// Mise à jour permise ou non hors Wi-Fi.
  Future<void> setMobileData(bool allowed) async {
    await load();
    if (!ref.mounted) return;
    await _save(state.status.copyWith(mobileData: allowed));
    if (allowed) unawaited(updateIfDue());
  }

  /// Une source vient d'être ajoutée : ses chaînes n'ont pas de programmes
  /// du guide par défaut, qui est relu même s'il n'a pas changé.
  Future<void> channelsChanged() async {
    await load();
    if (!ref.mounted) return;
    if (!state.status.enabled) return;
    _staleMarks++;
    await _save(state.status.copyWith(stale: true));
    unawaited(updateIfDue());
  }

  Future<void> _update({required bool manual}) {
    // Réservé avant toute attente : deux demandes simultanées (démarrage,
    // « Activer », nouvelle source) ne lancent jamais deux imports, qui se
    // disputeraient la base.
    if (_running case final running?) return running;
    final run = _checkAndRun(manual: manual);
    _running = run;
    return run.whenComplete(() {
      if (identical(_running, run)) _running = null;
      if (_rerun && ref.mounted) {
        _rerun = false;
        unawaited(updateIfDue());
      }
    });
  }

  Future<void> _checkAndRun({required bool manual}) async {
    await load();
    if (!ref.mounted || !state.status.enabled) return;
    final now = ref.read(clockProvider)();
    if (!manual && !state.status.isDue(now)) return;
    if (!manual && !state.status.mobileData) {
      final allowed = await ref.read(unmeteredNetworkCheckProvider)();
      if (!ref.mounted) return;
      if (!allowed) {
        state = state.copyWith(waitingForWifi: true);
        return;
      }
    }
    await _run(manual: manual);
  }

  Future<void> _run({required bool manual}) async {
    final status = state.status;
    final marks = _staleMarks;
    final url = Uri.tryParse(status.url);
    final cancel = _cancel = Completer<void>();
    state = state.copyWith(
      updating: true,
      progress: () => 0,
      waitingForWifi: false,
    );
    DefaultGuideStatus next;
    try {
      if (url == null || !(url.isScheme('http') || url.isScheme('https'))) {
        throw const EpgImportException(EpgImportFailure.download);
      }
      final result = await ref
          .read(epgImporterProvider)
          .importDefaultGuide(
            url: url,
            // Fichier relu même inchangé : demandé par l'utilisateur, chaînes
            // arrivées, ou dernière lecture sans aucun programme (rien à
            // garder d'elle).
            etag: manual || status.stale || (status.programmeCount ?? 0) == 0
                ? null
                : status.etag,
            cancelled: cancel.future,
            onProgress: (progress) {
              if (!ref.mounted || !state.updating) return;
              state = state.copyWith(
                progress: () => progress ?? state.progress,
              );
            },
          );
      final at = ref.read(clockProvider)().toUtc();
      next = switch (result) {
        DefaultGuideUnchanged() => status.copyWith(
          updatedAt: () => at,
          failure: () => null,
        ),
        DefaultGuideImported(:final programmes, :final etag) => status.copyWith(
          etag: () => etag,
          updatedAt: () => at,
          programmeCount: () => programmes,
          failure: () => null,
          stale: false,
        ),
      };
    } on EpgImportException catch (error) {
      AppLog.warning('Guide par défaut : mise à jour en échec', error: error);
      next = status.copyWith(failure: () => error.failure);
    } catch (error, stackTrace) {
      AppLog.error(
        'Guide par défaut : échec inattendu',
        error: error,
        stackTrace: stackTrace,
      );
      next = status.copyWith(failure: () => EpgImportFailure.storage);
    } finally {
      if (identical(_cancel, cancel)) _cancel = null;
      if (ref.mounted) {
        state = state.copyWith(updating: false, progress: () => null);
      }
    }
    if (!ref.mounted) return;
    if (!state.status.enabled) {
      // Retiré pendant la lecture : ce qui vient d'être importé part aussi.
      await _clear();
      return;
    }
    // Réglages changés pendant la mise à jour (adresse, données mobiles) :
    // gardés, seul le résultat est repris.
    final current = state.status;
    // Demande de relecture arrivée pendant la mise à jour : la liste des
    // chaînes lue au début ne la comprend pas, une autre mise à jour suit.
    final missed = _staleMarks != marks;
    if (missed) _rerun = true;
    await _save(
      current.copyWith(
        etag: () => next.etag,
        updatedAt: () => next.updatedAt,
        programmeCount: () => next.programmeCount,
        failure: () => next.failure,
        stale:
            missed ||
            current.url != status.url ||
            (current.stale && next.stale),
      ),
    );
  }

  void _cancelRun() {
    final cancel = _cancel;
    if (cancel != null && !cancel.isCompleted) cancel.complete();
    _cancel = null;
  }

  Future<void> _clear() async {
    try {
      await ref.read(epgImporterProvider).clearDefaultGuide();
    } catch (error, stackTrace) {
      AppLog.error(
        'Guide par défaut : retrait en échec',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _save(DefaultGuideStatus status) async {
    if (ref.mounted) state = state.copyWith(status: status);
    await _store.save(status);
  }
}
