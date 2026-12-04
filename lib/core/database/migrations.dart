import 'package:drift/drift.dart';

/// Étape de migration : passe le schéma de la version `n` à `n + 1`.
typedef MigrationStep = Future<void> Function(Migrator m);

/// Étapes de migration de `AppDatabase`, indexées par version de départ.
///
/// Pour changer le schéma :
/// 1. modifier les tables et incrémenter `AppDatabase.schemaVersion` ;
/// 2. `dart run drift_dev make-migrations` exporte le nouveau schéma dans
///    `drift_schemas/` et génère `schema_versions.dart` (helpers `Schema<n>`)
///    et les tests de migration dans `test/core/database/generated/` ;
/// 3. ajouter ici l'étape `n: (m) async { … }` qui mène de `n` à `n + 1`.
///
/// Les nouvelles tables (EPG en US04, films et séries en US06–US08) et
/// colonnes (compte Xtream en US05) arrivent ainsi, jamais par `createAll`.
final Map<int, MigrationStep> appMigrationSteps = {};

/// Applique dans l'ordre les étapes de [from] à [to].
///
/// Une étape manquante ou une version plus ancienne que celle de la base
/// (retour à une version précédente de l'app) lèvent une [StateError] : la
/// base reste intacte, car drift annule la transaction de migration.
Future<void> runMigrationSteps(
  Migrator m, {
  required int from,
  required int to,
  required Map<int, MigrationStep> steps,
}) async {
  if (to < from) {
    throw StateError('Base en version $from, plus récente que l\'app ($to).');
  }
  for (var version = from; version < to; version++) {
    final step = steps[version];
    if (step == null) {
      throw StateError('Migration manquante : $version → ${version + 1}.');
    }
    await step(m);
  }
}
