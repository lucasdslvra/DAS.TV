# US17 — Être prévenu d'une nouvelle version

**Jalon** : J1 · **Version** : MVP · **Priorité** : P0 · **Statut** : Terminé (06/12/2026)

> **US ajoutée (validée le 06/12/2026, v1.0).** La spec décrit la vérification des mises à jour dans « Canaux de distribution » sans la rattacher à une US ni à une version. Elle entre dans la v1.0 : sans elle, les utilisateurs de la v1.0 ne sauraient jamais qu'une v1.1 existe. Ordre : après T05 (essai sur une vraie prérelease), avant le tag `v1.0.0`.

### Ce que dit la spec

- « Mises à jour : au démarrage, l'app interroge l'API GitHub Releases et propose la nouvelle version. Pour iOS, une source AltStore (fichier JSON publié sur GitHub Pages) permet à AltStore et SideStore de détecter les nouvelles versions. »
- Jalon 3 : « Guide d'installation, source AltStore pour les mises à jour iOS ».

## Récit

En tant qu'utilisateur qui a installé l'app hors store, je veux savoir quand une nouvelle version sort pour ne pas rester sur une version ancienne.

## Critères d'acceptation

- [x] Au démarrage, au plus une fois par jour, l'app interroge l'API GitHub Releases du dépôt et, si une version plus récente existe, propose d'ouvrir la page de la release.
- [x] Hors ligne ou en cas d'erreur, rien ne s'affiche et rien ne bloque.
- [x] Aucune autre donnée que la requête anonyme n'est envoyée.
- [x] « Rechercher une mise à jour » dans Réglages lance la même vérification.
- [x] Sur toutes les plateformes, iOS compris, la proposition ouvre la page de la release dans le navigateur.

## Règles de gestion

Aucune RG de la spec.

## Écrans et composants

| Plateforme | Maquette | Composants (fiches) |
| --- | --- | --- |
| PC | `docs/design/screens/pc/PC-14-Reglages.dc.html` (« Rechercher une mise à jour ») | VToast ou VDialog, VButton |
| Mobile | Pas de maquette | VToast ou VDialog |
| TV (jalon 4) | `TV-14-Reglages.dc.html` (À propos) | VToast |

## Données

Date de la dernière vérification (réglages).

## Notes techniques

- L'appel part vers `api.github.com` (dépôt `lucasdslvra/DAS.TV`). Validé le 06/12/2026 : l'API GitHub Releases est couverte par « GitHub (Pages, Releases) » de CLAUDE.md ; requête anonyme, sans jeton, User-Agent `dastv/<version>`.
- `/releases/latest` ignore les prereleases et les brouillons : prévoir au plan comment faire l'essai contre `v1.0.0-rc1` (liste `/releases` en debug, ou release de test non marquée prerelease sur un fork).
- Comparaison des versions : tag `vX.Y.Z` contre la version de l'app (`pubspec.yaml`).
- Ligne « Rechercher une mise à jour » des Réglages, masquée par US15 jusqu'à cette US.
- Ouverture de la page de release par `url_launcher` ([ADR 0004](../adr/0004-dependances-hors-stack.md)).
- Date de la dernière vérification dans `settings` ([ADR 0003](../adr/0003-reglages-dans-drift.md)).

## Réalisation

[ADR 0023](../adr/0023-verification-des-mises-a-jour.md).

- Domaine (`features/settings/domain/`) : `AppVersion` (lecture et ordre semver), `AppRelease`, `ReleaseSource`, `UpdateChecker` (`checkAtStartup`, `checkNow`, horloge injectée).
- Données : `GitHubReleaseSource` (requête anonyme, page construite à partir du tag) ; date `update_checked_at` dans `settings` (`SettingsRepository.lastUpdateCheck` et `saveLastUpdateCheck`), sans migration.
- Réseau : `NetworkClient.getText(useDefaultHeaders: false)`, sans le User-Agent ni le Referer des réglages.
- Présentation : `StartupUpdateCheck` dans `DastvApp`, après la première image, sans dialogue sur `/` ni sur le lecteur plein écran ; `presentUpdateResult` (dialogue, toasts) partagé avec la ligne « Rechercher une mise à jour » (PC : entre Version et Licences ; mobile : avant Licences), qui affiche « Recherche… » pendant la vérification.
- Décisions du plan (06/12/2026) : `VDialog` plutôt qu'un toast à action ; date enregistrée avant la requête ; essai contre une prerelease par `/dev`. Aucun composant nouveau (`VToast` reste sans action).

### Essai à la main contre `v1.0.0-rc3` (validé le 06/12/2026)

1. `flutter run -d linux` (debug), avec au moins une source, puis le bouton « Outils de développement » (icône « plus ») de la barre de navigation.
2. « Essai de mise à jour (prereleases) » : dialogue « dastv 1.0.0-rc3 est disponible. Vous utilisez la 0.0.0. » ; « Voir la nouvelle version » ouvre `https://github.com/lucasdslvra/DAS.TV/releases/tag/v1.0.0-rc3`.
3. Réglages › Rechercher une mise à jour : « dastv est à jour (version 1.0.0). » (aucune release finale publiée). En mode avion : toast d'erreur.
4. Au démarrage : rien ne s'affiche tant qu'aucune release finale plus récente n'existe. Pour revoir la vérification du démarrage, supprimer la ligne `update_checked_at` de la table `settings`.

## Hors périmètre

- Publication des releases : T05. Source AltStore et renvoi vers AltStore / SideStore sur iOS : jalon 3.
- Téléchargement ou installation de la mise à jour par l'app.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Vérification au démarrage, au plus une fois par jour, proposition si version plus récente | unitaire (source simulée, horloge injectée, ordre semver) ; widget (dialogue, feuille sur mobile, attente du lecteur plein écran, interface non bloquée) ; date en base | `test/features/settings/domain/update_checker_test.dart`, `app_release_test.dart`, `test/features/settings/presentation/update_check_test.dart`, `test/features/settings/data/settings_repository_test.dart` |
| Hors ligne ou erreur : rien ne s'affiche | unitaire (connexion, délai, 403, JSON ou tag invalide) ; widget (ni dialogue ni toast) | `update_checker_test.dart`, `github_release_source_test.dart`, `update_check_test.dart` |
| Requête anonyme seulement | serveur local : URL exacte, en-têtes envoyés (User-Agent de l'app seul, pas de Referer réglé, ni `Authorization` ni `Cookie`) ; client réseau sans les en-têtes des réglages | `test/features/settings/data/github_release_source_test.dart`, `test/core/network/headers_interceptor_test.dart` |
| « Rechercher une mise à jour » dans Réglages | widget (PC et mobile, à jour, plus récent, hors ligne, « Recherche… », anglais, texte à 200 %) | `test/features/settings/presentation/update_check_test.dart` |
| Ouverture de la page de la release | widget (`urlOpener` simulé, navigateur indisponible) ; page construite à partir du tag | `update_check_test.dart`, `github_release_source_test.dart` |
