# US03 — Retrouver mes chaînes

**Jalon** : J1 · **Version** : MVP · **Priorité** : P0 · **Statut** : À faire

## Récit

En tant qu'utilisateur, je veux chercher et marquer des favoris.

## Critères d'acceptation

- [ ] La recherche filtre dès le 2e caractère, insensible à la casse et aux accents.
- [ ] Les favoris s'affichent dans un onglet dédié et persistent après redémarrage.

## Règles de gestion

La spec ne cite pas de RG dans cette US. Règles rattachées :

- **RG2** — Une chaîne est identifiée par la paire source + URL de flux ; deux sources peuvent contenir la même chaîne.
- **RG4** — Une source se rafraîchit au lancement si sa dernière mise à jour date de plus de 24 h ; les favoris survivent au rafraîchissement.

## Écrans et composants

| Plateforme | Maquette | Composants (fiches) |
| --- | --- | --- |
| PC | `docs/design/screens/pc/PC-05-Direct.dc.html` (champ « Rechercher une chaîne », chip « Favoris ») | VSearchField, VChips, VChannelRow, VChannelLogo, VIconButton (favori), VEmptyState (aucun résultat, favoris vides) |
| Mobile | `docs/design/screens/mobile/MO-05-Direct.dc.html` (bouton « Rechercher », chip « Favoris ») | VSearchField, VChips, VChannelRow, VChannelLogo, VIconButton, VEmptyState |
| TV (jalon 4) | `docs/design/screens/tv/TV-05-Direct.dc.html` (rangée « Favoris »), `TV-13-Recherche.dc.html` | VRail, VMediaCard, VTvKeyboard, VFocusable |

Les écrans de recherche globale `PC-13` et `MO-13` (chaînes, programmes, films, séries) relèvent de US16.

## Données

- `favorites` : channel_key (source + stream_url), ajoute_le. Index : channel_key unique.
- `channels.nom_normalise` et FTS5 sur nom.

## Notes techniques

- Normalisation dans `core/utils/` (minuscules, sans accents), partagée avec le rapprochement EPG de RG3.
- FTS5 (tokenizer `unicode61` avec suppression des diacritiques) ou recherche préfixe sur `nom_normalise` : à choisir au plan selon les mesures sur 10 000 chaînes.
- Les favoris pointent vers la clé stable, jamais vers l'id interne.

### Décisions (30/11/2026)

- Le champ de recherche de Direct porte sur toutes les chaînes des sources actives, quel que soit le groupe sélectionné. Il partage le dépôt de recherche de l'écran Recherche (US16).
- Un favori dont la chaîne a disparu après rafraîchissement est masqué mais conservé en base : il réapparaît si la chaîne revient.
- Onglet Favoris trié par date d'ajout, le plus ancien en premier.

## Hors périmètre

- Historique récent : US12.
- Écran Recherche dédié : US16. Programmes, films et séries : US04, US06.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Recherche dès le 2e caractère, insensible à la casse et aux accents | unitaire (normalisation) + base en mémoire (requête) + widget (rien filtré à 1 caractère) | `test/core/utils/normalize_test.dart`, `test/features/channels/data/channel_search_test.dart`, `test/features/channels/presentation/channel_search_test.dart` |
| Favoris dans un onglet dédié, persistants après redémarrage | base en mémoire (persistance, survie au rafraîchissement) + widget (onglet) | `test/features/channels/data/favorites_dao_test.dart`, `test/features/channels/presentation/favorites_tab_test.dart` |
