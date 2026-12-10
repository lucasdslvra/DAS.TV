# US06 — Parcourir et lancer un film

**Jalon** : J3 · **Version** : v1.2 · **Priorité** : P1 · **Statut** : En revue

## Récit

En tant qu'utilisateur, je veux trouver un film dans le catalogue de mon fournisseur et le regarder.

## Critères d'acceptation

- [x] Les catégories de films s'affichent avec leurs affiches.
- [x] La recherche trouve un film par son titre, sans tenir compte des accents ni de la casse.
- [x] La fiche affiche synopsis, durée et année quand le fournisseur les fournit.
- [x] Le lecteur permet pause, avance et retour de 10 s, et déplacement libre dans la barre de progression.

## Règles de gestion

- **RG7** — Dans une playlist M3U, une entrée est un film ou un épisode si son URL contient `/movie/` ou `/series/`, se termine par `.mp4`, `.mkv` ou `.avi`, ou si son `group-title` commence par un préfixe configurable (« VOD », « Films », « Séries »). Le reste est classé en live.
- **RG10** — Les détails (synopsis, casting, liste des épisodes) sont chargés à l'ouverture de la fiche via `get_vod_info` ou `get_series_info`, puis mis en cache 7 jours.
- **RG11** — Un catalogue Xtream peut dépasser plusieurs dizaines de milliers d'entrées : chargement par catégorie, affiches chargées à l'affichage, cache disque des images plafonné (500 Mo par défaut, réglable).

## Écrans et composants

| Plateforme | Maquette | Composants (fiches) |
| --- | --- | --- |
| PC | `docs/design/screens/pc/PC-07-Films.dc.html`, `PC-09-Fiche-film.dc.html`, `PC-12-Lecteur-VOD.dc.html` | VPoster, VRail, VChips, VSearchField, VMediaCard, VHero, VBadge, VButton, VPlayerControls, VOptionsPanel |
| Mobile | `docs/design/screens/mobile/MO-07-Films.dc.html`, `MO-09-Fiche-film.dc.html`, `MO-12-Lecteur-VOD.dc.html` | VMobileHeader, VSegmented, VPoster (grille 3 colonnes), VRail, VChips, VHero, VButton, VPlayerControls |
| TV (jalon 4) | `docs/design/screens/tv/TV-07-Films.dc.html`, `TV-09-Fiche-film.dc.html`, `TV-12-Lecteur-VOD.dc.html` | VPoster, VRail, VChips, VHero, VPlayerControls, VFocusable |

## Données

- `vod_items` : id, source_id, type (film, épisode), stream_url, titre, titre_normalise, affiche, categorie, annee, duree_s, note, extension, series_id, saison, episode. Index : (source_id, stream_url) unique ; series_id ; FTS5 sur titre.
- `vod_details` : content_key, synopsis, casting, realisateur, genre, bande_annonce, maj_le. Index : content_key unique.
- Migration drift : ajout des tables v1.2.

## Notes techniques

- Xtream : `get_vod_categories`, `get_vod_streams`, `get_vod_info` ; URL `/movie/{user}/{pass}/{id}.{ext}` à masquer partout.
- Écran Films (spec) : grille d'affiches par catégorie, recherche, filtres genre et année, rangée « Reprendre » (US08).
- Le préfixe configurable de RG7 apparaît dans Réglages (`PC-14` : « Préfixes films et séries »).
- Lecteur via `PlayerService`, mode VOD.

## Hors périmètre

- Reprise de lecture et rangée « Reprendre » : US08.
- Séries : US07.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Catégories avec affiches | widget (dépôt simulé) | `test/features/vod/presentation/movies_screen_test.dart` |
| Recherche par titre, sans accents ni casse | base en mémoire (FTS5) | `test/features/vod/data/vod_search_test.dart` |
| Fiche : synopsis, durée, année si fournis | unitaire (`get_vod_info` simulé, cache 7 jours) + widget | `test/features/vod/data/vod_details_repository_test.dart`, `test/features/vod/presentation/movie_detail_screen_test.dart` |
| Pause, ±10 s, déplacement libre | widget (`PlayerService` factice) | `test/features/player/presentation/vod_controls_test.dart` |
