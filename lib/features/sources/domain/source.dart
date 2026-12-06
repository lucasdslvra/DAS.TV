import 'source_naming.dart';

/// Type de source (RG1).
enum SourceType { m3u, xtream }

/// Source enregistrée, telle que l'écran Sources la montre (US11).
///
/// [url] est l'URL de la playlist telle quelle pour une M3U (ADR 0002) : elle
/// ne sert qu'au formulaire Modifier et au rafraîchissement, jamais à un
/// message ni à un journal.
final class Source {
  const Source({
    required this.id,
    required this.name,
    required this.type,
    required this.url,
    required this.active,
    required this.channelCount,
    this.epgUrl,
    this.userAgent,
    this.referer,
    this.updatedAt,
  });

  final int id;
  final String name;
  final SourceType type;
  final String url;
  final String? epgUrl;
  final String? userAgent;
  final String? referer;

  /// Dernier rafraîchissement réussi, en UTC (RG4).
  final DateTime? updatedAt;
  final bool active;

  /// Chaînes live importées.
  final int channelCount;

  /// Source issue d'un fichier local : pas de rafraîchissement automatique,
  /// « Rafraîchir » redemande le fichier.
  bool get isLocalFile => type == SourceType.m3u && isLocalFileSourceUrl(url);
}

/// Changements demandés par « Modifier » (US11). Les champs facultatifs
/// vides valent `null`.
final class SourceEdit {
  const SourceEdit({
    required this.name,
    required this.url,
    this.epgUrl,
    this.userAgent,
    this.referer,
  });

  final String name;
  final String url;
  final String? epgUrl;
  final String? userAgent;
  final String? referer;

  /// Vrai si l'enregistrement change ce que télécharge la source (URL ou
  /// en-têtes) : il faut alors la rafraîchir.
  bool changesDownload(Source source) =>
      url != source.url ||
      userAgent != source.userAgent ||
      referer != source.referer;
}

/// Nom déjà pris par une autre source (RG1).
final class SourceNameTakenException implements Exception {
  const SourceNameTakenException();

  @override
  String toString() => 'SourceNameTakenException';
}
