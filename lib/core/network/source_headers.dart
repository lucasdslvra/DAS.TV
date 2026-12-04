/// En-têtes HTTP d'une source ou d'une chaîne (`#EXTVLCOPT`), ou valeurs par
/// défaut des réglages (US15). Une valeur `null` ou vide n'impose rien.
final class SourceHeaders {
  const SourceHeaders({this.userAgent, this.referer});

  final String? userAgent;
  final String? referer;

  /// En-têtes de [override] (chaîne) quand ils sont renseignés, sinon ceux-ci
  /// (source).
  SourceHeaders overriddenBy(SourceHeaders? override) => SourceHeaders(
    userAgent: _filled(override?.userAgent) ?? userAgent,
    referer: _filled(override?.referer) ?? referer,
  );

  @override
  bool operator ==(Object other) =>
      other is SourceHeaders &&
      other.userAgent == userAgent &&
      other.referer == referer;

  @override
  int get hashCode => Object.hash(userAgent, referer);

  @override
  String toString() => 'SourceHeaders(userAgent: $userAgent, referer: …)';
}

/// [value] si elle contient autre chose que des espaces, sinon `null`.
String? _filled(String? value) =>
    value == null || value.trim().isEmpty ? null : value;
