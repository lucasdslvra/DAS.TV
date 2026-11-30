# T01 — Initialiser le projet

**Jalon** : J0 · **Version** : — · **Priorité** : P0 · **Statut** : En revue

## Récit

Tâche technique : poser le squelette conforme à CLAUDE.md (flutter create pour android, ios, windows et linux, lints, arborescence, l10n fr/en, workflow `ci.yml`) pour que chaque US parte d'une base verte.

## Critères d'acceptation

- [x] Le projet cible android, ios, windows et linux, et aucune autre plateforme (ni macOS ni web, hors périmètre de la spec).
- [x] `pubspec.yaml` ne déclare que des dépendances de la stack de CLAUDE.md et de l'[ADR 0004](../adr/0004-dependances-hors-stack.md) ; `cupertino_icons` est retiré.
- [x] L'arborescence `lib/app/`, `lib/core/{design,database,network,security,l10n,utils}/` et `lib/features/<feature>/{domain,data,presentation}/` existe, avec `test/` en miroir et `test/fixtures/`.
- [x] `flutter_localizations` + `intl` sont configurés avec des `.arb` fr et en dans `lib/core/l10n/` ; l'app affiche un texte traduit en français et en anglais.
- [x] `analysis_options.yaml` active les lints retenus ; `dart format --set-exit-if-changed .`, `flutter analyze` et `flutter test` sont verts.
- [ ] `.github/workflows/ci.yml` (push, pull request) lance format, analyse, tests et build Android debug, et passe sur `main`.

## Règles de gestion

Aucune RG de la spec. Règles de CLAUDE.md applicables : dépendances `presentation → domain ← data`, aucune télémétrie, aucune dépendance hors stack sans validation.

## Écrans et composants

| Plateforme | Maquette | Composants (fiches) |
| --- | --- | --- |
| PC | — | — |
| Mobile | — | — |
| TV (jalon 4) | — | — |

## Données

Aucune.

## Notes techniques

- État au commit `25435a1` : projet `dastv` déjà créé pour android, ios, linux et windows ; `flutter_lints` présent ; `material_ui` présent (bibliothèque Material officielle sortie du framework, ajoutée par `flutter create`, conservée) ; nom de paquet `dastv` alors que le produit s'appelle PhoneTv ; description par défaut.
- Lints : `flutter_lints` (décision du 30/11/2026), déjà en place ; règles supplémentaires ajoutées au besoin.
- Le build des 4 plateformes et la publication sur GitHub Releases relèvent de T05.
- Proposition : un test qui échoue si un fichier de `domain/` importe Flutter, drift ou dio.

## Hors périmètre

- Thème Verre : T02. Lecteur : T03. Base, coffre, réseau : T04. Workflow `release.yml` : T05.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Plateformes, dépendances, arborescence | unitaire | `test/project_structure_test.dart` |
| Règle `presentation → domain ← data` | unitaire | `test/architecture/domain_layer_test.dart` |
| l10n fr et en (et repli en français) | widget (app démarrée en `fr`, `en`, système `en`, système `de`) | `test/app/app_l10n_test.dart` |
| Format, analyse, tests verts ; CI | CI | `.github/workflows/ci.yml` |

## Réalisation

- Nom `dastv` conservé partout (paquet, identifiants, titre affiché, `DastvApp`), décision du 30/11/2026.
- Dépendances : seules `flutter_localizations` et `intl` sont ajoutées ; le reste de la stack arrive avec les tâches qui l'utilisent.
- Fichiers l10n générés commités dans `lib/core/l10n/generated/` ; la CI vérifie qu'ils sont à jour.
- `material_ui` fournit son propre `GlobalMaterialLocalizations` : l'app utilise `GlobalMaterialLocalizations.delegates` de `material_ui`, pas la liste générée par gen-l10n.
- Dernier critère : `ci.yml` vérifié étape par étape en local (format, analyse, tests, `flutter build apk --debug`) ; reste à le voir passer sur GitHub après le push et la fusion dans `main`.
