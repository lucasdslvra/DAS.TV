import 'app_release.dart';
import 'settings_repository.dart';

export 'app_release.dart';

/// Dernière release publiée (US17).
abstract interface class ReleaseSource {
  /// Release la plus récente ; lève une exception hors ligne, en cas
  /// d'erreur du serveur ou de réponse illisible.
  Future<AppRelease> latest();
}

/// Résultat d'une vérification des mises à jour.
sealed class UpdateCheckResult {
  const UpdateCheckResult();
}

/// Une version plus récente que [current] est publiée.
final class UpdateAvailable extends UpdateCheckResult {
  const UpdateAvailable({required this.release, required this.current});

  final AppRelease release;
  final AppVersion current;
}

/// L'app est à jour.
final class UpToDate extends UpdateCheckResult {
  const UpToDate(this.current);

  final AppVersion current;
}

/// Hors ligne, erreur du serveur ou réponse illisible.
final class UpdateCheckFailed extends UpdateCheckResult {
  const UpdateCheckFailed(this.error);

  final Object error;
}

/// Vérification du démarrage sautée : la précédente date de moins de
/// [UpdateChecker.interval].
final class UpdateCheckSkipped extends UpdateCheckResult {
  const UpdateCheckSkipped();
}

/// Vérifie si une version plus récente que [current] est publiée (US17) :
/// au démarrage au plus une fois par [interval], ou à la demande
/// (Réglages).
final class UpdateChecker {
  UpdateChecker({
    required this._source,
    required this._store,
    required this.current,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// Écart minimal entre deux vérifications au démarrage.
  static const Duration interval = Duration(hours: 24);

  final ReleaseSource _source;
  final SettingsRepository _store;
  final DateTime Function() _clock;

  /// Version installée.
  final AppVersion current;

  /// Vérification du démarrage : sautée si la précédente, réussie ou non,
  /// date de moins de [interval]. Une date dans le futur (horloge reculée)
  /// ne bloque pas.
  Future<UpdateCheckResult> checkAtStartup() async {
    final now = _clock().toUtc();
    DateTime? last;
    try {
      last = await _store.lastUpdateCheck();
    } on Object {
      last = null;
    }
    if (last != null && !last.isAfter(now) && now.difference(last) < interval) {
      return const UpdateCheckSkipped();
    }
    return checkNow();
  }

  /// Vérification immédiate. La date est enregistrée avant la requête :
  /// hors ligne, la suivante attend aussi [interval].
  Future<UpdateCheckResult> checkNow() async {
    try {
      await _store.saveLastUpdateCheck(_clock().toUtc());
    } on Object {
      // Date non enregistrée : la vérification a lieu quand même.
    }
    final AppRelease release;
    try {
      release = await _source.latest();
    } on Object catch (error) {
      return UpdateCheckFailed(error);
    }
    return release.version > current
        ? UpdateAvailable(release: release, current: current)
        : UpToDate(current);
  }
}
