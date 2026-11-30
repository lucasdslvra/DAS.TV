# US12 — Revoir mes chaînes récentes

**Jalon** : J1 · **Version** : MVP · **Priorité** : P0 · **Statut** : À valider

> **US candidate.** La spec met l'historique au MVP, mais US3 ne couvre que la recherche et les favoris. Décision du 30/11/2026 : l'emplacement de l'affichage sera choisi plus tard. L'enregistrement de l'historique est déjà fait par US02, et l'Accueil (US14) s'en sert pour son hero.

### Ce que dit la spec

- Périmètre : « P0 | Favoris et historique récent | MVP ».
- Plan, jalon 1 : « Sources M3U, liste par groupe, recherche, favoris, historique ».
- Modèle : table `history` (channel_key, vu_le), clé stable qui survit au rafraîchissement.

## Récit

*Proposé* : En tant qu'utilisateur, je veux retrouver les chaînes que j'ai regardées récemment pour y revenir sans les chercher.

## Critères d'acceptation

- [ ] Les chaînes récentes s'affichent de la plus récente à la plus ancienne [emplacement à décider : chip « Récents » dans Direct, rangée sur l'Accueil, ou les deux].
- [ ] L'historique persiste après redémarrage et survit au rafraîchissement de la source.
- [ ] Les chaînes d'une source désactivée ou supprimée n'apparaissent pas.

## Règles de gestion

- **RG2** — Une chaîne est identifiée par la paire source + URL de flux ; deux sources peuvent contenir la même chaîne.
- **RG4** — Une source se rafraîchit au lancement si sa dernière mise à jour date de plus de 24 h ; les favoris survivent au rafraîchissement.

## Écrans et composants

| Plateforme | Maquette | Composants (fiches) |
| --- | --- | --- |
| PC | Aucune maquette ne montre l'historique des chaînes live. Candidats : `PC-05-Direct.dc.html` (chips), `PC-04-Accueil.dc.html` (rangées) | VChips, VChannelRow, VRail, VChannelTile |
| Mobile | Idem : `MO-05-Direct.dc.html`, `MO-04-Accueil.dc.html` | VChips, VChannelRow, VRail, VChannelTile |
| TV (jalon 4) | `TV-05-Direct.dc.html` (rangées par catégorie) | VRail, VMediaCard |

## Données

`history` : channel_key, vu_le. Index vu_le. 50 entrées au plus, sans doublon (écriture par US02).

## Notes techniques

À compléter quand l'emplacement sera choisi.

## Hors périmètre

- Écriture de l'historique : US02. Reprise de films et d'épisodes : US08.

## Tests prévus

À définir après validation.
