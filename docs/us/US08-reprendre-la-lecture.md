# US08 — Reprendre là où je me suis arrêté

**Jalon** : J3 · **Version** : v1.2 · **Priorité** : P1 · **Statut** : En revue

## Récit

En tant qu'utilisateur, je veux retrouver ma position dans un film ou un épisode.

## Critères d'acceptation

- [x] Rouvrir un contenu entamé propose « Reprendre à 42:10 » ou « Depuis le début ».
- [x] La rangée « Reprendre » liste les contenus entamés, du plus récent au plus ancien.
- [x] La progression survit au rafraîchissement de la source.
- [x] Une playlist M3U qui contient des films est répartie selon RG7 sans aucune configuration.

## Règles de gestion

- **RG7** — Dans une playlist M3U, une entrée est un film ou un épisode si son URL contient `/movie/` ou `/series/`, se termine par `.mp4`, `.mkv` ou `.avi`, ou si son `group-title` commence par un préfixe configurable (« VOD », « Films », « Séries »). Le reste est classé en live.
- **RG9** — La position de lecture est enregistrée toutes les 10 s et à la sortie du lecteur. Un contenu vu à plus de 90 % est marqué « vu » et quitte la rangée « Reprendre ».

## Écrans et composants

| Plateforme | Maquette | Composants (fiches) |
| --- | --- | --- |
| PC | `docs/design/screens/pc/PC-09-Fiche-film.dc.html`, `PC-10-Fiche-serie.dc.html`, `PC-04-Accueil.dc.html` (rangée « Reprendre »), `PC-07-Films.dc.html`, `PC-08-Series.dc.html` | VButton, VDialog, VRail, VMediaCard, VProgress |
| Mobile | `docs/design/screens/mobile/MO-09-Fiche-film.dc.html` (feuille de choix), `MO-10-Fiche-serie.dc.html`, `MO-04-Accueil.dc.html`, `MO-07-Films.dc.html`, `MO-08-Series.dc.html` | VDialog (feuille), VButton, VRail, VMediaCard, VProgress |
| TV (jalon 4) | `docs/design/screens/tv/TV-09-Fiche-film.dc.html`, `TV-04-Accueil.dc.html` | VButton, VRail, VMediaCard, VProgress, VFocusable |

## Données

- `playback_progress` : content_key (source + URL), position_s, duree_s, vu, maj_le. Index : content_key unique ; maj_le.

## Notes techniques

- Clé stable source + URL, comme les favoris : la progression survit au rafraîchissement ([ADR 0002](../adr/0002-urls-de-flux-et-identifiants.md)).
- Durées au format de la charte (« Reprendre à 42:10 », « 1 h 02 restante »).
- Le classifieur RG7 existe depuis US01 (films et séries masqués au MVP). Le 4e critère, gardé ici tel que la spec l'écrit, vérifie qu'en v1.2 ces entrées sont importées et rangées dans Films et Séries.

## Hors périmètre

- Reprise des chaînes live : sans objet (voir US10 pour la dernière chaîne au démarrage sur TV).

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| « Reprendre à 42:10 » ou « Depuis le début » | widget (fiche avec progression simulée) | `test/features/vod/presentation/resume_prompt_test.dart` |
| Rangée « Reprendre » du plus récent au plus ancien | base en mémoire (tri par maj_le, exclusion des `vu`) | `test/features/vod/data/playback_progress_dao_test.dart` |
| Progression conservée après rafraîchissement | base en mémoire (réimport de la source) | `test/features/vod/data/progress_survives_refresh_test.dart` |
| M3U avec films réparti selon RG7 | unitaire (classifieur, fixture mixte) | `test/features/sources/data/m3u_classifier_test.dart` |
