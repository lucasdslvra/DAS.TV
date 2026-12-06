/// Sources enregistrées (RG1).
abstract interface class SourceRepository {
  /// Vrai si une source porte déjà ce nom, sans tenir compte de la casse.
  Future<bool> isNameTaken(String name);

  /// [base] s'il est libre, sinon « base (2) », « base (3) »…
  Future<String> availableName(String base);

  /// Vrai dès qu'au moins une source existe.
  Stream<bool> watchHasSources();

  /// Nombre de sources actives : à partir de deux, la recherche indique la
  /// source de chaque chaîne (US16).
  Stream<int> watchActiveCount();
}
