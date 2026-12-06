import 'default_guide.dart';

export 'default_guide.dart'
    show DefaultGuideImport, DefaultGuideImported, DefaultGuideUnchanged;

/// Raison d'un échec d'import de guide.
enum EpgImportFailure {
  /// Téléchargement impossible (réseau, HTTP hors 2xx, annulation).
  download,

  /// Contenu illisible : ni XMLTV ni XMLTV compressé, aucun programme lu.
  invalid,

  /// Source supprimée entre temps, ou écriture en base impossible.
  storage,

  /// Fichier local introuvable ou illisible (guide choisi sur l'appareil).
  unreadable,
}

/// Échec d'un import de guide. Ne porte ni URL ni erreur d'origine
/// (ADR 0002).
final class EpgImportException implements Exception {
  const EpgImportException(this.failure);

  final EpgImportFailure failure;

  @override
  String toString() => 'EpgImportException(${failure.name})';
}

/// Avancement du téléchargement (ou de la lecture d'un fichier local) du
/// guide, de 0 à 1 ; `null` si le serveur n'en annonce pas la taille.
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

  /// Importe le guide du fichier XMLTV local [path] (`.xml` ou `.xml.gz`)
  /// pour la source [sourceId], comme [importForSource] mais sans
  /// téléchargement : le fichier est lu sur place, jamais copié ni gardé.
  ///
  /// Lève [EpgImportException] ([EpgImportFailure.unreadable] si le
  /// fichier ne s'ouvre pas) ; le guide précédent reste alors en place.
  Future<int> importFileForSource({
    required int sourceId,
    required String path,
    EpgProgressListener? onProgress,
  });

  /// Importe le guide par défaut de [url] (US04, ADR 0026), en repli pour
  /// les chaînes de toutes les sources qui n'ont pas de guide propre ; il
  /// remplace le guide par défaut précédent.
  ///
  /// Avec [etag], rend [DefaultGuideUnchanged] si le fichier n'a pas
  /// changé. Le fichier téléchargé est supprimé après lecture. Lève
  /// [EpgImportException] ; l'ancien guide reste alors en place.
  Future<DefaultGuideImport> importDefaultGuide({
    required Uri url,
    String? etag,
    Future<void>? cancelled,
    EpgProgressListener? onProgress,
  });

  /// Retire le guide par défaut (chaînes de guide et programmes) et
  /// rapproche de nouveau les chaînes.
  Future<void> clearDefaultGuide();

  /// Supprime les fichiers de guide temporaires laissés par un import
  /// interrompu (arrêt brutal de l'app).
  Future<void> deleteTemporaryFiles();
}

/// Fichier XMLTV choisi sur l'appareil (guide local, US04) : son nom, pour
/// l'affichage, et son chemin, lu le temps de l'import.
final class PickedGuideFile {
  const PickedGuideFile({required this.name, required this.path});

  final String name;
  final String path;

  @override
  String toString() => 'PickedGuideFile($name)';
}

/// Ouvre le sélecteur de fichiers ; `null` si l'utilisateur le ferme.
typedef GuideFilePicker = Future<PickedGuideFile?> Function();
