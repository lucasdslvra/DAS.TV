/// Cause d'un échec de lecture.
enum PlayerFailureKind {
  /// Flux injoignable ou coupé, reconnexions épuisées.
  network,

  /// Format ou codec non pris en charge (flux DRM, RTMP…).
  unsupported,

  /// Identifiants Xtream absents du coffre : la chaîne ne peut pas être
  /// lancée avant de les ressaisir (US05).
  credentialsMissing,

  /// Autre erreur du moteur.
  unknown,
}

/// Échec de lecture remonté par `PlayerService`.
///
/// Ne porte jamais le message brut du moteur : il peut contenir l'URL du flux,
/// donc des identifiants (ADR 0002). Les écrans traduisent [kind].
final class PlayerFailure {
  const PlayerFailure(this.kind);

  final PlayerFailureKind kind;

  @override
  bool operator ==(Object other) =>
      other is PlayerFailure && other.kind == kind;

  @override
  int get hashCode => kind.hashCode;

  @override
  String toString() => 'PlayerFailure($kind)';
}
