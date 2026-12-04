/// Appelé après chaque lot inséré : [inserted] chaînes sur [total].
typedef ImportProgress = void Function(int inserted, int total);

/// Résultat d'un import : nombre de chaînes et durée de chaque étape.
final class ImportReport {
  const ImportReport({
    required this.channelCount,
    required this.parseDuration,
    required this.insertDuration,
  });

  final int channelCount;

  /// Parsing de la playlist (dans un isolate au-delà de 1 000 lignes).
  final Duration parseDuration;

  /// Insertion en base, par lots de 500.
  final Duration insertDuration;

  Duration get totalDuration => parseDuration + insertDuration;
}

/// Étape où un import a échoué.
enum ImportStage { parse, insert }

/// Échec d'un import. Ne porte ni URL ni erreur d'origine (ADR 0002) : le
/// détail, masqué, est dans le journal.
final class PlaylistImportException implements Exception {
  const PlaylistImportException(this.stage);

  final ImportStage stage;

  @override
  String toString() => 'PlaylistImportException(${stage.name})';
}

/// Importe le contenu d'une playlist M3U dans les chaînes d'une source.
abstract interface class PlaylistImporter {
  /// Lit [content] et insère ses chaînes dans la source [sourceId], tout ou
  /// rien. Lève [PlaylistImportException] en cas d'échec.
  Future<ImportReport> importM3u({
    required int sourceId,
    required String content,
    ImportProgress? onProgress,
  });
}
