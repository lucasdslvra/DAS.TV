/// Rapport de plantage local (ADR 0005), secrets déjà masqués.
final class CrashReport {
  const CrashReport({
    required this.id,
    required this.createdAt,
    required this.summary,
    required this.text,
  });

  /// Identifiant opaque (nom du fichier).
  final String id;

  /// Date du plantage, en UTC.
  final DateTime createdAt;

  /// Première ligne de l'erreur, pour la liste.
  final String summary;

  /// Rapport complet : version, système, erreur et pile.
  final String text;

  @override
  String toString() => 'CrashReport($id)';
}

/// Rapports de plantage gardés dans le dossier privé de l'app : les
/// [maxReports] derniers. L'app n'envoie rien d'elle-même.
abstract interface class CrashReportRepository {
  static const int maxReports = 5;

  /// Rapports, du plus récent au plus ancien.
  Future<List<CrashReport>> list();

  /// Écrit le rapport d'une erreur non rattrapée, URL et secrets masqués,
  /// puis supprime les plus anciens au-delà de [maxReports].
  Future<void> record(Object error, StackTrace? stackTrace);

  /// Supprime tous les rapports (réglage désactivé).
  Future<void> deleteAll();
}
