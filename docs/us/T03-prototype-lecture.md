# T03 — Prototype lecture

**Jalon** : J0 · **Version** : — · **Priorité** : P0 · **Statut** : En revue

## Récit

Tâche technique : lever le risque « HTTP bloqué sur iOS » et valider media_kit sur les 4 plateformes, derrière l'interface `PlayerService`. C'est la porte du jalon 0 : « les 4 plateformes lisent un flux HTTP en clair ».

## Critères d'acceptation

- [x] L'interface `PlayerService` vit dans `features/player/domain/` sans import de media_kit ni de Flutter.
- [x] L'implémentation media_kit vit uniquement dans `features/player/data/`.
- [ ] Un flux HLS de test libre de droits et un flux servi en HTTP en clair se lisent sur Android, iOS, Windows et Linux ; le résultat par plateforme est consigné dans `PROGRESS.md`.
- [x] Android : `network_security_config` autorise le HTTP en clair, permission `INTERNET`, minSdk compatible media_kit consigné.
- [ ] iOS : exception ATS dans `Info.plist` ; comportement vérifié pour le client HTTP Dart et pour libmpv par un test d'intégration sur simulateur iOS dans un job GitHub Actions `macos-latest` ; conclusion dans un ADR.
- [x] Une coupure réseau déclenche 3 tentatives de reconnexion à délai croissant, puis une erreur remontée par `PlayerService`.
- [x] L'écran reste allumé pendant la lecture seulement (`wakelock_plus`).

## Règles de gestion

Aucune RG de la spec. Règles CLAUDE.md : le lecteur passe par `PlayerService` ; media_kit n'apparaît que dans `features/player/data/`.

## Écrans et composants

| Plateforme | Maquette | Composants (fiches) |
| --- | --- | --- |
| PC | Écran de prototype minimal (route de debug), pas de maquette | — |
| Mobile | Idem | — |
| TV (jalon 4) | — | — |

## Données

Aucune (URL de test en dur dans la route de debug uniquement, jamais d'URL de fournisseur réel).

## Notes techniques

- Configuration par plateforme : spec § Configuration par plateforme (DLL libmpv embarquées sous Windows ; `libmpv-dev` pour compiler sous Linux).
- `PlayerService` doit couvrir ce dont US02 et US06 auront besoin : ouvrir, lecture, pause, arrêt, position, durée, déplacement, état, erreurs, pistes audio et sous-titres.
- La spec place ce prototype au jalon 0 dans le plan, mais au « jalon 1 » dans le tableau des risques : le plan fait foi (décision du 30/11/2026).
- iOS sans Mac (décision du 30/11/2026) : un job `ios-prototype` sur `macos-latest`, lancé à la main (`workflow_dispatch`), compile l'app et exécute le test d'intégration de lecture sur un simulateur iOS (l'ATS s'y applique comme sur un appareil). Il produit aussi une IPA non signée. Si un iPhone est disponible, la vérification sur appareil se fait en sideload (Sideloadly ou AltServer depuis un poste Windows). Sur un repo privé, les minutes macOS comptent 10 fois : lancer ce job à la demande seulement.
- Licence des binaires libmpv : T06.

## Hors périmètre

- Écran lecteur au design Verre, zapping, pistes dans l'interface : US02.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| `PlayerService` sans dépendance media_kit | unitaire (test d'imports du domaine) | `test/features/player/domain/player_service_imports_test.dart` |
| Lecture HLS et HTTP sur les 4 plateformes | intégration (émulateur Android, simulateur iOS en CI) + vérification manuelle consignée pour Windows et Linux | `integration_test/player_prototype_test.dart`, `.github/workflows/ios-prototype.yml` |
| Reconnexion 3 essais, délai croissant | unitaire (moteur factice, horloge simulée) | `test/features/player/data/reconnect_test.dart` |
| Wakelock pendant la lecture | unitaire (wakelock simulé) | `test/features/player/data/wakelock_test.dart` |
