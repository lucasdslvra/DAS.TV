# US04 — Voir le programme

**Jalon** : J2 · **Version** : v1.1 · **Priorité** : P1 · **Statut** : En revue

## Récit

En tant qu'utilisateur, je veux savoir ce qui passe maintenant et ensuite.

## Critères d'acceptation

- [x] La liste des chaînes affiche le programme en cours avec une barre de progression.
- [x] Une chaîne sans correspondance EPG n'affiche rien, sans erreur.
- [x] Le guide affiche la journée en moins de 1 s quand les données sont en cache. *(Test sur base en mémoire : 300 chaînes × 4 jours, la journée de toutes les chaînes en moins de 1 s. Mesure en mode profile sur appareil : en dette, voir « À traiter ».)*

## Règles de gestion

- **RG3** — Le rapprochement EPG se fait sur `tvg-id`, puis sur le nom normalisé (minuscules, sans accents ni suffixe HD/FHD) si `tvg-id` est absent.
- **RG5** — L'EPG conserve la veille, le jour et les 2 jours suivants ; le reste est purgé.

## Écrans et composants

| Plateforme | Maquette | Composants (fiches) |
| --- | --- | --- |
| PC | `docs/design/screens/pc/PC-06-Guide.dc.html`, `PC-05-Direct.dc.html` (programme en cours, « Ensuite sur… »), `PC-11-Lecteur-direct.dc.html` (infos programme) | VEpgGrid, VChannelRow, VChannelLogo, VProgress, VChips (jours), VSegmented, VBadge |
| Mobile | `docs/design/screens/mobile/MO-06-Guide.dc.html`, `MO-05-Direct.dc.html` | VEpgGrid, VChannelRow, VProgress, VChips, VMobileHeader |
| TV (jalon 4) | `docs/design/screens/tv/TV-06-Guide.dc.html` (aperçu du programme focalisé, 2 h × 6 chaînes), `TV-05-Direct.dc.html` | VEpgGrid, VChips, VChannelLogo, VFocusable |

## Données

- `epg_channels` : id (tvg-id), nom, logo, origine (pages, fournisseur).
- `programmes` : epg_channel_id, debut_utc, fin_utc, titre, description, categorie, image. Index (epg_channel_id, debut_utc).
- `sources.epg_url`.
- Migration drift : ajout des deux tables.

## Notes techniques

- Source publique : `index.json` du pipeline sur GitHub Pages, puis seulement les fichiers jour des chaînes affichées, avec `If-None-Match` (ETag). Refuser poliment un `schema` plus récent ; afficher `generatedAt`. Les `tvg-id` sont encodés (`encodeURIComponent`) dans les chemins.
- Source fournisseur : XMLTV (souvent `.xml.gz`) téléchargé en flux, décompressé, parsé dans un isolate avec l'API événementielle de `xml`, inséré par lots ; horaires `20261127203000 +0100` convertis en UTC ; filtrer sur les chaînes de la playlist.
- Hors ligne : l'EPG en cache reste consultable.
- Dépend du repo `epg-pipeline` (hors de cette app).

### Décisions (30/11/2026)

- Priorité par chaîne : l'EPG de la source (URL EPG saisie, `url-tvg` de la playlist ou `xmltv.php` Xtream) passe avant l'EPG public, qui sert de repli.
- URL GitHub Pages du pipeline : constante de build (`--dart-define=EPG_BASE_URL=…`) avec une valeur par défaut. Pas de réglage dans l'app.
- Purge RG5 au lancement et après chaque import d'EPG.
- Normalisation RG3 : en plus de HD et FHD, retirer SD, UHD, 4K, 1080p, 720p et HEVC, ainsi que la ponctuation et les espaces multiples. « +1 » est conservé (chaîne décalée distincte).

### Décisions (06/12/2026)

- **EPG public mis de côté** (T08) : seul le guide de chaque source sert (Xtream `xmltv.php`, `url-tvg` de la playlist M3U ou champ « Guide des programmes »). La note technique sur `index.json` et les ETag attend T08.
- **RG3** : le nom sert aussi quand le `tvg-id` existe mais est absent du guide. Le rapprochement ne regarde que le guide de la source de la chaîne. Il est calculé à l'import (colonne `channels.epg_channel_id`), pas à l'affichage (ADR 0025).
- **Direct** : rien sous une chaîne sans programme en cours. L'aperçu PC montre la chaîne et les horaires, le titre, la description, puis « Ensuite sur … » (2 programmes).
- **Guide** : onglet de la navigation principale (PC et mobile). Jours de la veille à J+2, « Maintenant ». PC : un clic choisit un programme (panneau du bas, « Regarder »), un double-clic ou Entrée lance la chaîne. Mobile : un tap lance la chaîne. Aucun guide : écran vide qui renvoie vers Sources.
- **Lecteur** : titre du programme, chaîne (et catégorie sur PC), barre de temps du direct, « Ensuite … », bouton Guide.
- **Accueil** : hero et carte vedette avec le programme en cours, son image s'il en a une, l'avancement et le temps restant ; bouton Guide du hero ; tuiles avec programme, avancement et heure de fin.
- **Recherche** (US16) : avec un guide, chips Tout, Chaînes, Programmes. Section Programmes : en cours (badge DIRECT, ouvre la chaîne) ou à venir (jour et heure, ouvre le Guide). Programme en cours sous les chaînes trouvées.
- **Sources** : méta « Guide : fournisseur » (PC) et « Mise à jour du guide… » pendant l'import du guide.
- **Purge RG5** au lancement, avant le rafraîchissement des sources.
- **Guide depuis un fichier local** (écart du 06/12/2026) : « Choisir un fichier… » sous le champ Guide (Ajout et Modifier) lit un XMLTV `.xml` ou `.xml.gz` de l'appareil, sans le copier. Seul son nom est gardé ; il n'est jamais relu au rafraîchissement. Sources affiche « Guide : fichier local » (PC), ou « Guide illisible » si la lecture échoue après Modifier (ADR 0025).
- **Guide par défaut** (écart du 06/12/2026, ADR 0026) : guide public epgshare01, proposé une fois après l'ajout d'une source, et dans Réglages et l'écran Guide vide ; téléchargé seulement après « Activer ». Il sert en repli aux chaînes sans correspondance dans le guide de leur source, avec une préférence pour le pays de l'appareil entre homonymes. Mise à jour une fois par jour app ouverte, en Wi-Fi sur téléphone, sans ETag inchangé. Un seul guide est gardé, sans fichier ni place perdue. Ligne « Guide des programmes » des Réglages.
- Hors de cette US : `get_short_epg`, version TV.

## Hors périmètre

- Pipeline EPG GitHub Actions (repo séparé) : voir « À traiter » de `PROGRESS.md`.
- `get_short_epg` et `xmltv.php` Xtream : US05 (`get_short_epg` non utilisé, voir « À traiter »).
- EPG public : T08, mis de côté le 06/12/2026.
- Catch-up / replay : v1.2, sans US à ce jour.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Programme en cours avec barre de progression | unitaire (clé RG3, rapprochement, programme en cours) + widget (Direct, aperçu PC, lecteur, Accueil, Recherche) | `test/core/utils/epg_key_test.dart`, `test/features/epg/data/epg_matcher_test.dart`, `test/features/epg/domain/programme_test.dart`, `test/features/channels/presentation/channel_row_programme_test.dart`, `test/features/player/presentation/live_player_programme_test.dart`, `test/features/home/presentation/home_programme_test.dart`, `test/features/search/presentation/search_screen_test.dart` |
| Chaîne sans correspondance : rien, sans erreur | unitaire + widget | `test/features/epg/data/epg_matcher_test.dart`, `test/features/channels/presentation/channel_row_programme_test.dart`, `test/features/epg/presentation/guide_screen_test.dart` |
| Guide de la journée en moins de 1 s en cache | base en mémoire (300 chaînes × 4 jours) + widget (Guide) ; mesure en mode profile en dette | `test/features/epg/data/programmes_dao_test.dart`, `test/features/epg/presentation/guide_screen_test.dart` |

Aussi : purge RG5 au lancement (`test/features/epg/presentation/startup_purge_test.dart`), guide `url-tvg` des M3U (`epg_matcher_test.dart`), méta et progression du guide dans Sources (`sources_screen_test.dart`), guide par défaut (`default_guide_import_test.dart`, `default_guide_store_test.dart`, `default_guide_controller_test.dart`, `network_client_test.dart`, `add_source_screen_test.dart`, `settings_screen_test.dart`, `guide_screen_test.dart`, `sources_screen_test.dart`, `startup_purge_test.dart`), guide depuis un fichier local (`epg_import_test.dart`, `epg_matcher_test.dart`, `xtream_import_test.dart`, `source_refresh_test.dart`, `add_source_screen_test.dart`, `edit_source_test.dart`, `sources_screen_test.dart`), migration v4 → v5 (`migration_test.dart`).

Fixtures `test/fixtures/xmltv/` : XMLTV valide (`guide.xml`), `.xml.gz` et XMLTV tronqué produits à la volée dans les tests. Le JSON Pages au `schema` inconnu attend T08.
