# US07 — Regarder une série épisode par épisode

**Jalon** : J3 · **Version** : v1.2 · **Priorité** : P1 · **Statut** : En revue

## Récit

En tant qu'utilisateur, je veux enchaîner les épisodes d'une série.

## Critères d'acceptation

- [x] La fiche série liste les saisons et leurs épisodes, dans l'ordre.
- [x] À la fin d'un épisode, le suivant démarre après un compte à rebours de 10 s, annulable.
- [x] Un épisode déjà vu est signalé dans la liste.

## Règles de gestion

- **RG8** — Pour une série issue d'un M3U, la saison et l'épisode sont extraits du nom (motifs `S01E02`, `1x02`) ; à défaut, l'épisode est rangé dans une saison unique.
- **RG9** — La position de lecture est enregistrée toutes les 10 s et à la sortie du lecteur. Un contenu vu à plus de 90 % est marqué « vu » et quitte la rangée « Reprendre ».
- **RG10** — Les détails (synopsis, casting, liste des épisodes) sont chargés à l'ouverture de la fiche via `get_vod_info` ou `get_series_info`, puis mis en cache 7 jours.

## Écrans et composants

| Plateforme | Maquette | Composants (fiches) |
| --- | --- | --- |
| PC | `docs/design/screens/pc/PC-08-Series.dc.html`, `PC-10-Fiche-serie.dc.html`, `PC-12-Lecteur-VOD.dc.html` (épisode suivant) | VPoster, VRail, VChips, VSearchField, VHero, VSegmented (saisons), VEpisode, VMediaCard, VProgress, VBadge, VUpNext, VPlayerControls |
| Mobile | `docs/design/screens/mobile/MO-08-Series.dc.html`, `MO-10-Fiche-serie.dc.html`, `MO-12-Lecteur-VOD.dc.html` | VMobileHeader, VPoster, VChips (saisons), VEpisode, VMediaCard, VUpNext, VPlayerControls |
| TV (jalon 4) | `docs/design/screens/tv/TV-08-Series.dc.html`, `TV-10-Fiche-serie.dc.html`, `TV-12-Lecteur-VOD.dc.html` | VPoster, VRail, VChips, VEpisode, VMediaCard, VUpNext, VFocusable |

## Données

- `series` : id, source_id, id_fournisseur, titre, affiche, categorie, synopsis, details_maj_le. Index (source_id, id_fournisseur) unique.
- `vod_items` (type épisode, series_id, saison, episode), `vod_details`, `playback_progress` (champ `vu`).

## Notes techniques

- Xtream : `get_series_categories`, `get_series`, `get_series_info` ; URL `/series/{user}/{pass}/{id}.{ext}` à masquer.
- M3U : extraction saison/épisode par RG8 dans le parseur, en isolate.
- Le réglage « Épisode suivant automatique » figure dans les maquettes Réglages (`PC-14`, `MO-14`, `TV-14`) mais pas dans la spec : retenu le 10/12/2026, activé par défaut (ADR 0028).

## Hors périmètre

- Reprise « Reprendre à … » et rangée « Reprendre » : US08.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Saisons et épisodes dans l'ordre | unitaire (RG8 : `S01E02`, `1x02`, sans motif) + base en mémoire (import, rafraîchissement, `get_series_info`) + widget (fiche) | `test/features/vod/data/episode_parser_test.dart`, `test/features/vod/data/series_repository_test.dart`, `test/features/vod/presentation/series_detail_screen_test.dart` |
| Épisode suivant après 10 s, annulable | widget (VUpNext, horloge simulée) | `test/features/player/presentation/up_next_test.dart`, `test/core/design/widgets/v_up_next_test.dart` |
| Épisode vu signalé | base en mémoire (`vu` à plus de 90 %) + widget (VEpisode) | `test/features/vod/data/series_repository_test.dart` (groupe « Progression »), `test/core/design/widgets/v_episode_test.dart`, `test/features/vod/presentation/series_detail_screen_test.dart` |
