import 'source_naming.dart';
import 'xtream_account.dart';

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
    this.accountStatus,
    this.expiresAt,
    this.maxConnections,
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

  /// Compte Xtream (US05), relu à chaque rafraîchissement ; `null` pour une
  /// M3U.
  final XtreamAccountStatus? accountStatus;

  /// Date d'expiration du compte Xtream, en UTC.
  final DateTime? expiresAt;

  /// Connexions simultanées du compte Xtream.
  final int? maxConnections;

  bool get isXtream => type == SourceType.xtream;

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
    this.username,
    this.newPassword,
  });

  final String name;

  /// URL de la playlist, ou serveur Xtream normalisé.
  final String url;
  final String? epgUrl;
  final String? userAgent;
  final String? referer;

  /// Identifiant Xtream à ranger dans le coffre (US05) ; `null` : pas de
  /// changement d'identifiants.
  final String? username;

  /// Nouveau mot de passe Xtream ; `null` : celui du coffre est gardé.
  final String? newPassword;

  /// Vrai si l'enregistrement change ce que télécharge la source (URL,
  /// en-têtes ou identifiants Xtream différents de [currentUsername]) : il
  /// faut alors la rafraîchir.
  bool changesDownload(Source source, {String? currentUsername}) =>
      url != source.url ||
      userAgent != source.userAgent ||
      referer != source.referer ||
      (username != null && username != currentUsername) ||
      newPassword != null;

  @override
  String toString() => 'SourceEdit($name)';
}

/// Nom déjà pris par une autre source (RG1).
final class SourceNameTakenException implements Exception {
  const SourceNameTakenException();

  @override
  String toString() => 'SourceNameTakenException';
}
