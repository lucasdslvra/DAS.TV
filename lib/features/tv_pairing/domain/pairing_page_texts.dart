/// Textes de la page servie au téléphone, déjà traduits dans la langue de
/// l'app sur la TV (US09, ADR 0031).
final class PairingPageTexts {
  const PairingPageTexts({
    required this.languageCode,
    required this.appName,
    required this.pageTitle,
    required this.codeHeading,
    required this.codeText,
    required this.codeLabel,
    required this.codeSubmit,
    required this.codeWrong,
    required this.formHeading,
    required this.typeLabel,
    required this.typeM3u,
    required this.typeXtream,
    required this.nameLabel,
    required this.nameHint,
    required this.urlLabel,
    required this.serverLabel,
    required this.usernameLabel,
    required this.passwordLabel,
    required this.submit,
    required this.sending,
    required this.warning,
    required this.doneHeading,
    required this.doneText,
    required this.refusedHeading,
    required this.refusedText,
    required this.busyHeading,
    required this.busyText,
    required this.closedHeading,
    required this.closedText,
    required this.noContent,
  });

  /// `fr` ou `en`, pour l'attribut `lang` de la page.
  final String languageCode;
  final String appName;
  final String pageTitle;

  final String codeHeading;
  final String codeText;
  final String codeLabel;
  final String codeSubmit;
  final String codeWrong;

  final String formHeading;
  final String typeLabel;
  final String typeM3u;
  final String typeXtream;
  final String nameLabel;
  final String nameHint;
  final String urlLabel;
  final String serverLabel;
  final String usernameLabel;
  final String passwordLabel;
  final String submit;
  final String sending;

  /// Identifiants en clair sur le réseau local, pas de Wi-Fi public.
  final String warning;

  final String doneHeading;
  final String doneText;

  /// Jeton absent, faux ou déjà utilisé.
  final String refusedHeading;
  final String refusedText;

  final String busyHeading;
  final String busyText;

  /// Trop de requêtes invalides : jumelage arrêté.
  final String closedHeading;
  final String closedText;

  final String noContent;
}
