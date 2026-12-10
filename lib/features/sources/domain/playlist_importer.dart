import 'dart:typed_data';

/// Étape d'un import en cours, pour la barre de progression.
sealed class ImportProgress {
  const ImportProgress();
}

/// Playlist lue : [total] chaînes live à insérer.
final class ImportParsed extends ImportProgress {
  const ImportParsed(this.total);

  final int total;
}

/// [inserted] chaînes insérées sur [total], après chaque lot.
final class ImportInserted extends ImportProgress {
  const ImportInserted(this.inserted, this.total);

  final int inserted;
  final int total;
}

/// Guide de la playlist en cours d'import (`url-tvg` ou URL saisie, US04) :
/// [progress] de 0 à 1, `null` si la taille n'est pas annoncée. Jamais émis
/// depuis l'isolate d'import.
final class ImportGuide extends ImportProgress {
  const ImportGuide(this.progress);

  final double? progress;
}

typedef ImportProgressListener = void Function(ImportProgress progress);

/// Source M3U à créer (RG1). Les champs facultatifs vides valent `null`.
final class M3uSourceDraft {
  const M3uSourceDraft({
    required this.name,
    required this.url,
    this.epgUrl,
    this.userAgent,
    this.referer,
  });

  /// Nom unique, sans tenir compte de la casse.
  final String name;

  /// URL de la playlist telle quelle (ADR 0002), ou `file://<nom>` pour un
  /// fichier local.
  final String url;

  /// URL du guide saisie ; à défaut, celle de l'en-tête `#EXTM3U`.
  final String? epgUrl;
  final String? userAgent;
  final String? referer;
}

/// Résultat d'un import.
final class ImportReport {
  const ImportReport({
    required this.sourceId,
    required this.channelCount,
    this.movieCount = 0,
    this.hiddenEpisodeCount = 0,
    this.ignoredCount = 0,
    this.duplicateCount = 0,
    this.epgUrl,
    this.parseDuration = Duration.zero,
    this.insertDuration = Duration.zero,
    this.guide,
  });

  final int sourceId;

  /// Chaînes live importées.
  final int channelCount;

  /// Films importés (US06).
  final int movieCount;

  /// Épisodes de série (RG8) non importés avant US07.
  final int hiddenEpisodeCount;

  /// Entrées sans URL valide.
  final int ignoredCount;

  /// URL de flux déjà vues plus haut dans la playlist (RG2).
  final int duplicateCount;

  /// URL du guide enregistrée sur la source.
  final String? epgUrl;

  /// Décodage et parsing de la playlist.
  final Duration parseDuration;

  /// Insertion en base, par lots de 500.
  final Duration insertDuration;

  Duration get totalDuration => parseDuration + insertDuration;

  /// Guide importé avec la source (Xtream US05, M3U US04) ; `null` : pas de guide
  /// demandé.
  final GuideOutcome? guide;

  /// Copie avec le résultat du guide.
  ImportReport withGuide(GuideOutcome guide) => ImportReport(
    sourceId: sourceId,
    channelCount: channelCount,
    movieCount: movieCount,
    hiddenEpisodeCount: hiddenEpisodeCount,
    ignoredCount: ignoredCount,
    duplicateCount: duplicateCount,
    epgUrl: epgUrl,
    parseDuration: parseDuration,
    insertDuration: insertDuration,
    guide: guide,
  );

  /// Entrées écartées, affichées « N entrées ignorées » : sans URL et
  /// doublons.
  int get skippedCount => ignoredCount + duplicateCount;
}

/// Issue de l'import du guide d'une source : un échec ne fait pas échouer
/// l'ajout ni le rafraîchissement (décision US05).
final class GuideOutcome {
  const GuideOutcome.imported(int this.programmeCount);
  const GuideOutcome.failed() : programmeCount = null;

  /// Programmes gardés ; `null` : guide indisponible.
  final int? programmeCount;

  bool get failed => programmeCount == null;
}

/// Raison d'un échec d'ajout de source, pour choisir le message affiché.
enum PlaylistImportFailure {
  /// Délai dépassé, hôte injoignable, connexion refusée ou coupée.
  unreachable,

  /// HTTP 401 ou 403.
  accessDenied,

  /// HTTP 404 ou 410.
  notFound,

  /// Autre réponse HTTP hors 2xx ([PlaylistImportException.statusCode]).
  serverError,

  /// Certificat TLS refusé.
  badCertificate,

  /// Téléchargement annulé par l'utilisateur.
  cancelled,

  /// Fichier local illisible.
  unreadableFile,

  /// Contenu sans en-tête `#EXTM3U` ni entrée `#EXTINF`.
  notM3u,

  /// Aucune entrée exploitable.
  empty,

  /// Seulement des épisodes de séries, masqués jusqu'à US07.
  onlyVod,

  /// Nom de source déjà pris (RG1).
  nameTaken,

  /// Source supprimée pendant son rafraîchissement (US11).
  sourceMissing,

  /// Identifiants Xtream refusés par le serveur
  /// ([PlaylistImportException.serverMessage] : son message, s'il en donne
  /// un).
  rejected,

  /// Le serveur ne répond pas comme un serveur Xtream Codes.
  notXtream,

  /// Identifiants Xtream absents du coffre (restauration, changement
  /// d'appareil) : à ressaisir dans « Modifier ».
  credentialsMissing,

  /// Coffre du système inaccessible (trousseau verrouillé…).
  vault,

  /// Échec de l'écriture en base ou autre erreur inattendue.
  storage,
}

/// Échec d'un ajout de source. Ne porte ni URL ni erreur d'origine
/// (ADR 0002) : le détail, masqué, est dans le journal.
final class PlaylistImportException implements Exception {
  const PlaylistImportException(
    this.failure, {
    this.statusCode,
    this.serverMessage,
  });

  final PlaylistImportFailure failure;

  /// Message du serveur Xtream pour [PlaylistImportFailure.rejected], déjà
  /// masqué (identifiants, URL) ; affiché tel quel, jamais journalisé.
  final String? serverMessage;

  /// Code HTTP, pour [PlaylistImportFailure.serverError],
  /// [PlaylistImportFailure.accessDenied] et [PlaylistImportFailure.notFound].
  final int? statusCode;

  @override
  String toString() => [
    'PlaylistImportException(${failure.name}',
    if (statusCode != null) ', $statusCode',
    ')',
  ].join();
}

/// Importe une playlist M3U dans une nouvelle source, ou rafraîchit une
/// source existante.
abstract interface class PlaylistImporter {
  /// Crée la source [draft] et y insère les chaînes live et les films de
  /// [bytes] (US06), tout ou rien. [untitledName] nomme une entrée sans titre ni `tvg-name` ni
  /// `tvg-id` : `{n}` y est remplacé par sa position (« Chaîne {n} »).
  ///
  /// Le guide de la source (URL saisie, sinon `url-tvg`) est importé
  /// ensuite (US04) ; son échec est noté dans [ImportReport.guide] sans
  /// faire échouer l'ajout.
  ///
  /// Lève [PlaylistImportException].
  Future<ImportReport> importNewSource({
    required M3uSourceDraft draft,
    required Uint8List bytes,
    required String untitledName,
    ImportProgressListener? onProgress,
  });

  /// Remplace les chaînes de la source [sourceId] par celles de [bytes],
  /// tout ou rien (US11, RG4) : favoris et historique, sur la clé stable
  /// source + URL, sont conservés. Met à jour `maj_le`, et l'URL de la
  /// source si [url] est donnée (fichier local choisi de nouveau). L'URL du
  /// guide saisie est gardée ; à défaut, celle de l'en-tête `#EXTM3U`. Le
  /// guide est ensuite réimporté, comme pour [importNewSource].
  ///
  /// Lève [PlaylistImportException] ; en cas d'échec, les chaînes déjà
  /// importées restent.
  Future<ImportReport> refreshSource({
    required int sourceId,
    required Uint8List bytes,
    required String untitledName,
    String? url,
    ImportProgressListener? onProgress,
  });
}
