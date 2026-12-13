/// Champs du formulaire servi au téléphone (US09).
enum PairingField { name, url, server, username, password }

/// Type de source choisi sur le téléphone.
enum PairingSourceType { m3u, xtream }

/// Source envoyée par le téléphone (`POST /pair`), avant les contrôles de
/// la saisie manuelle (RG14).
///
/// [toString] ne montre aucun champ : l'URL M3U et les identifiants Xtream
/// sont des secrets (ADR 0002).
sealed class PairingSubmission {
  const PairingSubmission({this.name = ''});

  /// Nom saisi ; vide = nom proposé, comme à la saisie manuelle.
  final String name;

  PairingSourceType get type;

  @override
  String toString() => 'PairingSubmission(${type.name})';
}

/// Playlist M3U par URL.
final class M3uPairingSubmission extends PairingSubmission {
  const M3uPairingSubmission({required this.url, super.name});

  final String url;

  @override
  PairingSourceType get type => PairingSourceType.m3u;
}

/// Compte Xtream Codes.
final class XtreamPairingSubmission extends PairingSubmission {
  const XtreamPairingSubmission({
    required this.server,
    required this.username,
    required this.password,
    super.name,
  });

  final String server;
  final String username;
  final String password;

  @override
  PairingSourceType get type => PairingSourceType.xtream;
}

/// Réponse de la TV à un envoi, rendue au téléphone. Les textes sont déjà
/// traduits.
sealed class PairingOutcome {
  const PairingOutcome();
}

/// Source ajoutée : le jeton est consommé et le serveur s'arrête (RG12).
final class PairingAdded extends PairingOutcome {
  const PairingAdded({required this.summary});

  /// « Canal Nord : 1 284 chaînes importées ».
  final String summary;
}

/// Saisie à corriger (URL mal formée, champ vide, nom pris) : rien n'a été
/// tenté, le jeton reste valable.
final class PairingInvalidFields extends PairingOutcome {
  const PairingInvalidFields(this.errors);

  final Map<PairingField, String> errors;
}

/// Ajout tenté puis refusé (serveur injoignable, identifiants refusés) :
/// le jeton est consommé et un nouveau est donné au téléphone pour
/// corriger sa saisie.
final class PairingFailed extends PairingOutcome {
  const PairingFailed({required this.message, this.field});

  final String message;

  /// Champ sous lequel afficher [message] ; `null` = en tête du formulaire.
  final PairingField? field;
}

/// Un ajout est déjà en cours sur la TV.
final class PairingBusy extends PairingOutcome {
  const PairingBusy();
}
