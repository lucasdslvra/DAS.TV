# Spécification technico-fonctionnelle — Lecteur IPTV multiplateforme

27 novembre 2026 · Lucas

## Contexte et objectifs

Le projet livre un lecteur IPTV gratuit et open source pour Android, iOS, Windows et Linux, développé en une seule base de code Flutter et sans backend. L'utilisateur y ajoute ses propres sources (playlist M3U ou compte Xtream Codes) ; l'application ne fournit aucun contenu.

Le guide des programmes (EPG) issu de sources publiques est pré-traité par un job planifié GitHub Actions et publié en JSON statique sur GitHub Pages. L'EPG propre à chaque fournisseur reste parsé dans l'application, pour ne jamais faire transiter d'identifiants par un serveur tiers.

**Objectifs mesurables**

- Lancer une chaîne en moins de 3 secondes après le tap, sur une connexion de 20 Mbit/s ou plus.
- Importer une playlist de 10 000 entrées en moins de 10 secondes sur un smartphone milieu de gamme, sans figer l'interface.
- Afficher la grille EPG d'une journée en moins de 1 seconde une fois les données en cache.
- Publier les binaires des 4 plateformes depuis un seul tag Git, sans étape manuelle.
- Coût d'exploitation : 0 € par mois, aucune publication sur les stores, distribution uniquement par GitHub.

## Périmètre

Le MVP (P0) couvre l'import d'une source, la navigation dans les chaînes et la lecture. Tout le reste attend une version ultérieure.

| Priorité | Fonctionnalité | Version |
| --- | --- | --- |
| P0 | Import M3U/M3U8 par URL ou fichier local | MVP |
| P0 | Liste des chaînes par groupe, recherche | MVP |
| P0 | Lecteur live plein écran, reconnexion automatique | MVP |
| P0 | Favoris et historique récent | MVP |
| P0 | Plusieurs sources, activation/désactivation | MVP |
| P1 | EPG : programme en cours et suivant, grille journée | v1.1 |
| P1 | Pipeline EPG GitHub Actions + Pages | v1.1 |
| P1 | Connexion Xtream Codes (live) | v1.1 |
| P1 | Films et séries (Xtream et M3U), reprise de lecture | v1.2 |
| P1 | Catch-up / replay quand la source le propose | v1.2 |
| P2 | Picture-in-picture (Android, iOS) | Plus tard |
| P2 | Synchronisation multi-appareils | Plus tard |
| P2 | Version Android TV / Fire TV : navigation télécommande, jumelage par QR code, lancement sur la dernière chaîne | v2 (jalon 4) |

**Hors périmètre**

- Fournir ou suggérer des playlists : risque légal.
- Enregistrement des flux (DVR) : complexité de stockage et zone juridique floue.
- Comptes utilisateurs et backend applicatif : contraire à l'objectif de coût nul.
- Chromecast / AirPlay : à réévaluer après la v1.2.
- macOS et web : non visés, même si Flutter les permettrait.

La version Android TV / Fire TV est listée en P2 : l'architecture doit déjà permettre une navigation au focus (D-pad) sans réécrire les écrans.

## Spécifications fonctionnelles

L'application compte 6 écrans au MVP, plus 3 pour les films et séries en v1.2 ; un utilisateur qui possède déjà une URL de playlist doit regarder sa première chaîne en moins de 1 minute.

### Écrans

| Écran | Rôle | Contenu principal |
| --- | --- | --- |
| Accueil vide (onboarding) | Premier lancement sans source | Explication courte, bouton « Ajouter une source », rappel que l'app ne fournit aucun contenu |
| Sources | Gérer les sources | Liste des sources, ajout M3U / Xtream, rafraîchissement, suppression, URL EPG associée |
| Chaînes | Parcourir | Onglets par groupe, recherche, favoris, logo, programme en cours (v1.1) |
| Lecteur | Regarder | Vidéo plein écran, zapping haut/bas, pistes audio et sous-titres, infos programme |
| Guide (v1.1) | Grille EPG | Chaînes en lignes, temps en colonnes, ligne « maintenant », navigation par jour |
| Réglages | Configurer | En-têtes HTTP par défaut, taille du buffer, thème, langue, vider le cache |

### Règles de gestion

- **RG1** — Une source a un nom unique, un type (M3U ou Xtream) et une URL EPG facultative.
- **RG2** — Une chaîne est identifiée par la paire source + URL de flux ; deux sources peuvent contenir la même chaîne.
- **RG3** — Le rapprochement EPG se fait sur `tvg-id`, puis sur le nom normalisé (minuscules, sans accents ni suffixe HD/FHD) si `tvg-id` est absent.
- **RG4** — Une source se rafraîchit au lancement si sa dernière mise à jour date de plus de 24 h ; les favoris survivent au rafraîchissement.
- **RG5** — L'EPG conserve la veille, le jour et les 2 jours suivants ; le reste est purgé.
- **RG6** — Les identifiants Xtream sont stockés dans le coffre sécurisé du système, jamais en clair dans SQLite.

### User stories (MVP et v1.1)

**US1 — Ajouter une playlist M3U.** En tant qu'utilisateur, je veux coller l'URL de ma playlist pour retrouver mes chaînes.

- [ ] Une URL valide affiche les chaînes groupées par `group-title`.
- [ ] Un fichier local .m3u ou .m3u8 est accepté.
- [ ] Une URL injoignable ou un contenu non M3U affiche une erreur claire, sans plantage.
- [ ] L'interface reste fluide pendant l'import (barre de progression).

**US2 — Regarder une chaîne.** En tant qu'utilisateur, je veux lancer une chaîne d'un tap.

- [ ] La lecture démarre en moins de 3 s sur une connexion correcte.
- [ ] Une coupure réseau déclenche une reconnexion automatique (3 essais, délai croissant), puis un message.
- [ ] Les pistes audio et sous-titres du flux sont sélectionnables.
- [ ] Le zapping chaîne précédente/suivante fonctionne dans le groupe courant.

**US3 — Retrouver mes chaînes.** En tant qu'utilisateur, je veux chercher et marquer des favoris.

- [ ] La recherche filtre dès le 2e caractère, insensible à la casse et aux accents.
- [ ] Les favoris s'affichent dans un onglet dédié et persistent après redémarrage.

**US4 — Voir le programme (v1.1).** En tant qu'utilisateur, je veux savoir ce qui passe maintenant et ensuite.

- [ ] La liste des chaînes affiche le programme en cours avec une barre de progression.
- [ ] Une chaîne sans correspondance EPG n'affiche rien, sans erreur.
- [ ] Le guide affiche la journée en moins de 1 s quand les données sont en cache.

**US5 — Se connecter en Xtream (v1.1).** En tant qu'utilisateur, je veux saisir serveur, identifiant et mot de passe.

- [ ] Des identifiants invalides affichent l'erreur renvoyée par le serveur.
- [ ] La date d'expiration du compte est affichée sur la fiche de la source.
- [ ] L'EPG du fournisseur est récupéré via `xmltv.php` et parsé localement.

### Films et séries (v1.2)

Les films et séries viennent de l'API Xtream ou de playlists M3U qui les mélangent aux chaînes ; ils ont leurs propres écrans, une fiche détail et une reprise de lecture.

| Écran | Rôle | Contenu principal |
| --- | --- | --- |
| Films | Parcourir le catalogue | Grille d'affiches par catégorie, recherche, filtres genre et année, rangée « Reprendre » |
| Séries | Parcourir le catalogue | Grille d'affiches par catégorie, recherche, rangée « Reprendre » |
| Fiche détail | Choisir quoi regarder | Affiche, synopsis, durée, année, note, casting si fourni ; pour une série, sélecteur de saison et épisodes avec leur progression |
| Lecteur (mode VOD) | Regarder | Barre de progression, avance et retour de 10 s, pistes audio et sous-titres, épisode suivant automatique |

**Règles de gestion**

- **RG7** — Dans une playlist M3U, une entrée est un film ou un épisode si son URL contient `/movie/` ou `/series/`, se termine par `.mp4`, `.mkv` ou `.avi`, ou si son `group-title` commence par un préfixe configurable (« VOD », « Films », « Séries »). Le reste est classé en live.
- **RG8** — Pour une série issue d'un M3U, la saison et l'épisode sont extraits du nom (motifs `S01E02`, `1x02`) ; à défaut, l'épisode est rangé dans une saison unique.
- **RG9** — La position de lecture est enregistrée toutes les 10 s et à la sortie du lecteur. Un contenu vu à plus de 90 % est marqué « vu » et quitte la rangée « Reprendre ».
- **RG10** — Les détails (synopsis, casting, liste des épisodes) sont chargés à l'ouverture de la fiche via `get_vod_info` ou `get_series_info`, puis mis en cache 7 jours.
- **RG11** — Un catalogue Xtream peut dépasser plusieurs dizaines de milliers d'entrées : chargement par catégorie, affiches chargées à l'affichage, cache disque des images plafonné (500 Mo par défaut, réglable).

**US6 — Parcourir et lancer un film.** En tant qu'utilisateur, je veux trouver un film dans le catalogue de mon fournisseur et le regarder.

- [ ] Les catégories de films s'affichent avec leurs affiches.
- [ ] La recherche trouve un film par son titre, sans tenir compte des accents ni de la casse.
- [ ] La fiche affiche synopsis, durée et année quand le fournisseur les fournit.
- [ ] Le lecteur permet pause, avance et retour de 10 s, et déplacement libre dans la barre de progression.

**US7 — Regarder une série épisode par épisode.** En tant qu'utilisateur, je veux enchaîner les épisodes d'une série.

- [ ] La fiche série liste les saisons et leurs épisodes, dans l'ordre.
- [ ] À la fin d'un épisode, le suivant démarre après un compte à rebours de 10 s, annulable.
- [ ] Un épisode déjà vu est signalé dans la liste.

**US8 — Reprendre là où je me suis arrêté.** En tant qu'utilisateur, je veux retrouver ma position dans un film ou un épisode.

- [ ] Rouvrir un contenu entamé propose « Reprendre à 42:10 » ou « Depuis le début ».
- [ ] La rangée « Reprendre » liste les contenus entamés, du plus récent au plus ancien.
- [ ] La progression survit au rafraîchissement de la source.
- [ ] Une playlist M3U qui contient des films est répartie selon RG7 sans aucune configuration.

### Version TV (jalon 4)

La version Android TV / Fire TV reprend les maquettes et composants déjà réalisés, avec deux fonctions propres : l'ajout d'une source depuis le téléphone par QR code, et le lancement direct sur la dernière chaîne, comme un téléviseur classique.

**Règles de gestion**

- **RG12** — Le jumelage n'existe que sur l'écran « Ajouter une source » de l'app TV. Le serveur local démarre à l'ouverture de cet écran et s'arrête après une source reçue, une sortie de l'écran ou 5 minutes d'inactivité.
- **RG13** — Le QR code contient l'adresse locale de la TV, le port et un jeton à usage unique. Une requête sans jeton valide est refusée ; le jeton expire avec le serveur.
- **RG14** — Une source reçue par jumelage suit les mêmes contrôles qu'une saisie manuelle (US1, US5) avant d'être enregistrée.
- **RG15** — Le réglage « Lancer la dernière chaîne au démarrage », dans Réglages TV, rouvre en plein écran la dernière chaîne live regardée. Il est désactivé par défaut ; les films et séries ne sont pas concernés.
- **RG16** — Si cette chaîne est introuvable (source supprimée ou désactivée) ou ne démarre pas en 10 s, l'app ouvre l'accueil avec un message, sans boucle de reconnexion.

**US9 — Ajouter une source depuis mon téléphone.** En tant qu'utilisateur TV, je veux scanner un QR code pour éviter de taper une URL ou un mot de passe à la télécommande.

- [ ] L'écran « Ajouter une source » de la TV affiche un QR code et l'adresse en clair, pour une saisie manuelle de secours.
- [ ] Le scan ouvre dans le navigateur du téléphone un formulaire M3U ou Xtream servi par la TV, sans installer d'app.
- [ ] Après envoi, la TV affiche la nouvelle source et le téléphone une confirmation.
- [ ] Un deuxième envoi avec le même jeton est refusé.
- [ ] Si le téléphone n'est pas sur le même réseau, l'écran TV explique le problème après 60 s sans connexion.

**US10 — Retrouver ma chaîne en allumant la TV.** En tant qu'utilisateur TV, je veux que l'app reprenne directement la dernière chaîne.

- [ ] Réglage activé : l'app ouvre la dernière chaîne live en plein écran dès le démarrage.
- [ ] Le bouton Retour depuis ce lecteur mène à la liste des chaînes, pas à la sortie de l'app.
- [ ] Réglage désactivé : l'app ouvre l'accueil.
- [ ] Chaîne indisponible : comportement de RG16.

## Architecture technique globale

L'architecture tient en deux blocs indépendants : l'application, qui parle directement au fournisseur, et un pipeline EPG statique sur GitHub. Aucun serveur applicatif n'est à maintenir.

```mermaid
flowchart LR
  subgraph App["App Flutter sur l'appareil"]
    UI["Interface<br/>Sources, chaînes, guide, réglages"]
    Player["Lecteur media_kit (libmpv)<br/>HLS, MPEG-TS, pistes audio"]
    Store["Stockage local<br/>SQLite (drift) : chaînes, EPG, favoris<br/>Coffre système : identifiants Xtream"]
  end
  Provider["Fournisseur IPTV<br/>Playlist M3U ou API Xtream<br/>Flux vidéo, XMLTV du fournisseur"]
  subgraph GH["GitHub (offre gratuite)"]
    Pages["GitHub Pages<br/>index.json + JSON par chaîne et jour"]
    Actions["GitHub Actions<br/>Cron 6 h : récupère, découpe, valide"]
  end
  Public["Sources EPG publiques<br/>Fichiers XMLTV, grabber iptv-org"]

  App -->|"M3U, Xtream, flux"| Provider
  App -->|"JSON EPG"| Pages
  Actions -->|publie| Pages
  Public -->|XMLTV| Actions
```

L'application lit les flux et l'API du fournisseur en direct, et ne télécharge que des fichiers statiques depuis GitHub Pages ; le seul traitement serveur est le job planifié qui prépare ces fichiers.

La version TV ajoute un seul élément : un serveur HTTP local et temporaire, ouvert par l'app TV pendant le jumelage par QR code et joignable uniquement depuis le réseau Wi-Fi. Aucun serveur extérieur n'intervient, l'objectif zéro backend est donc respecté.

## Application cliente

L'application est en Flutter (Dart), avec media_kit (libmpv) pour la lecture et SQLite via drift pour le stockage local. Chaque dépendance ci-dessous couvre les 4 plateformes cibles.

### Stack

| Besoin | Paquet | Remarque |
| --- | --- | --- |
| Lecture vidéo | `media_kit`, `media_kit_video`, `media_kit_libs_video` | libmpv : HLS, MPEG-TS, H.264/HEVC, AC3, pistes multiples |
| Gestion d'état | `flutter_riverpod` | Providers testables, annulation des requêtes |
| Base locale | `drift` + `sqlite3_flutter_libs` | Requêtes typées, migrations, recherche FTS5 |
| Réseau | `dio` | Intercepteurs pour User-Agent / Referer, timeouts, annulation |
| Navigation | `go_router` | Routes déclaratives, liens profonds |
| Secrets | `flutter_secure_storage` | Keychain, Keystore, Credential Manager, libsecret |
| XML EPG | `xml` (API événementielle) | Parsing en flux, sans charger tout le document |
| Écran allumé | `wakelock_plus` | Pendant la lecture uniquement |
| Traductions | `flutter_localizations` + `intl` | Français et anglais dès le MVP |

### Architecture du code

Le code est organisé par fonctionnalité, chaque dossier étant découpé en trois couches :

- **presentation** : écrans, widgets, contrôleurs Riverpod.
- **domain** : entités (`Source`, `Channel`, `Programme`) et interfaces de dépôt, sans dépendance Flutter.
- **data** : implémentations (parseurs M3U et XMLTV, client Xtream, DAO drift, client EPG Pages).

Dossiers de fonctionnalités : `sources`, `channels`, `player`, `epg`, `settings`, plus un dossier `core` (réseau, base, journalisation, thème).

### Règles d'implémentation

- Tout parsing lourd (M3U de plus de 1 000 lignes, XMLTV) tourne dans un isolate via `Isolate.run`, avec insertion en base par lots de 500 lignes.
- Le lecteur est encapsulé derrière une interface `PlayerService` pour pouvoir changer de moteur (libVLC) sans toucher aux écrans.
- Les logos sont mis en cache disque et chargés paresseusement ; une liste de 10 000 chaînes utilise un `ListView.builder`.
- Les widgets interactifs passent par `FocusTraversalGroup`, pour préparer la navigation télécommande (P2).

### Configuration par plateforme

| Plateforme | À configurer |
| --- | --- |
| Android | `network_security_config` autorisant le HTTP en clair, permission `INTERNET`, minSdk compatible avec media_kit |
| iOS | Exception ATS dans `Info.plist` pour le HTTP en clair |
| Windows | DLL libmpv embarquées par `media_kit_libs_video`, rien à installer côté utilisateur |
| Linux | `libmpv-dev` pour compiler ; `libmpv` en dépendance du paquet ou embarquée dans le Flatpak / l'AppImage |

Le comportement exact de l'ATS iOS vis-à-vis du client HTTP Dart et de libmpv est à vérifier dès le premier prototype (voir Risques).

### Jumelage par QR code (version TV)

L'app TV embarque un mini serveur HTTP qui sert un formulaire au téléphone, le temps d'un ajout de source. C'est du développement supplémentaire, à prévoir au jalon 4.

1. L'écran « Ajouter une source » démarre un serveur `shelf` sur un port libre, lié à l'adresse IP locale du Wi-Fi (`network_info_plus`).
2. La TV génère un jeton aléatoire de 128 bits et affiche le QR code (`qr_flutter`) de `http://<ip-locale>:<port>/pair?t=<jeton>`.
3. Le téléphone ouvre une page HTML statique embarquée dans l'app : choix M3U ou Xtream, puis formulaire.
4. Le formulaire envoie un `POST /pair` avec le jeton ; la TV valide, enregistre la source (RG14) et répond à la page.
5. La TV arrête le serveur et affiche la source ajoutée.

**Points de sécurité**

- Les échanges se font en HTTP sur le réseau local : les identifiants Xtream y circulent en clair pendant quelques secondes. La page doit le signaler et conseiller de ne pas jumeler sur un Wi-Fi public.
- Le chiffrement côté navigateur (WebCrypto) n'est pas disponible sur une page `http://` non locale ; il n'est donc pas prévu.
- Le serveur accepte au plus 5 requêtes invalides, puis se ferme ; il ne journalise jamais le corps des requêtes.

**À valider au prototype** : certaines box Android ou Fire TV et certains Wi-Fi (isolation des clients, réseau invité) bloquent les connexions entrantes entre appareils. La saisie manuelle à la télécommande reste donc disponible en secours.

## Formats et données

L'application lit trois formats d'entrée (M3U, API Xtream, XMLTV) plus le JSON publié par le pipeline, et ramène tout dans un même modèle SQLite.

### Playlist M3U

Le fichier commence par `#EXTM3U`, qui peut porter `url-tvg` ou `x-tvg-url` (URL EPG proposée automatiquement à l'utilisateur). Chaque entrée tient sur deux lignes :

```
#EXTINF:-1 tvg-id="france2.fr" tvg-name="France 2" tvg-logo="https://exemple.org/f2.png" group-title="Généralistes",France 2 HD
http://fournisseur.exemple:8080/live/abc/123.ts
```

- Attributs lus : `tvg-id`, `tvg-name`, `tvg-logo`, `group-title`, `catchup`, `catchup-days`, `catchup-source`.
- Lignes optionnelles à gérer : `#EXTGRP` (groupe), `#EXTVLCOPT:http-user-agent=` et `http-referrer=` (en-têtes propres à un flux).
- Tolérances : BOM UTF-8, fins de ligne CRLF, guillemets manquants, entrée sans URL ignorée et comptée dans le rapport d'import.

Les playlists M3U mélangent souvent live, films et séries : le classement suit RG7 et RG8 (section Films et séries).

### API Xtream Codes

Toutes les requêtes passent par `player_api.php?username=…&password=…`, complété d'un paramètre `action`.

| Appel | Usage |
| --- | --- |
| sans `action` | Infos du compte : statut, date d'expiration, connexions max |
| `get_live_categories`, `get_live_streams` | Groupes et chaînes live |
| `get_vod_categories`, `get_vod_streams`, `get_vod_info` | Films (v1.2) |
| `get_series_categories`, `get_series`, `get_series_info` | Séries (v1.2) |
| `get_short_epg&stream_id=…` | Programme en cours et suivants pour une chaîne |
| `xmltv.php` (hors `player_api`) | EPG complet du fournisseur en XMLTV |

URL de lecture : `/live/{user}/{pass}/{stream_id}.ts` ou `.m3u8`, `/movie/{user}/{pass}/{id}.{ext}`, `/series/{user}/{pass}/{id}.{ext}`, et `/timeshift/{user}/{pass}/{durée}/{début}/{stream_id}.ts` pour le catch-up. Ces URL contiennent les identifiants : elles ne doivent jamais apparaître dans les journaux.

### EPG

- **Source publique** : JSON du pipeline sur GitHub Pages (format défini dans la section Pipeline EPG). L'application lit `index.json`, puis seulement les fichiers jour des chaînes affichées, avec `If-None-Match` pour profiter des ETag servis par Pages.
- **Source fournisseur** : XMLTV (souvent `.xml.gz`), téléchargé en flux, décompressé et parsé dans un isolate. Les éléments `<channel>` et `<programme>` sont lus un par un, puis insérés par lots ; les horaires `20261127203000 +0100` sont convertis en UTC.

### Modèle de données SQLite

| Table | Colonnes principales | Index |
| --- | --- | --- |
| `sources` | id, nom, type (m3u, xtream), url, epg_url, user_agent, referer, maj_le, active | nom unique |
| `channels` | id, source_id, stream_url, nom, nom_normalise, tvg_id, logo, groupe, position, catchup_jours | (source_id, stream_url) unique ; tvg_id ; FTS5 sur nom |
| `favorites` | channel_key (source + stream_url), ajoute_le | channel_key unique |
| `history` | channel_key, vu_le | vu_le |
| `epg_channels` | id (tvg-id), nom, logo, origine (pages, fournisseur) | id |
| `programmes` | epg_channel_id, debut_utc, fin_utc, titre, description, categorie, image | (epg_channel_id, debut_utc) |

Les favoris et l'historique pointent vers une clé stable (source + URL), et non vers l'id interne de la chaîne : ils survivent ainsi à un rafraîchissement complet de la source (RG4). Les identifiants Xtream sont hors de cette base (RG6).

**Tables films et séries (v1.2)**

| Table | Colonnes principales | Index |
| --- | --- | --- |
| `vod_items` | id, source_id, type (film, épisode), stream_url, titre, titre_normalise, affiche, categorie, annee, duree_s, note, extension, series_id, saison, episode | (source_id, stream_url) unique ; series_id ; FTS5 sur titre |
| `series` | id, source_id, id_fournisseur, titre, affiche, categorie, synopsis, details_maj_le | (source_id, id_fournisseur) unique |
| `vod_details` | content_key, synopsis, casting, realisateur, genre, bande_annonce, maj_le | content_key unique |
| `playback_progress` | content_key, position_s, duree_s, vu, maj_le | content_key unique ; maj_le |

La progression et les favoris films/séries utilisent la même clé stable (source + URL) que les chaînes, d'où leur conservation après un rafraîchissement (US8).

## Pipeline EPG

Un repo GitHub public exécute un script Node toutes les 6 heures. Ce script récupère les EPG publics, les découpe en petits JSON par chaîne et par jour, puis les publie sur GitHub Pages sans rien commiter. Node (TypeScript) est retenu pour rester dans l'écosystème web ; Python ferait aussi bien l'affaire.

### Structure du repo

```
epg-pipeline/
├── sources.json            # sources XMLTV + liste de chaînes retenues
├── scripts/build-epg.ts    # téléchargement, parsing, découpage
├── scripts/validate.ts     # contrôles avant publication
├── package.json
└── .github/workflows/epg.yml
```

### Configuration `sources.json`

```json
{
  "days": 3,
  "timezone": "UTC",
  "sources": [
    { "id": "fr", "type": "xmltv", "url": "https://…/guide.xml.gz" },
    { "id": "iptv-org", "type": "grabber", "site": "…", "channels": "channels/fr.xml" }
  ],
  "channelFilter": ["france2.fr", "tf1.fr"]
}
```

Le type `xmltv` télécharge un fichier déjà publié. Le type `grabber` lance le grabber du projet iptv-org/epg, qui ne publie plus de guides tout prêts ; sa commande exacte est à reprendre de son README. `channelFilter` limite la sortie aux chaînes utiles pour rester loin des limites de Pages.

### Étapes du script

1. Lire `sources.json` et lancer les téléchargements en parallèle, avec 3 tentatives par source.
2. Décompresser en flux (`zlib`) et parser en flux (`saxes` ou équivalent), sans charger le fichier entier.
3. Normaliser : horaires en UTC ISO 8601, suppression des doublons (même chaîne et même début), fusion des sources par `tvg-id`.
4. Garder la fenêtre de veille à J+2, découper par chaîne et par jour UTC.
5. Écrire les fichiers dans `dist/`, puis `index.json` en dernier.
6. Valider (`validate.ts`) : JSON bien formés, au moins 80 % des chaînes de la veille encore présentes, taille totale sous 500 Mo. En cas d'échec, le job s'arrête et la version précédente reste en ligne.

### Format de sortie

`index.json` :

```json
{
  "schema": 1,
  "generatedAt": "2026-11-27T06:17:00Z",
  "days": ["2026-11-26", "2026-11-27", "2026-11-28", "2026-11-29"],
  "channels": [
    { "id": "france2.fr", "name": "France 2", "logo": "https://…" }
  ]
}
```

`{tvg-id}/{YYYY-MM-DD}.json` :

```json
[
  { "start": "2026-11-27T19:00:00Z", "end": "2026-11-27T19:45:00Z",
    "title": "Journal", "desc": "…", "category": "Info", "icon": "https://…" }
]
```

Le champ `schema` permet à l'application de refuser poliment un format plus récent qu'elle ne sait pas lire. Les `tvg-id` sont encodés pour l'URL (`encodeURIComponent`) avant de servir de nom de dossier.

### Workflow GitHub Actions

```yaml
name: epg
on:
  schedule: [{ cron: "17 */6 * * *" }]
  workflow_dispatch:
permissions: { contents: read, pages: write, id-token: write }
concurrency: { group: pages, cancel-in-progress: false }
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with: { node-version: 22, cache: npm }
      - run: npm ci
      - run: npx tsx scripts/build-epg.ts && npx tsx scripts/validate.ts
      - uses: actions/upload-pages-artifact@v3
        with: { path: dist }
  deploy:
    needs: build
    runs-on: ubuntu-latest
    environment: { name: github-pages }
    steps:
      - uses: actions/deploy-pages@v4
```

La minute `17` évite le pic de charge des crons lancés à l'heure pile, souvent retardés. Les versions d'actions sont à vérifier au moment de l'implémentation.

### Limites à respecter

- Les workflows planifiés d'un repo public sont désactivés après 60 jours sans activité sur le repo : prévoir un commit périodique ou une relance manuelle.
- GitHub Pages : site d'environ 1 Go maximum et bande passante plafonnée (limite souple), largement suffisants pour quelques centaines de chaînes sur 4 jours.
- Pages exige un repo public sur l'offre gratuite.
- Licences des sources EPG : vérifier que chaque source autorise la redistribution de ses données.

## Exigences non fonctionnelles

Les exigences les plus structurantes sont la fluidité sur de grosses playlists et la protection des identifiants Xtream ; chacune ci-dessous a un seuil vérifiable.

| Domaine | Exigence | Vérification |
| --- | --- | --- |
| Performance | Démarrage à froid de l'app en moins de 2 s sur un smartphone milieu de gamme | Mesure manuelle sur appareil de référence |
| Performance | Liste de 10 000 chaînes défilée à 60 i/s | Flutter DevTools, mode profile |
| Performance | Mémoire sous 300 Mo pendant la lecture d'un flux 1080p | DevTools / profileur système |
| Robustesse | Aucun plantage sur une playlist malformée ou un XMLTV tronqué | Jeux de fichiers corrompus en tests |
| Robustesse | Hors ligne : la liste et l'EPG en cache restent consultables | Test en mode avion |
| Sécurité | Identifiants dans le coffre système, jamais en base ni dans les journaux | Revue de code, recherche du mot de passe dans les logs |
| Sécurité | Aucune donnée envoyée à un serveur tiers en dehors du fournisseur et de GitHub Pages | Analyse du trafic (proxy) |
| Vie privée | Aucune télémétrie ; un éventuel rapport de crash reste facultatif et désactivé par défaut | Revue de code |
| Accessibilité | Libellés sémantiques sur les boutons, contraste AA, police système agrandie supportée | TalkBack / VoiceOver, test à 200 % |
| Compatibilité | Android 7+ (à confirmer selon media_kit), iOS récent, Windows 10+, Ubuntu 22.04+ et Fedora récente | Matrice de test |

### Positionnement « lecteur vide »

- Aucune playlist, URL de fournisseur ou nom de chaîne embarqué dans l'application ou ses captures d'écran.
- Mention visible dans l'app et le README du repo : « Cette application ne fournit aucun contenu. »
- Captures d'écran réalisées avec une playlist de démonstration légale (flux de test libres de droits).

### Licences

- libmpv est sous LGPL ou GPL selon sa compilation. Les binaires fournis par media_kit doivent être vérifiés ; en LGPL, l'app peut garder la licence de son choix tant que la bibliothèque reste remplaçable.
- Licence du projet proposée : GPL-3.0 si l'on veut rester simple vis-à-vis de libmpv, ou MIT si les binaires sont confirmés LGPL. Sans publication sur l'App Store, la GPL ne pose pas de problème de distribution.
- Un écran « Licences » liste les dépendances (`showLicensePage` de Flutter).

## Qualité, CI/CD et distribution

Chaque push lance les tests ; chaque tag `v*` construit et publie automatiquement les binaires des 4 plateformes sur GitHub Releases, seul canal de distribution.

### Tests

| Niveau | Cible | Outil |
| --- | --- | --- |
| Unitaires | Parseurs M3U et XMLTV, normalisation des noms, rapprochement EPG, conversion d'horaires | `flutter test`, fichiers d'exemple dans `test/fixtures` |
| Base | Migrations drift, requêtes de recherche et de purge | Base SQLite en mémoire |
| Widgets | Écrans Chaînes et Sources avec données simulées | `flutter test` + overrides Riverpod |
| Intégration | Import → liste → lecture d'un flux HLS de test | `integration_test` sur émulateur Android |
| Pipeline EPG | Découpage, fenêtre de dates, validation | Vitest sur des XMLTV réduits |

Analyse statique : `flutter analyze` avec `very_good_analysis` ou `flutter_lints`, et formatage vérifié en CI.

### Workflows GitHub Actions de l'application

- **ci.yml** (push, pull request) : analyse, tests, build Android debug.
- **release.yml** (tag `v*`) : jobs parallèles sur 3 runners, puis une GitHub Release qui regroupe les artefacts.

| Plateforme | Runner | Artefact | Signature |
| --- | --- | --- | --- |
| Android | ubuntu-latest | APK par ABI + AAB | Keystore en secret GitHub (base64) |
| Windows | windows-latest | Installeur (Inno Setup ou MSIX) + ZIP portable | Optionnelle (certificat payant) ; sinon avertissement SmartScreen |
| Linux | ubuntu-latest | AppImage + tar.gz ; Flatpak dans un second temps | Somme SHA-256 publiée |
| iOS | macos-latest | IPA non signée (build avec --no-codesign, dossier Payload zippé) | Signée par l'utilisateur à l'installation (AltStore, SideStore, Sideloadly) |

### Canaux de distribution

- **GitHub Releases** : seul canal de distribution, pour les 4 plateformes. Aucune publication sur Google Play, l'App Store, F-Droid ou Flathub.
- **Android** : APK signé avec une clé stable, installé en autorisant les sources inconnues ; Obtainium peut suivre les releases du repo.
- **Windows et Linux** : installeur, ZIP ou AppImage téléchargés depuis la release.
- **iOS** : IPA non signée, installée en sideload (voir ci-dessous).
- **Mises à jour** : au démarrage, l'app interroge l'API GitHub Releases et propose la nouvelle version. Pour iOS, une source AltStore (fichier JSON publié sur GitHub Pages) permet à AltStore et SideStore de détecter les nouvelles versions.

### Installation sur iOS

iOS ne lance pas une application téléchargée directement depuis GitHub : l'IPA doit être signée avec l'identifiant Apple de l'utilisateur au moment de l'installation.

- **Avec un identifiant Apple gratuit** : installation via AltStore, SideStore ou Sideloadly. L'app expire au bout de 7 jours et doit être re-signée ; 3 apps sideloadées au maximum par appareil.
- **Première installation** : un ordinateur est nécessaire (AltServer ou Sideloadly). SideStore permet ensuite de re-signer depuis l'iPhone, sans ordinateur.
- **Avec un compte Apple Developer payant** (environ 99 €/an) : la signature dure 1 an. Optionnel, à la charge de l'utilisateur.
- **Données** : une re-signature conserve les données de l'app ; une désinstallation les efface.

Le README du repo contient un guide d'installation iOS pas à pas.

## Plan de réalisation

Le projet avance en 5 jalons, la version TV venant en dernier ; le jalon 0 lève d'abord les risques techniques (lecture HTTP sur iOS, licence libmpv) avant d'écrire le moindre écran.

```mermaid
flowchart TD
  J0["<b>Jalon 0 · Prototypes techniques</b> (avant le code produit)<br/>Lecture d'un flux HTTP et HLS sur Android, iOS, Windows et Linux<br/>Import d'une playlist de 10 000 entrées dans un isolate<br/>Vérification de la licence des binaires libmpv"]
  P1{{"Porte : les 4 plateformes lisent un flux HTTP en clair"}}
  J1["<b>Jalon 1 · MVP</b> (v1.0)<br/>Sources M3U, liste par groupe, recherche, favoris, historique<br/>Lecteur plein écran, reconnexion, pistes audio et sous-titres<br/>CI et release GitHub automatique pour les 4 plateformes"]
  P2{{"Porte : US1 à US3 validées, v1.0 publiée sur GitHub Releases"}}
  J2["<b>Jalon 2 · EPG et Xtream</b> (v1.1)<br/>Pipeline EPG GitHub Actions + Pages<br/>Programme en cours dans la liste, écran Guide<br/>Connexion Xtream live, EPG fournisseur parsé en local"]
  P3{{"Porte : US4 et US5 validées, guide affiché en moins de 1 s"}}
  J3["<b>Jalon 3 · Catalogue et diffusion</b> (v1.2)<br/>Films et séries (Xtream et M3U), reprise de lecture, catch-up<br/>Guide d'installation, source AltStore pour les mises à jour iOS"]
  P4{{"Porte : US6 à US8 validées, v1.2 publiée"}}
  J4["<b>Jalon 4 · Version Android TV / Fire TV</b> (v2)<br/>Navigation télécommande sur les maquettes et composants TV<br/>Jumelage par QR code via un serveur HTTP local temporaire<br/>Réglage « Lancer la dernière chaîne au démarrage »"]

  J0 --> P1 --> J1 --> P2 --> J2 --> P3 --> J3 --> P4 --> J4
```

Chaque porte se valide avec les critères d'acceptation des user stories concernées ; un jalon ne démarre pas tant que la porte précédente n'est pas franchie.

## Risques et questions ouvertes

Sans stores, le risque principal devient la friction d'installation, surtout sur iOS où l'app doit être re-signée tous les 7 jours avec un identifiant Apple gratuit.

| Risque | Impact | Parade |
| --- | --- | --- |
| Installation iOS contraignante (sideload, re-signature tous les 7 jours) | Utilisateurs iOS qui abandonnent | Guide pas à pas, SideStore pour re-signer sans ordinateur, source AltStore pour les mises à jour |
| Avertissement « source inconnue » à l'installation Android | Méfiance des utilisateurs | APK signé avec une clé stable, sommes SHA-256 publiées, code source ouvert |
| HTTP en clair bloqué sur iOS | Flux illisibles | Prototype de lecture HTTP sur iPhone dès le jalon 1 |
| Formats exotiques (RTMP, flux DRM) | Chaînes illisibles | Message clair ; les flux DRM restent hors périmètre |
| Workflow EPG désactivé après 60 jours | EPG public figé | Commit périodique automatique ; date `generatedAt` affichée dans l'app |
| Source EPG publique qui disparaît ou change de format | EPG vide | Plusieurs sources, validation qui conserve la version précédente |
| XMLTV fournisseur de plusieurs centaines de Mo | Lenteur, batterie | Parsing en flux, filtre sur les seules chaînes de la playlist |

**Questions ouvertes**

- [ ] Fournir l'IPA iOS dès la v1.0, ou attendre que le reste soit stable ?
- [ ] Quelle licence pour le projet : GPL-3.0 ou MIT ? (dépend de la vérification libmpv)
- [ ] Quelles sources EPG publiques retenir, et autorisent-elles la redistribution ?
- [ ] Quelles chaînes mettre dans `channelFilter` pour la première version du pipeline ?
- [ ] Version minimale d'Android supportée par media_kit à confirmer.
