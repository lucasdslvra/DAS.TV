/// Identifiant et mot de passe d'une source Xtream (RG6).
///
/// Ne vit qu'en mémoire et dans le coffre ([SecureVault]) : jamais dans
/// SQLite, un log, une exception ou un message d'erreur. [toString] ne montre
/// ni l'un ni l'autre.
final class SourceCredentials {
  const SourceCredentials({required this.username, required this.password});

  final String username;
  final String password;

  @override
  bool operator ==(Object other) =>
      other is SourceCredentials &&
      other.username == username &&
      other.password == password;

  @override
  int get hashCode => Object.hash(username, password);

  @override
  String toString() => 'SourceCredentials(***)';
}
