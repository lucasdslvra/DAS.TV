/// Statut d'un compte Xtream, tel que `player_api.php` le renvoie.
enum XtreamAccountStatus {
  active,
  expired,
  banned,
  disabled,

  /// Valeur inconnue : rien de particulier n'est affiché.
  other;

  /// Statut écrit par le serveur (`Active`, `Expired`, `Banned`,
  /// `Disabled`), sans tenir compte de la casse.
  static XtreamAccountStatus parse(String? value) =>
      switch (value?.trim().toLowerCase()) {
        'active' => active,
        'expired' => expired,
        'banned' => banned,
        'disabled' => disabled,
        _ => other,
      };

  /// Nom stocké dans `sources.statut_compte` ; inverse de [fromStored].
  String get stored => name;

  static XtreamAccountStatus? fromStored(String? value) => value == null
      ? null
      : XtreamAccountStatus.values.where((s) => s.name == value).firstOrNull ??
            other;
}

/// Compte Xtream, relu à chaque connexion et chaque rafraîchissement
/// (US05). Ne porte ni l'identifiant ni le mot de passe.
final class XtreamAccount {
  const XtreamAccount({
    required this.status,
    this.expiresAt,
    this.maxConnections,
    this.outputFormats = const [],
  });

  final XtreamAccountStatus status;

  /// Date d'expiration en UTC ; `null` : sans expiration annoncée.
  final DateTime? expiresAt;

  /// Connexions simultanées permises ; `null` si le serveur ne le dit pas.
  final int? maxConnections;

  /// Formats de flux autorisés (`ts`, `m3u8`, `rtmp`), en minuscules.
  final List<String> outputFormats;

  /// Extension des URL de flux live : `ts`, sauf si le serveur ne
  /// l'autorise pas et autorise `m3u8` (décision US05). Fixée à l'import,
  /// pour que la clé stable source + URL ne change pas.
  String get liveExtension =>
      !outputFormats.contains('ts') && outputFormats.contains('m3u8')
      ? 'm3u8'
      : 'ts';

  @override
  String toString() => 'XtreamAccount(${status.name})';
}

/// Seuil sous lequel la date d'expiration s'affiche en `warning` (fiche
/// Carte source).
const Duration expiryWarningDelay = Duration(days: 7);

/// Ce que la fiche de la source montre du compte.
enum AccountExpiry {
  /// Aucune date annoncée : rien.
  none,

  /// Plus de 7 jours : la date, en méta.
  later,

  /// Moins de 7 jours : badge `warning`.
  soon,

  /// Date passée, ou statut « Expired » : badge `danger`.
  expired,
}

/// Classe la date d'expiration de [expiresAt] (et le statut) par rapport à
/// [now].
AccountExpiry accountExpiry({
  required DateTime? expiresAt,
  required XtreamAccountStatus? status,
  required DateTime now,
}) {
  if (status == XtreamAccountStatus.expired) return AccountExpiry.expired;
  if (expiresAt == null) return AccountExpiry.none;
  final left = expiresAt.toUtc().difference(now.toUtc());
  if (left <= Duration.zero) return AccountExpiry.expired;
  if (left < expiryWarningDelay) return AccountExpiry.soon;
  return AccountExpiry.later;
}
