# US17 — Être prévenu d'une nouvelle version

**Jalon** : J1 · **Version** : MVP · **Priorité** : P0 · **Statut** : À faire

> **US ajoutée (validée le 06/12/2026, v1.0).** La spec décrit la vérification des mises à jour dans « Canaux de distribution » sans la rattacher à une US ni à une version. Elle entre dans la v1.0 : sans elle, les utilisateurs de la v1.0 ne sauraient jamais qu'une v1.1 existe. Ordre : après T05 (essai sur une vraie prérelease), avant le tag `v1.0.0`.

### Ce que dit la spec

- « Mises à jour : au démarrage, l'app interroge l'API GitHub Releases et propose la nouvelle version. Pour iOS, une source AltStore (fichier JSON publié sur GitHub Pages) permet à AltStore et SideStore de détecter les nouvelles versions. »
- Jalon 3 : « Guide d'installation, source AltStore pour les mises à jour iOS ».

## Récit

En tant qu'utilisateur qui a installé l'app hors store, je veux savoir quand une nouvelle version sort pour ne pas rester sur une version ancienne.

## Critères d'acceptation

- [ ] Au démarrage, au plus une fois par jour, l'app interroge l'API GitHub Releases du dépôt et, si une version plus récente existe, propose d'ouvrir la page de la release.
- [ ] Hors ligne ou en cas d'erreur, rien ne s'affiche et rien ne bloque.
- [ ] Aucune autre donnée que la requête anonyme n'est envoyée.
- [ ] « Rechercher une mise à jour » dans Réglages lance la même vérification.
- [ ] Sur toutes les plateformes, iOS compris, la proposition ouvre la page de la release dans le navigateur.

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

## Hors périmètre

- Publication des releases : T05. Source AltStore et renvoi vers AltStore / SideStore sur iOS : jalon 3.
- Téléchargement ou installation de la mise à jour par l'app.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Vérification au démarrage, au plus une fois par jour, proposition si version plus récente | unitaire (client simulé, horloge injectée, comparaison de versions) et widget | `test/features/settings/` (à préciser au plan) |
| Hors ligne ou erreur : rien ne s'affiche | unitaire (dio simulé en erreur) | idem |
| Requête anonyme seulement | unitaire (en-têtes et URL de la requête) | idem |
| « Rechercher une mise à jour » dans Réglages | widget | `test/features/settings/presentation/` |
| Ouverture de la page de la release | widget (`url_launcher` simulé) | idem |
