# T10 — Écrans TV

**Jalon** : J4 · **Version** : v2 · **Priorité** : P2 · **Statut** : En revue

## Récit

Tâche technique : donner à chaque écran sa mise en page TV d'après les maquettes `docs/design/screens/tv/`, sur le socle de T09 (détection, surface 1920×1080, télécommande, tailles `.v-tv` des widgets). Un écran reste un seul fichier, avec une variante `FormFactor.tv`.

## Critères d'acceptation

- [x] Accueil (TV-04) : hero sur toute la hauteur, une seule rangée qui dépasse en bas ; la pilule de navigation n'est visible qu'en haut de l'accueil et réapparaît en remontant ; chaque rangée se cale sur l'élément focalisé ; rangée « Reprendre » en `VMediaCard` de 420 px.
- [x] Direct, niveau 1 *(écart validé le 13/12/2026, au lieu de TV-05)* : l'onglet Direct affiche toutes les catégories sur deux colonnes (← → passent d'une colonne à l'autre, ↑ ↓ font défiler la liste) ; OK sur une catégorie ouvre ses chaînes.
- [x] Direct, niveau 2 *(écart validé le 13/12/2026)* : les chaînes de la catégorie s'affichent comme sur PC (liste et aperçu, PC-05), sans la rangée de chips des catégories ; Retour revient aux catégories, sur la catégorie quittée.
- [x] Guide (TV-06) : aperçu du programme focalisé en haut, grille de 2 h et 6 chaînes à la fois.
- [x] Films et Séries (TV-07, TV-08) : rangées d'affiches de 220 px et chips de catégories ; fiches film et série (TV-09, TV-10) avec Reprendre et Depuis le début, saisons et épisodes.
- [x] Lecteur direct (TV-11) : OK affiche le bandeau d'infos ; ← ouvre la liste des chaînes en surimpression ; ↑/↓ zappent avec un bandeau minimal ; Retour ferme la surcouche puis le lecteur. Lecteur VOD (TV-12) : transport et panneau d'options aux tailles `.v-tv`.
- [x] Recherche (TV-13) : clavier à l'écran `VTvKeyboard` et résultats en `VMediaCard` et `VPoster`.
- [x] Réglages (TV-14) : deux volets, catégories à gauche, détail à droite.
- [x] Sources (TV-03) : liste et panneau de détail (« Rafraîchir maintenant », « Source active », « Supprimer la source »).
- [x] Chaque écran garde le focus visible, se parcourt entièrement à la télécommande et rend le focus au dernier élément focalisé au retour.

## Règles de gestion

Aucune RG nouvelle. Charte : « TV : ce qui change vraiment ». RG15 et RG16 (lancement sur la dernière chaîne) restent à US10.

**Écart validé (13/12/2026)** : Direct TV ne suit pas TV-05 (chaînes en cartes 16:9 groupées par catégorie). Il passe par un écran de catégories sur deux colonnes, puis par la mise en page PC (liste et aperçu) sans la rangée des catégories.

## Écrans et composants

| Plateforme | Maquette | Composants (fiches) |
| --- | --- | --- |
| PC | `PC-05-Direct.dc.html` (niveau 2 de Direct TV) | VChannelRow, VChannelLogo, VPlayerControls |
| Mobile | — | — |
| TV | `TV-03` à `TV-14` (sauf TV-05, remplacé par l'écart ; TV-01 et TV-02 relèvent d'US09) | VHero, VMediaCard, VPoster, VRail, VNavPill, VChips, VEpgGrid, VEpisode, VSettingsGroup, VSourceCard, VPlayerControls, VOptionsPanel, VTvKeyboard, VFocusable ; tuile de catégorie de Direct en `VSettingsRow.link` ; VTvChannelPanel (nouveau, liste des chaînes du lecteur) |

## Données

Aucune table nouvelle. Direct TV lit les catégories et leurs compteurs déjà en base (US03).

## Notes techniques

- Une variante `FormFactor.tv` par écran, jamais un écran dupliqué (CLAUDE.md).
- `VTvKeyboard` est créé par US09 (TV-02) ou par T10 si T10 passe avant ; le premier qui en a besoin le crée.
- Pilule visible seulement en haut de l'accueil : `MainTopBar` est posée par l'écran (ADR 0017).
- Route du niveau 2 de Direct TV à placer pour que Retour revienne aux catégories.

## Hors périmètre

- Écrans Bienvenue et Ajout de source TV (TV-01, TV-02), jumelage : US09.
- Lancement sur la dernière chaîne, Retour du lecteur vers Direct au démarrage : US10.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Accueil TV | widget (TV injectée) | `test/features/home/presentation/home_screen_tv_test.dart` |
| Direct TV, catégories | widget | `test/features/channels/presentation/channels_screen_tv_test.dart` |
| Direct TV, chaînes d'une catégorie, Retour | widget (routeur) | `test/features/channels/presentation/channels_screen_tv_test.dart` |
| Guide TV | widget | `test/features/epg/presentation/guide_screen_tv_test.dart` |
| Films, Séries et fiches TV | widget | `test/features/vod/presentation/vod_tv_test.dart` |
| Lecteurs TV | widget (`PlayerService` factice, touches simulées) | `test/features/player/presentation/player_tv_test.dart` (direct), `test/features/player/presentation/vod_controls_test.dart` (VOD) |
| Recherche TV | widget | `test/features/search/presentation/search_screen_test.dart` (« TV (TV-13) ») |
| Réglages TV | widget | `test/features/settings/presentation/settings_screen_tv_test.dart` |
| Sources TV | widget | `test/features/sources/presentation/sources_screen_tv_test.dart` |
| Focus et parcours de chaque écran | widget | `test/app/tv_screens_traversal_test.dart` ; retour du focus : `vod_tv_test.dart`, `channels_screen_tv_test.dart` |
