# US17 — Être prévenu d'une nouvelle version

**Jalon** : à valider · **Version** : à valider · **Priorité** : à valider · **Statut** : À valider

> **US candidate.** La spec décrit la vérification des mises à jour dans « Canaux de distribution » sans la rattacher à une US ni à une version. Récit et critères proposés ; points entre crochets à trancher.

### Ce que dit la spec

- « Mises à jour : au démarrage, l'app interroge l'API GitHub Releases et propose la nouvelle version. Pour iOS, une source AltStore (fichier JSON publié sur GitHub Pages) permet à AltStore et SideStore de détecter les nouvelles versions. »
- Jalon 3 : « Guide d'installation, source AltStore pour les mises à jour iOS ».

## Récit

*Proposé* : En tant qu'utilisateur qui a installé l'app hors store, je veux savoir quand une nouvelle version sort pour ne pas rester sur une version ancienne.

## Critères d'acceptation

- [ ] Au démarrage, [au plus une fois par jour ?] l'app interroge l'API GitHub Releases du repo et, si une version plus récente existe, propose de l'ouvrir.
- [ ] Hors ligne ou en cas d'erreur, rien ne s'affiche et rien ne bloque.
- [ ] Aucune autre donnée que la requête anonyme n'est envoyée.
- [ ] « Rechercher une mise à jour » dans Réglages lance la même vérification.
- [ ] [Sur iOS, la proposition renvoie vers AltStore / SideStore plutôt que vers la page de release ?]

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

- L'appel part vers `api.github.com`. CLAUDE.md autorise « GitHub (Pages, Releases) » : à confirmer que l'API est couverte.
- Ouverture de la page de release par `url_launcher` ([ADR 0004](../adr/0004-dependances-hors-stack.md)).
- Date de la dernière vérification dans `settings` ([ADR 0003](../adr/0003-reglages-dans-drift.md)).

## Hors périmètre

- Publication des releases : T05. Source AltStore : jalon 3.

## Tests prévus

À définir après validation des critères.
