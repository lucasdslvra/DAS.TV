import 'pairing_page_texts.dart';
import 'pairing_session.dart';
import 'pairing_submission.dart';

/// Traite un envoi du téléphone : contrôles de la saisie manuelle, puis
/// ajout de la source (RG14).
typedef PairingSubmitHandler = Future<PairingOutcome> Function(
  PairingSubmission submission,
);

/// Ce que le serveur signale à l'écran TV.
enum PairingEvent {
  /// Une requête est arrivée : un appareil joint la TV.
  request,

  /// Le jeton ou le code a changé (envoi refusé après un essai, code
  /// échangé) : le QR code ou le code affiché change.
  secretsChanged,

  /// Trop de requêtes invalides : la session est fermée.
  closed,
}

/// Serveur HTTP local et temporaire du jumelage (spec § Jumelage).
abstract interface class PairingServerHost {
  /// Démarre un serveur sur l'adresse locale [address], sur le port 8080 ou
  /// sur un port libre s'il est pris.
  Future<PairingServerHandle> start({
    required String address,
    required PairingSession session,
    required PairingPageTexts texts,
    required PairingSubmitHandler onSubmit,
    required void Function(PairingEvent event) onEvent,
  });
}

/// Serveur démarré.
abstract interface class PairingServerHandle {
  String get address;
  int get port;

  /// Arrête le serveur ; les réponses en cours partent d'abord.
  Future<void> close();
}

/// Trouve l'adresse IPv4 de la TV sur le réseau local ; `null` sans réseau.
abstract interface class LocalAddressFinder {
  Future<String?> find();
}
