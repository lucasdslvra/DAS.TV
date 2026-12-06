# US16 — Recherche globale

**Jalon** : J1 · **Version** : MVP (enrichie en v1.1 et v1.2) · **Priorité** : P0 · **Statut** : Terminé

> **US ajoutée (validée le 30/11/2026, ajoutée au MVP).** Les maquettes ont un écran Recherche dédié (onglets Tout, Chaînes, Programmes, Films, Séries) que la spec ne mentionne pas. Au MVP, l'écran ne cherche que les chaînes ; les autres onglets apparaissent avec leur version.

### Ce que dit la spec

- Périmètre : « P0 | Liste des chaînes par groupe, recherche | MVP ».
- Écrans Films et Séries : « recherche ».

## Récit

En tant qu'utilisateur, je veux chercher au même endroit une chaîne, un programme, un film ou une série.

## Critères d'acceptation

- [x] L'écran Recherche s'ouvre depuis la navigation (bouton Rechercher).
- [x] La recherche porte sur les chaînes de toutes les sources actives ; quand la même chaîne vient de deux sources, chaque résultat indique sa source.
- [x] Mêmes règles que US03 : dès le 2e caractère, insensible à la casse et aux accents.
- [x] Un résultat lance la chaîne ; le zapping parcourt alors la liste des résultats (US02).
- [x] Aucun résultat : état vide explicite.
- [x] Au MVP, seuls les onglets disponibles s'affichent : sans Programmes ni Films et séries, l'écran n'a pas d'onglets.
- [x] *(v1.1, avec US04)* Les programmes en cours et à venir apparaissent dans l'onglet Programmes. *(Fait avec US04, le 06/12/2026 : chips Tout, Chaînes, Programmes dès qu'une source a un guide.)*
- [ ] *(v1.2, avec US06 et US07)* Les films et séries apparaissent dans l'onglet Films et séries.

## Règles de gestion

- **RG2** — Une chaîne est identifiée par la paire source + URL de flux ; deux sources peuvent contenir la même chaîne.

## Écrans et composants

| Plateforme | Maquette | Composants (fiches) |
| --- | --- | --- |
| PC | `docs/design/screens/pc/PC-13-Recherche.dc.html` | VNavPill, VSearchField, VChips, VChannelRow, VChannelLogo, VBadge, VEmptyState |
| Mobile | `docs/design/screens/mobile/MO-13-Recherche.dc.html` | VSearchField, VChips, VChannelRow, VChannelLogo, VBadge, VEmptyState |
| TV (jalon 4) | `docs/design/screens/tv/TV-13-Recherche.dc.html` | VTvKeyboard, VMediaCard, VPoster, VFocusable |

## Données

FTS5 sur `channels.nom` (puis `programmes` en v1.1 et `vod_items` en v1.2).

## Notes techniques

- Feature `search`. Même dépôt de recherche que le champ de Direct (US03).
- Mise en évidence de la partie trouvée dans le nom, comme dans la maquette.

## Hors périmètre

- Filtre de la liste Direct : US03.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Ouverture depuis la navigation | widget | `test/app/navigation_shell_test.dart` |
| Toutes sources actives, source indiquée | base en mémoire + widget | `test/features/search/presentation/search_screen_test.dart` |
| 2e caractère, casse, accents | base en mémoire | `test/features/channels/data/channel_search_test.dart` |
| Lancement et zapping dans les résultats | widget | `test/features/search/presentation/search_screen_test.dart` |
| État vide | widget | `test/features/search/presentation/search_screen_test.dart` |
| Onglets selon la version | widget | `test/features/search/presentation/search_screen_test.dart` |
