import 'dart:convert';
import 'dart:math';

/// Secrets et compteur d'une session de jumelage (US09, RG13, ADR 0031).
///
/// - Jeton de 128 bits, porté par le QR code (`/pair?t=<jeton>`). Il est à
///   usage unique : un envoi accepté le consomme et un nouveau le remplace.
/// - Code à 6 chiffres, pour la saisie de secours depuis l'adresse en
///   clair. Un bon code s'échange contre le jeton, puis est remplacé.
/// - Au plus [maxInvalidRequests] requêtes invalides, puis la session se
///   ferme ([closed]) : cela borne les essais de code au hasard.
///
/// Jeton et code expirent avec la session : un nouveau serveur en tire de
/// nouveaux.
final class PairingSession {
  PairingSession({Random? random, this.maxInvalidRequests = 5})
    : _random = random ?? Random.secure() {
    _token = _newToken();
    _code = _newCode();
  }

  /// Taille du jeton, en octets (128 bits).
  static const int tokenBytes = 16;

  /// Nombre de chiffres du code.
  static const int codeLength = 6;

  final Random _random;
  final int maxInvalidRequests;

  late String _token;
  late String _code;
  int _invalidRequests = 0;

  /// Jeton courant, en base64url sans remplissage (22 caractères).
  String get token => _token;

  /// Code courant, 6 chiffres sans espace.
  String get code => _code;

  int get invalidRequests => _invalidRequests;

  /// Trop de requêtes invalides : le serveur doit se fermer.
  bool get closed => _invalidRequests >= maxInvalidRequests;

  /// [candidate] est-il le jeton courant ? Comparaison en temps constant.
  bool checkToken(String? candidate) =>
      !closed && candidate != null && _sameText(candidate, _token);

  /// [candidate] est-il le code courant ? Les espaces sont ignorés
  /// (« 482 913 »). Comparaison en temps constant.
  bool checkCode(String? candidate) {
    if (closed || candidate == null) return false;
    return _sameText(candidate.replaceAll(RegExp(r'\s'), ''), _code);
  }

  /// Envoi accepté : le jeton est consommé et remplacé.
  void consumeToken() => _token = _newToken();

  /// Code échangé contre le jeton : il est remplacé.
  void consumeCode() => _code = _newCode();

  /// Compte une requête invalide ; vrai si la limite est atteinte.
  bool recordInvalid() {
    _invalidRequests++;
    return closed;
  }

  String _newToken() {
    final bytes = List<int>.generate(tokenBytes, (_) => _random.nextInt(256));
    return base64Url.encode(bytes).replaceAll('=', '');
  }

  String _newCode() {
    var max = 1;
    for (var i = 0; i < codeLength; i++) {
      max *= 10;
    }
    return _random.nextInt(max).toString().padLeft(codeLength, '0');
  }

  /// Comparaison qui parcourt toujours tout [expected], pour ne pas révéler
  /// par sa durée le nombre de caractères justes.
  static bool _sameText(String candidate, String expected) {
    var diff = candidate.length ^ expected.length;
    for (var i = 0; i < expected.length; i++) {
      final other = i < candidate.length ? candidate.codeUnitAt(i) : 0;
      diff |= other ^ expected.codeUnitAt(i);
    }
    return diff == 0;
  }
}

/// Code à afficher : « 482 913 ».
String formatPairingCode(String code) {
  if (code.length != PairingSession.codeLength) return code;
  const half = PairingSession.codeLength ~/ 2;
  return '${code.substring(0, half)} ${code.substring(half)}';
}
