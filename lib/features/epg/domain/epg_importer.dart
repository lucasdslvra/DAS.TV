/// Raison d'un échec d'import de guide.
enum EpgImportFailure {
  /// Téléchargement impossible (réseau, HTTP hors 2xx, annulation).
  download,

  /// Contenu illisible : ni XMLTV ni XMLTV compressé, aucun programme lu.
  invalid,

  /// Source supprimée entre temps, ou écriture en base impossible.
  storage,
}

/// Échec d'un import de guide. Ne porte ni URL ni erreur d'origine
/// (ADR 0002).
final class EpgImportException implements Exception {
  const EpgImportException(this.failure);

  final EpgImportFailure failure;

  @override
  String toString() => 'EpgImportException(${failure.name})';
}

/// Avancement du téléchargement du guide, de 0 à 1 ; `null` si le serveur
/// n'en annonce pas la taille.
typedef EpgProgressListener = void Function(double? progress);

/// Guide XMLTV d'une source (`xmltv.php` Xtream ou URL saisie, US05) :
/// téléchargé, lu dans un isolate, filtré sur les chaînes de la source et
/// rangé en base, à la place du guide précédent de cette source.
abstract interface class EpgImporter {
  /// Importe le guide de [url] pour la source [sourceId] et renvoie le
  /// nombre de programmes gardés (veille, jour et 2 jours suivants, RG5).
  ///
  /// [url] peut contenir des identifiants : elle n'est jamais journalisée ;
  /// [secrets] sont masqués dans tout journal. [cancelled] interrompt le
  /// téléchargement quand il se termine.
  ///
  /// Lève [EpgImportException] ; le guide précédent reste alors en place.
  Future<int> importForSource({
    required int sourceId,
    required Uri url,
    String? userAgent,
    String? referer,
    Iterable<String> secrets = const [],
    Future<void>? cancelled,
    EpgProgressListener? onProgress,
  });
}
