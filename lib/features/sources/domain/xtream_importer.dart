import '../../../core/security/source_credentials.dart';
import 'playlist_importer.dart';

export '../../../core/security/source_credentials.dart';

/// Source Xtream à créer (RG1, RG6). Les champs facultatifs vides valent
/// `null`.
final class XtreamSourceDraft {
  const XtreamSourceDraft({
    required this.name,
    required this.server,
    required this.credentials,
    this.epgUrl,
    this.userAgent,
    this.referer,
  });

  /// Nom unique, sans tenir compte de la casse.
  final String name;

  /// Serveur normalisé (`normalizeXtreamServer`), sans identifiants.
  final Uri server;

  /// Rangés dans le coffre, jamais en base (RG6).
  final SourceCredentials credentials;

  /// URL du guide saisie ; `null` : `xmltv.php` du serveur.
  final String? epgUrl;
  final String? userAgent;
  final String? referer;

  @override
  String toString() => 'XtreamSourceDraft($name)';
}

/// Étape d'un import Xtream, pour la barre de progression.
enum XtreamImportStep {
  /// Lecture du compte (`player_api.php`).
  account,

  /// Téléchargement des catégories et des chaînes.
  catalog,

  /// Insertion des chaînes en base.
  inserting,

  /// Téléchargement et lecture du guide (`xmltv.php`).
  guide,
}

/// Avancement d'un import Xtream : [step] et avancement global de 0 à 1.
/// [inserted] et [total] renseignés pendant l'insertion.
final class XtreamImportProgress {
  const XtreamImportProgress(
    this.step,
    this.progress, {
    this.inserted = 0,
    this.total = 0,
  });

  final XtreamImportStep step;
  final double progress;
  final int inserted;
  final int total;
}

typedef XtreamProgressListener = void Function(XtreamImportProgress progress);

/// Demande d'arrêt d'un import en cours, transmise par la présentation.
final class ImportCancellation {
  bool _cancelled = false;
  final List<void Function()> _listeners = [];

  bool get isCancelled => _cancelled;

  /// Arrête les téléchargements en cours : l'import échoue avec
  /// `PlaylistImportFailure.cancelled`. Sans effet la deuxième fois.
  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    for (final listener in [..._listeners]) {
      listener();
    }
    _listeners.clear();
  }

  /// [listener] est appelé à l'annulation, tout de suite si elle a déjà eu
  /// lieu.
  void onCancel(void Function() listener) {
    if (_cancelled) {
      listener();
    } else {
      _listeners.add(listener);
    }
  }
}

/// Connexion à un compte Xtream (US05) : compte, chaînes live et guide.
abstract interface class XtreamImporter {
  /// Vérifie les identifiants, crée la source, y insère les chaînes live,
  /// range les identifiants dans le coffre, puis importe le guide.
  ///
  /// Lève [PlaylistImportException] : `rejected` avec le message du serveur,
  /// `notXtream`, `nameTaken`, `vault`, ou un échec réseau. Un guide en échec
  /// ne fait pas échouer l'import ([ImportReport.guide]).
  Future<ImportReport> importNewSource({
    required XtreamSourceDraft draft,
    required String untitledName,
    XtreamProgressListener? onProgress,
    ImportCancellation? cancellation,
  });

  /// Relit le compte, remplace les chaînes de la source (favoris et
  /// historique conservés, RG4) et réimporte le guide.
  ///
  /// Lève [PlaylistImportException] (`credentialsMissing` si le coffre n'a
  /// plus les identifiants).
  Future<ImportReport> refreshSource({
    required int sourceId,
    required String untitledName,
    XtreamProgressListener? onProgress,
    ImportCancellation? cancellation,
  });
}
