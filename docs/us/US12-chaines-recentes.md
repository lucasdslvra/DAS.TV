# US12 — Revoir mes chaînes récentes

**Jalon** : J1 · **Version** : MVP · **Priorité** : P0 · **Statut** : Terminé (06/12/2026)

> **US ajoutée (validée le 06/12/2026, MVP).** La spec met l'historique au MVP, mais US3 ne couvre que la recherche et les favoris. L'enregistrement de l'historique est déjà fait par US02, et l'Accueil (US14) s'en sert pour son hero. Décision du 06/12/2026 : l'historique s'affiche dans une rangée « Récemment regardées » de l'Accueil, sous la rangée Favoris. Pas de chip « Récents » dans Direct pour l'instant.

### Ce que dit la spec

- Périmètre : « P0 | Favoris et historique récent | MVP ».
- Plan, jalon 1 : « Sources M3U, liste par groupe, recherche, favoris, historique ».
- Modèle : table `history` (channel_key, vu_le), clé stable qui survit au rafraîchissement.

## Récit

En tant qu'utilisateur, je veux retrouver les chaînes que j'ai regardées récemment pour y revenir sans les chercher.

## Critères d'acceptation

- [x] Une rangée « Récemment regardées », sur l'Accueil sous la rangée Favoris, affiche les chaînes récentes de la plus récente à la plus ancienne ; un appui lance la lecture.
- [x] Sans historique, la rangée est masquée.
- [x] L'historique persiste après redémarrage et survit au rafraîchissement de la source.
- [x] Les chaînes d'une source désactivée ou supprimée n'apparaissent pas.

## Règles de gestion

- **RG2** — Une chaîne est identifiée par la paire source + URL de flux ; deux sources peuvent contenir la même chaîne.
- **RG4** — Une source se rafraîchit au lancement si sa dernière mise à jour date de plus de 24 h ; les favoris survivent au rafraîchissement.

## Écrans et composants

| Plateforme | Maquette | Composants (fiches) |
| --- | --- | --- |
| PC | Pas de maquette de l'historique live : rangée sur le modèle de la rangée Favoris de `PC-04-Accueil.dc.html` | VRail, VChannelTile |
| Mobile | Idem, `MO-04-Accueil.dc.html` | VRail, VChannelTile |
| TV (jalon 4) | `TV-05-Direct.dc.html` (rangées par catégorie) | VRail, VMediaCard |

## Données

`history` : channel_key, vu_le. Index vu_le. 50 entrées au plus, sans doublon (écriture par US02).

## Notes techniques

- Aucun composant nouveau : `VRail` et `VChannelTile` existent depuis US14, comme la rangée Favoris de `home_screen.dart`.
- `HistoryRepository.watchRecent()` : `history` jointe à `channels` et aux sources actives, triée par `vu_le` décroissant. `watchLastWatched()` (hero) passe par la même requête, limitée à une ligne.
- Décisions du plan (06/12/2026) : la chaîne du hero figure aussi dans la rangée ; toutes les entrées sont affichées (50 au plus, liste construite à la demande) ; pas de « Tout voir » (pas d'écran Historique) ; une tuile récente zappe dans toutes les chaînes des sources actives, comme Direct (« Toutes »), et non dans l'historique (demande du 06/12/2026).
- Écart entre rangées repris des maquettes : 36 px sur PC (PC-04), 14 px sur mobile (MO-04), dans `VerreMetrics.homeRailGap` et `homeRailGapMobile`.

## Hors périmètre

- Écriture de l'historique : US02. Reprise de films et d'épisodes : US08.
- Chip « Récents » dans Direct : plus tard, aucune maquette (« À traiter » de `PROGRESS.md`).
- Rangée TV (jalon 4).

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Rangée sous Favoris, de la plus récente à la plus ancienne, sans « Tout voir » ; un appui lance la lecture et zappe dans toutes les chaînes, comme Direct | widget (dépôts simulés, PC et mobile) ; ordre en base | `test/features/home/presentation/home_screen_test.dart`, `test/features/channels/data/history_dao_test.dart` |
| Rangée masquée sans historique | widget (PC et mobile) | `test/features/home/presentation/home_screen_test.dart` |
| Persistance au redémarrage | base sur fichier temporaire, fermée puis rouverte | `test/features/channels/data/history_dao_test.dart` |
| Survit au rafraîchissement | import réel, rafraîchi puis restauré | `test/features/sources/data/source_refresh_test.dart` |
| Sources désactivées ou supprimées exclues ; chaîne disparue ignorée | base en mémoire | `test/features/channels/data/history_dao_test.dart` |
| Texte agrandi à 200 % | widget (PC et mobile, sombre et clair) | `test/features/home/presentation/home_screen_test.dart` |
