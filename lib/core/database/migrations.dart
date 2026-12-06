import 'package:drift/drift.dart';

import '../utils/name_normalizer.dart';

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
/// `make-migrations` génère aussi `app_database.steps.dart` (`stepByStep`).
/// L'app ne s'en sert pas, mais le fichier reste versionné : la CI relance
/// la génération et refuse toute différence.
///
/// Les nouvelles tables (EPG en US04, films et séries en US06–US08) et
/// colonnes (compte Xtream en US05) arrivent ainsi, jamais par `createAll`.
final Map<int, MigrationStep> appMigrationSteps = {
  // US03 : `normalizeName` couvre plus de lettres latines et les accents
  // combinants.
  1: (m) => renormalizeChannelNames(m.database),
  // US16 : la recherche passe par `nom_normalise` (ADR 0019), la table FTS5
  // de T04 et ses triggers ne servent plus.
  2: dropChannelsFts,
};

/// Retire la table FTS5 `channels_fts` et ses trois triggers (ADR 0019).
Future<void> dropChannelsFts(Migrator m) async {
  final db = m.database;
  for (final trigger in const ['insert', 'update', 'delete']) {
    await db.customStatement('DROP TRIGGER IF EXISTS channels_fts_$trigger');
  }
  await db.customStatement('DROP TABLE IF EXISTS channels_fts');
}

/// Taille des lots de [renormalizeChannelNames].
const int _renormalizeBatchSize = 500;

/// Recalcule `channels.nom_normalise` avec la version courante de
/// `normalizeName`, par lots, sans toucher aux autres colonnes.
Future<void> renormalizeChannelNames(GeneratedDatabase db) async {
  var lastId = 0;
  while (true) {
    final rows = await db
        .customSelect(
          'SELECT id, nom, nom_normalise FROM channels WHERE id > ? '
          'ORDER BY id LIMIT ?',
          variables: [
            Variable.withInt(lastId),
            Variable.withInt(_renormalizeBatchSize),
          ],
        )
        .get();
    if (rows.isEmpty) return;
    for (final row in rows) {
      final normalized = normalizeName(row.read<String>('nom'));
      if (normalized != row.read<String>('nom_normalise')) {
        await db.customStatement(
          'UPDATE channels SET nom_normalise = ? WHERE id = ?',
          [normalized, row.read<int>('id')],
        );
      }
    }
    lastId = rows.last.read<int>('id');
  }
}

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
