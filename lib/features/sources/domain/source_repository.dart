import 'source.dart';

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

  /// Toutes les sources, actives ou non, dans l'ordre d'ajout, avec leur
  /// nombre de chaînes (US11).
  Stream<List<Source>> watchSources();

  /// Une source, ou `null` si elle n'existe pas (ou plus).
  Future<Source?> find(int id);

  /// Active ou désactive une source : ses chaînes restent en base (US11).
  Future<void> setActive(int id, {required bool active});

  /// Identifiant Xtream rangé dans le coffre, pour « Modifier » (US05) ;
  /// `null` s'il n'y est plus ou si le coffre est inaccessible. Le mot de
  /// passe, lui, ne sort jamais du coffre vers l'écran.
  Future<String?> xtreamUsername(int id);

  /// Enregistre « Modifier ». Lève [SourceNameTakenException] si une autre
  /// source porte déjà ce nom, sans tenir compte de la casse, et
  /// `PlaylistImportException` (`vault`, `credentialsMissing`) si les
  /// identifiants Xtream ne peuvent pas être rangés.
  Future<void> update(int id, SourceEdit edit);

  /// Supprime la source, ses chaînes, ses favoris, son historique et ses
  /// identifiants du coffre (US11). Sans effet si elle n'existe plus.
  Future<void> delete(int id);
}
