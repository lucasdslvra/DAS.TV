# US03 — Retrouver mes chaînes

**Jalon** : J1 · **Version** : MVP · **Priorité** : P0 · **Statut** : En revue

## Récit

En tant qu'utilisateur, je veux chercher et marquer des favoris.

## Critères d'acceptation

- [x] La recherche filtre dès le 2e caractère, insensible à la casse et aux accents.
- [x] Les favoris s'affichent dans un onglet dédié et persistent après redémarrage.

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

### Décisions (06/12/2026, plan US03)

- Recherche par `LIKE '%q%'` sur `nom_normalise`, pas FTS5 : environ 6 ms sur 10 000 chaînes, et elle trouve le texte au milieu d'un mot ([ADR 0016](../adr/0016-recherche-de-chaines.md)).
- `normalizeName` élargie (lettres latines d'Europe centrale, du Nord et de Turquie, accents combinants) ; migration 1 → 2 qui recalcule `nom_normalise`.
- Chip « Favoris » en premier, « Toutes » choisi par défaut. Choisir un chip efface la recherche.
- Cœur dans l'aperçu PC (PC-05) et dans le transport du lecteur, sur PC (PC-11) et sur mobile (absent de MO-11).
- Texte indicatif du champ : « Rechercher une chaîne » (pas « Chaînes, programmes » : les programmes arrivent avec US04).

## Hors périmètre

- Historique récent : US12.
- Écran Recherche dédié : US16. Programmes, films et séries : US04, US06.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Recherche dès le 2e caractère, insensible à la casse et aux accents | unitaire (normalisation) + base en mémoire (requête, jokers, sources actives, 10 000 chaînes) + widget (rien filtré à 1 caractère, état vide, file de zapping) | `test/core/utils/name_normalizer_test.dart`, `test/features/channels/data/channel_search_test.dart`, `test/features/channels/presentation/channel_search_test.dart` |
| Favoris dans un onglet dédié, persistants après redémarrage | base sur disque rouverte (redémarrage) et en mémoire (ordre, survie au rafraîchissement, source désactivée ou supprimée) + widget (onglet, état vide, cœur de l'aperçu et du lecteur) | `test/features/channels/data/favorites_dao_test.dart`, `test/features/channels/presentation/favorites_tab_test.dart`, `test/features/player/presentation/live_player_screen_test.dart` |
| (Décision) Migration de `nom_normalise` | migration v1 → v2 avec données | `test/core/database/app_database/migration_test.dart` |
| Composants | widget (tailles, focus, effacement, Échap, 200 %) | `test/core/design/widgets/v_search_field_test.dart`, `test/core/design/widgets/v_empty_state_test.dart` |
