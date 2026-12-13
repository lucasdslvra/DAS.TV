# Avancement

Une ligne par US ou tâche. Un jalon ne démarre que quand le précédent est terminé (portes de la spec).
Statuts : À faire · En cours · En revue · Terminé · À valider (US candidate).

Les lignes « À valider » ne se lancent pas avec `/us` avant validation.

## Jalon 0 — Lever les risques techniques

Porte : les 4 plateformes lisent un flux HTTP en clair.

| ID | Titre | Statut | Branche / PR | Notes |
| --- | --- | --- | --- | --- |
| [T01](us/T01-initialiser-projet.md) | Initialiser le projet : flutter create (android, ios, windows, linux), lints, arborescence, l10n fr/en, workflow `ci.yml` | Terminé | `feat/t01-initialiser-projet` | Nom `dastv` conservé ; CI verte |
| [T02](us/T02-theme-verre.md) | Thème Verre : `tool/gen_tokens.dart`, `VerreTheme` (ThemeExtension), Inter embarquée, `FormFactor`, galerie `/dev/gallery`, premiers widgets (VButton, VIconButton, VNavPill, VTabBar) | Terminé | `feat/t02-theme-verre` | Inclut VIcon et le socle VFocusable ; ADR 0006 ; `accent` clair passé à `#0066cc` |
| [T03](us/T03-prototype-lecture.md) | Prototype lecture : `PlayerService` + media_kit, flux HLS de test, HTTP en clair (Android `network_security_config`, iOS ATS), reconnexion | Terminé | `feat/t03-prototype-lecture` | Clôturé le 04/12/2026, CI verte ; essais réels sur les 4 plateformes encore à consigner (tableau ci-dessous) ; ADR 0007, 0008 ; minSdk 24 |
| [T04](us/T04-socle-donnees.md) | Socle données : `AppDatabase` drift et migrations, coffre sécurisé, client dio avec en-têtes par source, masquage des secrets dans les logs | Terminé | `feat/t04-socle-donnees` (non poussée) | Inclut la table `settings` ; ADR 0009 ; clôturé le 05/12/2026, coffre sur les 4 plateformes encore à consigner (tableau ci-dessous) |
| [T06](us/T06-licence-libmpv.md) | Vérifier la licence des binaires libmpv, choisir la licence du projet | Terminé | `feat/t06-licence-libmpv` (non poussée) | Binaires LGPL sur Android, iOS, Windows (FFmpeg LGPL v3+) ; libmpv système GPL sur Linux ; projet sous MIT ; ADR 0010 ; suites dans US15 et T05 |
| [T07](us/T07-prototype-import-10000.md) | Prototype d'import de 10 000 entrées dans un isolate | Terminé | `feat/t07-prototype-import-10000` (non poussée) | Route `/dev/import` ; 2,2 à 3,4 s et 51 i/s sans gel sur Galaxy S8+ (tableau ci-dessous) ; 60 i/s strict reporté à US01 |

### Lecture par plateforme (T03)

Route `/dev/player` (debug, ou build avec `--dart-define=DASTV_DEV_ROUTES=true`) et `integration_test/player_prototype_test.dart`. Flux : Big Buck Bunny en HLS (CC-BY, Blender Foundation), servi par `test-streams.mux.dev` en HTTPS et en HTTP en clair.

| Plateforme | Configuration | HLS HTTPS | HLS HTTP en clair | `dart:io` HTTP | Vérifié le |
| --- | --- | --- | --- | --- | --- |
| Android | minSdk 24 (défaut Flutter 3.50 ; media_kit demande 16), `INTERNET`, `network_security_config` | à faire | à faire | à faire | |
| iOS (simulateur, CI) | ATS `NSAllowsArbitraryLoads`, cible iOS 15.0 | à relancer | à relancer | réussi | 04/12/2026 |
| Windows | DLL libmpv embarquées par `media_kit_libs_windows_video` | à faire | à faire | à faire | |
| Linux | `mpv-devel` (Fedora) ou `libmpv-dev` (Ubuntu) pour compiler | à faire | à faire | à faire | |

Premier passage iOS (04/12/2026) : `dart:io` lit le HTTP en clair ; les deux lectures libmpv ont échoué en quelques secondes, probablement sur une erreur non bloquante de libmpv comptée comme coupure. Corrigé sur `fix/t03-erreurs-mpv` (délai de grâce de 5 s, erreurs des décodeurs et sorties ignorées, journal mpv masqué affiché par le test d'intégration ; ADR 0008).

### Coffre sécurisé par plateforme (T04)

`flutter test integration_test/secure_vault_test.dart -d <appareil>` : écriture, relecture, remplacement et suppression réels dans le coffre du système.

| Plateforme | Coffre | Prérequis | Résultat | Vérifié le |
| --- | --- | --- | --- | --- |
| Android | Keystore (RSA OAEP + AES-GCM) | minSdk 24 (`flutter_secure_storage` demande 23) | à faire | |
| iOS | Keychain, `first_unlock_this_device` | — | à faire | |
| Windows | Credential Manager | — | à faire | |
| Linux | libsecret | `libsecret-devel` (Fedora) ou `libsecret-1-dev` (Ubuntu) pour compiler, trousseau déverrouillé | à faire | |

### Import de 10 000 entrées (T07)

Route `/dev/import` : `flutter run --profile --dart-define=DASTV_DEV_ROUTES=true -d <appareil>`, bouton « Importer 10 000 entrées ». Playlist générée (noms fictifs), base temporaire sur disque, triggers FTS5 actifs. Objectifs : moins de 10 s, images sous 16 ms dans DevTools pendant l'import.

Pas d'appareil de la classe Galaxy A54 sous la main : mesure sur un Galaxy S8+ (2017), moins puissant. Un résultat dans l'objectif sur cet appareil vaut pour l'appareil de référence.

| Appareil | Mode | Parsing | Insertion | Total | 60 i/s | Vérifié le |
| --- | --- | --- | --- | --- | --- | --- |
| PC Ryzen 7 PRO 8840HS, Linux (indicatif) | `flutter test`, JIT | 72–102 ms | 209–267 ms | 282–367 ms | non mesuré | 05/12/2026 |
| Samsung Galaxy S8+ (SM-G955F, 2017, 4 Go), sous la classe de référence | profile | 636–851 ms | 1 589–2 509 ms | 2 226–3 360 ms | 51 i/s en moyenne ; 13 images sur 160 au-delà de 16,7 ms (max 42 ms) ; aucun gel | 05/12/2026 |

## Jalon 1 — MVP (v1.0)

Porte : US1 à US3 validées, v1.0 publiée sur GitHub Releases. Écart validé : la porte inclut aussi US11 à US17 et T05. Les essais à la main sur appareil sont comptés en dette et ne bloquent pas la v1.0 (décision du 06/12/2026, voir « À traiter »).

| ID | Titre | Statut | Branche / PR | Notes |
| --- | --- | --- | --- | --- |
| [US01](us/US01-ajouter-playlist-m3u.md) | Ajouter une playlist M3U | Terminé | `feat/us01-ajouter-playlist-m3u` | Clôturé le 06/12/2026 ; films et séries masqués jusqu'à la v1.2 ; ADR 0011 ; `file_selector` ajouté ; mesure 60 i/s sur Galaxy S8+ en dette (tableau T07) |
| [US13](us/US13-premier-lancement.md) | Découvrir l'app au premier lancement | Terminé | `feat/us13-premier-lancement` | Clôturé le 06/12/2026 ; ADR 0018 ; écran Bienvenue (PC-01, MO-01), `VSourceCard.choice` ; redirection selon les sources ; écran provisoire remplacé par les outils de développement (`/dev`) |
| [US14](us/US14-accueil.md) | Accueil et navigation principale | Terminé | `feat/us14-accueil` | Clôturé le 06/12/2026 ; ADR 0017 ; VHero, VRail, VChannelTile, VFeatureCard ; l'app s'ouvre sur l'Accueil dès qu'une source existe ; Rechercher et Réglages masqués jusqu'à US16 et US15 |
| [US02](us/US02-regarder-une-chaine.md) | Regarder une chaîne | Terminé | `feat/us02-regarder-une-chaine` | Clôturé le 05/12/2026 ; ADR 0012, 0014 (vidéo sans décodeur) et 0015 (media_kit_video corrigé sous Linux, remplace 0013) ; écrit l'historique ; démarrage 1,8 s sur Linux ; mesures Android et mémoire 1080p à consigner (tableau ci-dessous) |
| [US03](us/US03-retrouver-mes-chaines.md) | Retrouver mes chaînes (recherche, favoris) | Terminé | `feat/us03-retrouver-mes-chaines` | Clôturé le 06/12/2026 ; ADR 0016 ; schéma v2 (recalcul de `nom_normalise`) ; VSearchField, VEmptyState, icône `heartFill` ; recherche en 6 ms sur 10 000 chaînes (PC), mesure Galaxy S8+ à faire |
| [US16](us/US16-recherche-globale.md) | Recherche globale | Terminé | `feat/us16-recherche-globale` | Clôturé le 06/12/2026 ; ADR 0019 ; chaînes seulement au MVP, sans onglets ; schéma v3 (table FTS5 retirée) ; source affichée dès deux sources actives ; partie trouvée mise en évidence (Recherche et Direct) |
| [US11](us/US11-gerer-mes-sources.md) | Gérer mes sources (plusieurs sources, activation, rafraîchissement, suppression) | Terminé | `feat/us11-gerer-mes-sources` | Clôturé le 06/12/2026 ; ADR 0020 ; écran Sources (PC-03, MO-03), Modifier, VToggle, VDialog, `VSourceCard.row`, `VOptionsPanel.menu` ; rafraîchissement au lancement (RG4) dans une file unique ; accès par le bouton icône Réglages, libellé « Sources », jusqu'à US15 |
| [US15](us/US15-reglages.md) | Régler l'application | Terminé | `feat/us15-reglages` | Clôturé le 06/12/2026 ; ADR 0021 ; écran Réglages (PC-14, MO-14) et Rapports de plantage, `VSettingsGroup`, `VSegmented.inGroup`, contenu de `VDialog` ; réglages lus avant la première image ; mémoire tampon mpv ; licences natives dans `LicenseRegistry` ; `url_launcher` ajouté ; Sources sous Réglages |
| [US12](us/US12-chaines-recentes.md) | Revoir mes chaînes récentes (affichage de l'historique) | Terminé | `feat/us12-chaines-recentes` | Clôturé le 06/12/2026 ; rangée « Récemment regardées » sur l'Accueil, sous Favoris ; `HistoryRepository.watchRecent()` ; aucun composant nouveau, pas de migration ; pas de chip « Récents » dans Direct |
| [US17](us/US17-mise-a-jour-application.md) | Être prévenu d'une nouvelle version | Terminé | `feat/us17-mise-a-jour-application` | Clôturé le 06/12/2026, essai à la main contre `v1.0.0-rc3` validé ; ADR 0023 ; requête anonyme à `api.github.com/…/releases/latest` (sans les en-têtes des réglages), au démarrage au plus une fois par jour et depuis Réglages › Rechercher une mise à jour ; `VDialog` vers la page de la release, jamais sur le lecteur plein écran ; date `update_checked_at` dans `settings`, sans migration ; essai contre une prerelease depuis `/dev` ; aucun composant nouveau |
| [T05](us/T05-release-github.md) | Publier les releases GitHub (`release.yml`, 4 plateformes) | Terminé | `feat/t05-release-github`, `fix/t05-release`, `fix/t05-sans-appimage` | Clôturé le 06/12/2026 ; ADR 0022 ; prerelease `v1.0.0-rc3` publiée et recettée ; icône de l'app (logo `VBrand`, `tool/gen_icons.dart`) ; relevé de licence automatisé ; tar.gz Linux sur Ubuntu 24.04 ; AppImage mise de côté (`appimage.yml`, lancé à la main) |

### Ordre jusqu'à la v1.0

Décidé le 06/12/2026.

1. ~~Relire et clôturer US01, US16 et US15~~ : clôturées le 06/12/2026 (commits déjà sur `main`, format, analyse et tests verts) ; la mesure Galaxy S8+ d'US01 passe en dette.
2. ~~US12~~ : clôturée le 06/12/2026 (commits déjà sur `main`, format, analyse et tests verts).
3. ~~T05~~ : clôturée le 06/12/2026, prerelease `v1.0.0-rc3` publiée (AppImage mise de côté).
4. ~~US17~~ : clôturée le 06/12/2026, essai à la main contre `v1.0.0-rc3` validé.
5. Tag `v1.0.0` : `pubspec.yaml` passé à `version: 1.0.0+2` (le rc3 est en build 1 : Android refuserait la mise à jour avec le même numéro), README au présent, cache Gradle dans `ci.yml` et `release.yml` (branche `chore/release-1.0.0`). Reste à poser le tag une fois la branche fusionnée.

### Lecture d'une chaîne (US02)

`flutter test integration_test/play_channel_test.dart -d <appareil>` : import d'une playlist de test (Big Buck Bunny HLS sous le nom « Canal Nord »), écran Direct, tap, temps jusqu'à la première image. Objectifs : moins de 3 s sur 20 Mbit/s ou plus, moins de 300 Mo de mémoire pendant un flux 1080p (DevTools, `flutter run --profile`).

| Appareil | Mode | Démarrage | Mémoire 1080p | Vérifié le |
| --- | --- | --- | --- | --- |
| PC Ryzen 7 PRO 8840HS, Linux (Fedora 43) | debug, test d'intégration | 1 761 ms | à mesurer | 05/12/2026 |
| Samsung Galaxy S8+ (SM-G955F) | profile | à mesurer | à mesurer | |

Sous Linux, le dessin de mpv bloquait Flutter 39 ms par image : la vidéo saccadait. Avec la copie corrigée de media_kit_video (ADR 0015), le rendu est matériel, le décodage passe par le GPU (VA-API) et le dessin ne bloque plus que 0,3 ms.

## Jalon 2 — v1.1 : EPG et Xtream

Porte : US4 et US5 validées, guide affiché en moins de 1 s.

| ID | Titre | Statut | Branche / PR | Notes |
| --- | --- | --- | --- | --- |
| [US04](us/US04-voir-le-programme.md) | Voir le programme | Terminé | `feat/us04-voir-le-programme` | Clôturé le 07/12/2026 avec la préparation de la v1.1.0 (commits sur `main`, format, analyse et 1 108 tests verts) ; sans l'EPG public (T08 mis de côté le 06/12/2026) : guide de chaque source seulement (Xtream, `url-tvg` M3U, champ Guide) ; ADR 0025 ; schéma v5 (clés RG3, `channels.epg_channel_id`, `programmes.titre_normalise`) ; programme en cours dans Direct, l'aperçu PC (« Ensuite sur … »), le lecteur (barre de temps, « Ensuite », bouton Guide), l'Accueil (hero, carte vedette, tuiles) ; écran Guide et onglet Guide ; section Programmes et chips de la Recherche ; « Guide : fournisseur » et « Mise à jour du guide… » dans Sources ; guide depuis un fichier XMLTV de l'appareil et guide par défaut epgshare01 sur accord (écarts du 06/12/2026, ADR 0026, `connectivity_plus`) ; purge RG5 au lancement ; VEpgGrid, VEpgDetails, VLiveScrubber ; format, analyse et tests verts ; mesure du Guide en profile sur appareil en dette |
| [T08](us/T08-pipeline-epg.md) | Pipeline EPG public (dossier `epg_pipeline/`, GitHub Actions + Pages) | À faire | | Mise de côté le 06/12/2026, à reprendre plus tard ; tâche ajoutée le 06/12/2026 ; aucune source publique n'autorise la redistribution ; retenu : titres et horaires seuls, toutes les chaînes françaises (`france.tv`, `canalplus.com`), même repo ; plan non validé (même repo, exception aux noms de chaînes réels) ; prérequis de l'EPG public d'US04 |
| [US05](us/US05-se-connecter-en-xtream.md) | Se connecter en Xtream | Terminé | `feat/us05-se-connecter-en-xtream` | Clôturé le 06/12/2026 (commits sur `main`, format, analyse et 969 tests verts), essai contre un vrai compte en dette (« À traiter ») ; ADR 0024 ; onglet Xtream de l'ajout (PC-02, MO-02), carte Bienvenue et bouton MO-01, ligne Xtream de Sources (connexions, expiration, statut du compte), identifiants dans « Modifier » ; URL `/live/{id}.ts` reconstruite à la lecture (`StreamLocator`) ; schéma v4 : compte sur `sources`, tables `epg_channels` et `programmes` ; guide `xmltv.php` en flux, gzip, isolate, lots de 500, fenêtre J-1 à J+3 ; aucun composant nouveau |

## Jalon 3 — v1.2 : films et séries

Porte : US6 à US8 validées, v1.2 publiée.

| ID | Titre | Statut | Branche / PR | Notes |
| --- | --- | --- | --- | --- |
| [US06](us/US06-parcourir-et-lancer-un-film.md) | Parcourir et lancer un film | Terminé | `feat/us06-parcourir-et-lancer-un-film` | Clôturé le 10/12/2026 avec la préparation de la v1.2.0 (commits sur `main`, format, analyse et 1 346 tests verts) ; 08/12/2026 : format, analyse et 1 236 tests verts ; ADR 0027 ; « Tous » dans l'ordre d'« Ajoutés récemment » (derniers ajoutés d'abord), sur tout le catalogue, lu dans un index (schéma v7 : une page en 5 ms au lieu de 100 à 180 ms sur 24 000 films) ; playlist M3U d'un serveur Xtream : fiche complète par `get_vod_info` (identifiants lus dans l'URL du film) et « Ajoutés récemment » limité au dernier mois, catalogue `get_vod_streams` pour une playlist M3U d'un serveur Xtream ; affiches TMDB en w500, file des images par serveur et la plus récente d'abord, délais courts, un écran préchargé, détails préchargés au survol, au focus et à l'appui ; schéma v6 (`vod_items`, `vod_details`) et v7 (index `vod_items_latest`) ; films M3U (RG7, épisodes masqués jusqu'à US07) et Xtream (`get_vod_categories`, `get_vod_streams`, URL `/movie/{id}.{ext}` sans identifiants) ; écran Films (PC-07) et Vidéothèque (MO-07) : chips Ajoutés récemment, Favoris, catégories, filtres Genre et Année, compteur, grille paginée par 200 ; fiche (PC-09, MO-09) avec `get_vod_info` gardé 7 jours, bande-annonce YouTube, favori, « Dans la même catégorie » ; lecteur VOD (PC-12, MO-12) : pause, ±10 s, barre de temps avec mémoire tampon, Espace et ← → ; films dans la Recherche (chip et section Films) ; Réglages : préfixes films et séries, limite du cache (250 Mo à 2 Go) et jauge ; cache des images plafonné, logos et affiches (LRU) ; VPoster, VVodScrubber ; essais à la main sur appareil et contre un vrai compte Xtream en dette (« À traiter ») |
| [US07](us/US07-regarder-une-serie.md) | Regarder une série épisode par épisode | Terminé | `feat/us07-regarder-une-serie` (depuis `feat/us06-parcourir-et-lancer-un-film`) | Clôturé le 10/12/2026 avec la préparation de la v1.2.0 (commits sur `main`, format, analyse et 1 346 tests verts) ; 10/12/2026 : format, analyse et 1 302 tests verts ; ADR 0028 ; schéma v8 (`series`, `playback_progress`) ; séries M3U (RG8, épisodes sans motif rangés par nom puis par groupe, saison 1) et Xtream (`get_series_categories`, `get_series`, `get_series_info` gardé 7 jours, URL `/series/{id}.{ext}` sans identifiants) ; playlist M3U d'un serveur Xtream complétée par `get_series` et `get_series_info` ; écran Séries (PC-08) et segment Films / Séries de la Vidéothèque (MO-07, MO-08) ; fiche série (PC-10, MO-10) : saisons en segments (PC) ou chips (mobile), épisodes dans l'ordre, « Vu », « Lecture S1 · É5 » ; lecteur : bouton Épisodes, carte « Épisode suivant » 10 s avant la fin, le suivant dès la fin, Lire maintenant, Annuler (et Échap) ; chip « Vues récemment » de l'écran Séries ; affiche Xtream à la place du logo du premier épisode ; progression enregistrée toutes les 10 s, à la fin, au changement d'épisode et à la fermeture, « vu » à 90 % (RG9) ; réglage « Épisode suivant automatique » (activé par défaut) ; chip Séries et section « Films et séries » de la Recherche ; VEpisode, VUpNext ; une source de films ou de séries seulement est acceptée ; essais à la main contre un vrai compte Xtream en dette (« À traiter ») |
| [US08](us/US08-reprendre-la-lecture.md) | Reprendre là où je me suis arrêté | Terminé | `feat/us08-reprendre-la-lecture` (depuis `feat/us07-regarder-une-serie`) | Clôturé le 10/12/2026 avec la préparation de la v1.2.0 (commits sur `main`, format, analyse et 1 346 tests verts) ; 10/12/2026 : format, analyse et 1 346 tests verts ; ADR 0029 ; pas de migration (`playback_progress` depuis le schéma v8) ; contenu entamé : 30 s au moins et moins de 90 % de la durée, selon la position et non la mention « vu » ; fiche film : « 42:10 sur 1 h 44 », « Reprendre à 42:10 » et « Depuis le début » (PC-09), feuille « Reprendre la lecture ? » (MO-09) ; fiche série : « Reprendre S1 · É4 » (dernier épisode regardé s'il est entamé), barre de progression des épisodes entamés, choix de reprise en touchant l'un d'eux ; rangée « Reprendre » (`VMediaCard`, nouveau) sur l'Accueil (films et séries, en tête), l'écran Films (films) et l'écran Séries (séries), du plus récent au plus ancien, une carte par série, 20 au plus ; une carte reprend directement dans le lecteur (`?start=`) ; barre de reprise sur les affiches de la grille Films ; note de Sources « Vos favoris et votre progression sont conservés. » ; essais à la main en dette (« À traiter ») |

## Jalon 4 — Version TV (v2)

| ID | Titre | Statut | Branche / PR | Notes |
| --- | --- | --- | --- | --- |
| [T09](us/T09-socle-tv.md) | Socle TV : détection Android TV et Fire TV, lanceur, surface 1920×1080, navigation télécommande, tailles et focus `.v-tv` des widgets | En revue | `feat/t09-socle-tv` | 13/12/2026 : format, analyse et 1 422 tests verts, APK de debug compilé ; ADR 0030 ; canal `dastv/device` (leanback, mode TV, `amazon.hardware.fire_tv`), `--dart-define=DASTV_FORM_FACTOR=tv` sur PC ; `LEANBACK_LAUNCHER`, bannière vectorielle, leanback et tactile facultatifs ; `VTvViewport` (1920 × 1080 à l'échelle), sombre forcé ; `VTvFocusKeeper` (toujours un élément focalisé, voisin le plus proche, retour au dernier focalisé) ; `VTvTextKeys` (la croix sort des champs) ; rangées calées sur la carte focalisée ; Retour ferme les panneaux des lecteurs ; lecture/pause, chaîne +/−, avance et retour rapides ; tailles `.v-tv` et focus TV de 23 widgets (`VerreMetrics.*Tv`) ; `tv-headline` dans `tokens.json` ; section Focus TV de la galerie ; 14 écrans parcourus à la croix en test ; essais sur appareil en dette |
| [T10](us/T10-ecrans-tv.md) | Écrans TV : mise en page TV de chaque écran (TV-03 à TV-14) ; Direct TV en catégories sur deux colonnes puis chaînes comme sur PC | À faire | | Après T09 ; écart Direct TV du 13/12/2026 |
| [US09](us/US09-ajouter-source-depuis-telephone.md) | Ajouter une source depuis mon téléphone (QR code) | En revue | `feat/us09-ajouter-source-depuis-telephone` (depuis `feat/t09-socle-tv`) | 13/12/2026 : format, analyse et 1 479 tests verts, binaire Linux compilé ; ADR 0031 ; serveur `shelf` sur l'adresse locale (Wi-Fi par `network_info_plus`, sinon interface privée, Ethernet compris), port 8080 ou libre ; jeton de 128 bits à usage unique dans le QR code, code à 6 chiffres échangé contre le jeton depuis l'adresse en clair ; 5 requêtes invalides puis fermeture ; corps limité à 16 Kio, jamais journalisé ; page HTML embarquée (thème sombre en variables CSS tirées des tokens, avertissement Wi-Fi public, langue de la TV) ; mêmes contrôles et même `AddSourceController` que la saisie (RG14) ; refus du fournisseur : nouveau jeton pour corriger sur le téléphone ; arrêt après la source reçue, à la sortie de l'écran (ou quand un écran passe devant) et après 5 min sans requête (RG12) ; conseil réseau après 60 s sans connexion ; Bienvenue TV (TV-01) et Ajouter une source TV (vue jumelage, saisie TV-02 avec clavier à l'écran) ; `VTvPairing`, `VTvKeyboard` ; aucune table ; essais sur appareil en dette |
| [US10](us/US10-retrouver-ma-chaine-au-demarrage.md) | Retrouver ma chaîne en allumant la TV | À faire | | |

## Écarts validés avec la spec

Décisions du 30/11/2026. La spec n'est pas modifiée ici : à reporter dans le document source à la prochaine révision.

| Sujet | Spec | Décision | Où |
| --- | --- | --- | --- |
| Périmètre MVP | 6 écrans, sans Accueil peuplé ni écran Recherche | Accueil et Recherche globale ajoutés au MVP | US14, US16 |
| US manquantes | Plusieurs sources, onboarding, Réglages sans US | US ajoutées au MVP | US11, US13, US15 |
| Release | Jalon 1 sans tâche dédiée | Tâche `release.yml` ajoutée | T05 |
| URL de flux | Clé source + URL de flux | M3U : URL stockées telles quelles en local ; Xtream : URL sans identifiants ; aucune URL complète dans les logs | ADR 0002, T04, US01, US05 |
| Réglages | Pas de stockage prévu | Table `settings` dans drift | ADR 0003, T04 |
| Modèle `channels` | Pas d'en-têtes par chaîne | Colonnes `user_agent`, `referer` (`#EXTVLCOPT`) | T04, US01 |
| Films dans une M3U au MVP | RG7 en v1.2 | Masqués (non importés, comptés dans le rapport) | US01 |
| Direct TV (13/12/2026) | Maquette TV-05 : chaînes en cartes 16:9 groupées par catégorie | Catégories sur deux colonnes, puis chaînes de la catégorie comme sur PC (liste et aperçu, PC-05) sans la rangée des catégories | T10 |
| Jumelage TV | RG12 : seulement sur « Ajouter une source » | Aussi sur l'écran Bienvenue ; code à 6 chiffres pour la saisie de secours | US09 |
| Jumelage TV, arrêt du serveur (13/12/2026) | RG12 : le serveur tourne tant que l'écran « Ajouter une source » est ouvert | Il tourne tant que le QR code est affiché : la saisie à la télécommande (TV-02) l'arrête, le retour au téléphone en relance un avec un nouveau jeton ; Bienvenue, sous l'ajout de source, n'en garde pas ouvert | US09 |
| Saisie TV (13/12/2026) | Maquette TV-02 : « étape 2 sur 3 », lien « Retour » | Un seul formulaire (type, URL ou compte Xtream), légende « Nouvelle source » ; bouton rond « < » et « Annuler » ; pas d'onglet Fichier sur TV | US09 |
| Réglages des maquettes | Absents de la spec | Thème Système, langue audio préférée, rapports de plantage locaux | US15, ADR 0005 |
| Prototype iOS | Jalon 0 (plan) / jalon 1 (risques) | Jalon 0, vérifié sur simulateur iOS en CI | T03 |
| Dépendances | Stack fermée | `material_ui`, `file_selector`, `url_launcher`, `shelf`, `network_info_plus`, `qr_flutter` | ADR 0004 |
| Dimensions des composants | Valeurs de `bundle.css` hors tokens | Constantes de `verre_metrics.dart`, `tokens.json` inchangé ; mobile sous 600 px de petit côté ; libellés d'onglets réduits à 200 % | ADR 0006, T02 |
| Contraste de l'accent clair | `tokens.json` : `accent` clair `#0071e3` (4,31:1 sur `bg`, sous AA) | `#0066cc` (5,1:1), validé le 30/11/2026 ; `tokens.json` modifié | T02 |
| Routes de développement | — | Compilées en debug, ou en profile/release avec `--dart-define=DASTV_DEV_ROUTES=true` (IPA de test du prototype) | ADR 0007, T03 |
| `sqlite3_flutter_libs` | Dans la stack | Retiré : en fin de vie (`0.6.0+eol`) ; `sqlite3` 3.x embarque SQLite et FTS5 par ses hooks de build | ADR 0009, T04 |
| Dépendances | Stack fermée | `path_provider` ajouté (emplacement de la base) | ADR 0009, T04 |
| Clé stable `channel_key` | Une colonne « source + stream_url » | Deux colonnes `source_id` + `stream_url` en clé primaire, cascade à la suppression de la source ; historique sans doublon | ADR 0009, T04 |
| User-Agent par défaut | US15 : « PhoneTv/<version> » | `dastv/<version>` | ADR 0009, T04 |
| Nom de l'app (10/12/2026) | PhoneTv | Nom affiché « DAStv » (titre, fenêtres, icône Android et iOS, lanceur Linux, installeur Windows, textes, notes de version) ; identifiants techniques inchangés en `dastv` : paquet, `io.github.lucasdslvra.dastv`, binaire, fichiers des releases, dossier de données, User-Agent | US06 |
| Sauvegarde Android | — | Désactivée (`allowBackup="false"`, règles d'extraction) : la base contient les URL M3U avec identifiants | ADR 0009, T04 |
| Entrée M3U sans nom | — | Nommée d'après `tvg-id`, sinon « Chaîne N » ; jamais l'URL | US01 |
| Source « fichier local » | Pas de type dédié | Type `m3u`, `url = file:///<nom du fichier>`, sans migration | US01 |
| Playlist sans chaîne | — | Refusée : vide, ou seulement des films et séries (message dédié) | US01 |
| Détection du format M3U | En-tête `#EXTM3U` | Accepté aussi sans en-tête si un `#EXTINF` figure dans les 20 premières lignes non vides | US01 |
| Doublons dans une playlist | — | Première occurrence gardée (clé source + URL), doublons comptés dans le rapport | US01 |
| Annulation de l'import | — | Possible pendant le téléchargement seulement ; l'enregistrement est une transaction unique | US01, ADR 0011 |
| Écran Direct PC | Liste + aperçu (PC-05) | Aperçu à droite si la place le permet (liste 380 à 460 px + 40 + aperçu 520 px au moins) ; sinon liste seule et un clic ouvre le plein écran | US01, US02 |
| Numéros de chaîne | PC-05 et PC-11 les affichent | Pas de numéro au MVP : rien ne les porte en base (`tvg-chno` non lu) | US02 |
| Bouton Volume (PC-11) | Bouton sans réglage décrit | Couper ou rétablir le son, sur PC seulement ; sans icône « son coupé » dans la fiche Icônes, le bouton passe en blanc inversé quand le son est coupé | US02 |
| Lecteur sans guide | Titre du programme, horaires et barre de temps | Chaîne sans programme en cours : titre = nom de la chaîne, sur-titre = groupe, badge DIRECT seul. Bouton Guide affiché depuis US04 (Favoris ajouté par US03) | US02, US03, US04 |
| Écriture de l'historique | « Chaque lecture » | À la première image, pas à l'ouverture ; une ligne par chaîne, 50 au plus | US02, ADR 0012 |
| Glisser sur mobile | Charte : « glisser haut/bas = zapping » | Pas de glisser (décision du 06/12/2026, remplace « vers le haut = suivante ») : on zappe avec les boutons Chaîne précédente / suivante des commandes | US02 |
| Plein écran PC | « Plein écran » | Le lecteur couvre la fenêtre et la passe en plein écran natif ; son bouton ne bascule que la fenêtre ; Échap ou Fermer revient à l'aperçu sans couper la lecture | US02, ADR 0012 |
| Logos de chaîne | « Cache disque » | `LogoCache` maison (hachage FNV-1a, 6 téléchargements simultanés), sans dépendance | ADR 0011, US01 |
| Recherche de chaînes | « FTS5 sur nom » | `LIKE` sur `nom_normalise` (sous-chaîne, accents et casse ignorés) ; FTS5 gardée pour US16 | US03, ADR 0016 |
| Normalisation des noms | Minuscules, sans accents | Plus de lettres latines et accents combinants ; migration 1 → 2 qui recalcule `nom_normalise` | US03, ADR 0016 |
| Champ de recherche de Direct | Texte indicatif « Chaînes, programmes » (PC-05, MO-05) | « Rechercher une chaîne » : Direct ne cherche que les chaînes ; les programmes se cherchent dans l'écran Recherche (US04) | US03, US04 |
| Favoris sur mobile | MO-05 et MO-11 sans bouton favori | Cœur dans le transport du lecteur mobile, comme PC-11 | US03 |
| Chips de Direct | Maquettes : « Favoris » choisi | « Favoris » en premier, « Toutes » choisi par défaut ; choisir un chip efface la recherche | US03 |
| Icône cœur plein | Fiche Icônes : cœur en trait seulement | `heartFill`, même tracé rempli, comme « Retirer des favoris » dans PC-05 | US03 |
| Focus PC des éléments posés dans un conteneur | `focus-scale` et `shadow-focus` partout (CLAUDE.md) | Segment, chip et en-tête « Options avancées » ne grandissent pas (ils débordaient de leur piste ou de leur carte, et la rangée de chips rogne) : survol en `surface-2`, focus clavier en liseré `accent` 2 px (`vInsetFocusBorder`). La fiche Chips ne prévoit d'agrandissement qu'en TV, qui reste à faire au jalon 4 | US01 |
| Boutons Rechercher et Réglages (US14) | Toujours dans la barre du haut et les en-têtes mobiles | Masqués tant que leur écran n'existe pas (US16, US15) | US14, ADR 0017 |
| Hero et carte vedette sans image | Texte `on-media` (blanc) quel que soit le thème | Sans image (pas de guide, ou programme sans `<icon>`) : fond `surface-1`, couleurs du thème, logo de la chaîne à droite (PC) ou en haut à droite (mobile) ; avec image : fond sombre sous l'image pendant le chargement | US14, US04 |
| Carte vedette mobile | MO-04 : 196 px | 176 px, comme la fiche Carte vedette et la charte | US14 |
| Zapping depuis l'Accueil | — | Tuile favorite : dans les favoris. Hero : dans les favoris si la chaîne en fait partie, sinon dans toutes les chaînes | US14 |
| Accueil sans chaîne récente ni favori | — | État vide « Votre accueil est encore vide », bouton « Voir les chaînes » | US14 |
| Démarrage | — | Accueil dès qu'une source existe, sinon écran provisoire (US13) ; outils de développement sur `/dev` | US14, ADR 0017 |
| Textes de l'écran Bienvenue | « Bienvenue sur PhoneTv » ; PC-01 parle du compte, du guide et des films | « Bienvenue sur DAStv » ; « Ajoutez la playlist fournie par votre opérateur pour retrouver vos chaînes. » jusqu'aux v1.1 et v1.2 | US13 |
| Mention « aucun contenu » | PC-01 : « PhoneTv est un lecteur : l'application ne fournit aucun contenu et n'en suggère aucun. » | « DAStv ne fournit aucun contenu. » sur PC comme sur mobile | US13 |
| Barre de l'écran Bienvenue PC | Logo et bouton Réglages | Logo seul jusqu'à US15 ; depuis US15, bouton Réglages (aussi sur mobile), sans le groupe Contenu tant qu'aucune source n'existe | US13, US15 |
| « Fichier local » | Lien vers le formulaire d'ajout | Formulaire ouvert sur l'onglet Fichier ; après le premier import, l'Accueil (depuis Direct, toujours Direct) | US13, ADR 0018 |
| Démarrage (remplace la ligne précédente) | — | Redirection go_router : écran Bienvenue sans source, Accueil dès la première, retour à l'écran Bienvenue quand la dernière est supprimée | US13, ADR 0018 |
| Recherche de chaînes (US16) | « FTS5 sur `channels.nom` » | `LIKE` sur `nom_normalise`, comme Direct ; table `channels_fts` et ses triggers retirés (migration 2 → 3) | US16, ADR 0019 |
| Source d'un résultat | PC-13 et MO-13 : toujours à droite du nom | Affichée dès que deux sources au moins sont actives | US16, ADR 0019 |
| Bouton Rechercher (remplace en partie la ligne « Boutons Rechercher et Réglages ») | Barre du haut et en-têtes mobiles | Barre PC et en-tête mobile de l'Accueil ; ni dans l'en-tête mobile de Direct (son propre champ, MO-05) ni sur l'écran Bienvenue | US16, ADR 0019 |
| Recherche avant le 2e caractère | — | Rien sous le champ ; texte indicatif « Rechercher une chaîne » | US16 |
| Mise en évidence du terme cherché | Maquettes Recherche seulement | Aussi dans la recherche de Direct | US16 |
| Accès à l'écran Sources | Sous Réglages (PC-03 : fil d'Ariane « Réglages » ; MO-03 : retour « Réglages ») | Fin avec US15 : Réglages › Contenu › Sources ; retour par un bouton rond « Retour » (voir « Boutons retour »). Avant US15 : bouton icône Réglages, libellé « Sources », dans la barre PC et les en-têtes mobiles de l'Accueil et de Direct, qui ouvre Sources ; pas de fil d'Ariane ; retour « Retour » sur mobile ; absent de l'écran Bienvenue | US11, ADR 0020 |
| Rafraîchir sur mobile | MO-03 : « Balayez une source vers la gauche pour la modifier ou la supprimer » | Le balayage montre Rafraîchir, Modifier et Supprimer, aussi déclarées en actions d'accessibilité | US11 |
| Bouton « Plus » (PC-03) | Contenu non décrit | Menu Modifier, Supprimer : `VOptionsPanel.menu`, variante d'actions du panneau d'options, aux couleurs du thème | US11, ADR 0020 |
| Enregistrer « Modifier » | — | URL ou en-têtes changés : la source se rafraîchit aussitôt ; nom effacé = nom actuel gardé ; fichier local : pas d'URL à modifier (« Rafraîchir » redemande le fichier) | US11, ADR 0020 |
| État « erreur » d'une source | — | En mémoire seulement, sans colonne ; un échec au lancement ne s'affiche que dans l'écran Sources | US11, ADR 0020 |
| Ligne en erreur sur mobile | MO-03 : « Réessayer » sans interrupteur | Comme la maquette : désactiver passe par une réussite ou le balayage | US11 |
| Source désactivée | — | Ni bouton Rafraîchir ni rafraîchissement au lancement ; Modifier et Supprimer restent | US11 |
| Badge « À jour » | PC-03 : sur la source à jour | Seulement si la dernière mise à jour date de 24 h au plus ; au-delà (fichier local), la date seule | US11 |
| Note sous la liste (PC-03) | « Vos favoris et votre progression sont conservés. » | « Vos favoris et votre historique sont conservés. » jusqu'à la v1.2 ; comme la maquette depuis US08 | US11, US08 |
| Badge d'erreur | PC-03 « Impossible de joindre le serveur », MO-03 « Serveur injoignable » | Un libellé court par type d'échec, le même sur PC et mobile (« Impossible de joindre le serveur », « Playlist introuvable (404) »…) ; réduit s'il dépasse la place | US11 |
| Ligne source à 200 % | — | À partir de 150 % de texte, interrupteur, « Plus » et action passent sous le nom | US11 |
| Icône d'une source | PC-03 : fichier et lien sans règle | Lien : playlist en ligne ; fichier : fichier local ; serveur : Xtream | US11 |
| Retour après un ajout | Direct après l'import (US01) | Retour à l'écran d'où l'ajout a été ouvert (Direct ou Sources) | US11 |
| Retour des Réglages sur mobile | MO-14 : « Accueil » | Bouton rond « Retour » : les Réglages s'ouvrent aussi depuis Direct et l'écran Bienvenue | US15 |
| Boutons retour | Liens texte : fil d'Ariane « Réglages » (PC-03), « Réglages » (MO-03), « Accueil » (MO-14), « Retour » (PC-02, Modifier) | Partout un bouton icône rond plein, chevron gauche, libellé d'accessibilité « Retour », plus pratique (décision du 06/12/2026) : Réglages, Sources, rapports de plantage, Ajouter et Modifier une source sur PC, outils de développement. Les formulaires mobiles gardent « Annuler », qui annule la saisie | US15, ADR 0021 |
| Lignes des Réglages d'autres US | PC-14 et MO-14 : Guide, Préfixes films et séries, Épisode suivant, Limite du cache, Rechercher une mise à jour | « Épisode suivant automatique » affiché depuis US07 (activé par défaut) ; ligne Guide affichée depuis US04 (guide par défaut, ADR 0026), valeur « Par défaut » ou « Sources seules » ; « Rechercher une mise à jour » affichée depuis US17, aussi sur mobile (avant Licences) ; « Préfixes films et séries » (Contenu) et « Limite du cache » (Stockage) depuis US06, aussi sur mobile (décision du 08/12/2026) | US15, US17, US06, US07 |
| Cache des images (PC-14) | « 312 Mo sur 500 Mo » et jauge | Comme la maquette depuis US06 ; sur mobile, la taille seule reste sur « Vider le cache » (MO-14), suivie de « Limite du cache » | US15, US06, ADR 0021, ADR 0027 |
| Réglages sur mobile | MO-14 sans langue audio ni licences | « Langue audio préférée » (Lecture) et groupe « À propos » avec « Licences open source », exigés par les critères ; mention « dastv 1.0.0 · ne fournit aucun contenu. » sous ce groupe | US15 |
| Sous-titre de Sources (PC-14) | « Playlists M3U et comptes Xtream » | Comme la maquette depuis US05 (« Playlists M3U » avant) | US15, US05 |
| Choix d'un réglage | Lignes à chevron, détail non dessiné | Dialogue (feuille sur mobile) : liste à coche, « Annuler » ; en-têtes dans deux champs, « Enregistrer » | US15 |
| User-Agent et Referer (PC-14) | Deux lignes | Les deux ouvrent le même dialogue (focus sur le champ de la ligne) ; champ vidé = défaut | US15, ADR 0021 |
| Rapports de plantage | Interrupteur seul (PC-14, MO-14) ; ADR 0005 : « Voir », « Copier », « Signaler sur GitHub » | Une fois activé, ligne « Voir les rapports » vers un écran sans maquette (liste, puis dialogue Signaler sur GitHub / Copier / Fermer) ; désactiver efface les rapports ; sous-titre « Désactivés par défaut. Gardés sur cet appareil, rien n'est envoyé. » | US15, ADR 0005, ADR 0021 |
| Langues audio proposées | — | Langue de l'app, puis français, anglais, allemand, espagnol, italien, portugais, néerlandais, arabe, turc, polonais (noms dans leur langue) | US15 |
| Thème à 200 % (PC) | — | Le contrôle segmenté passe sous le libellé, réduit s'il dépasse la ligne | US15 |
| Essais sur appareil | Porte du jalon 0 (« les 4 plateformes lisent un flux ») et objectifs mesurés (60 i/s, démarrage, mémoire, recherche) | Comptés en dette technique (décision du 06/12/2026) : la v1.0 sort sans eux ; liste dans « À traiter » | T03, T04, US01, US02, US03 |
| Affichage de l'historique | Historique au MVP, emplacement non précisé | Rangée « Récemment regardées » sur l'Accueil, sous Favoris (décision du 06/12/2026) ; la chaîne du hero y figure aussi ; jusqu'à 50 tuiles, sans « Tout voir » ; une tuile récente zappe dans toutes les chaînes, comme Direct, et non dans l'historique | US12 |
| Vérification des mises à jour | « Au démarrage », sans version ni US | v1.0 : au démarrage au plus une fois par jour, et « Rechercher une mise à jour » dans Réglages ; page de la release sur toutes les plateformes, iOS compris, jusqu'à la source AltStore (jalon 3). Proposition dans un dialogue (« Voir la nouvelle version », « Plus tard », de nouveau le lendemain), pas sur le lecteur plein écran ; au démarrage, rien ne s'affiche si l'app est à jour ou en cas d'échec ; date enregistrée avant la requête (décisions du 06/12/2026) | US17, ADR 0023 |
| IPA iOS | Question ouverte : IPA dès la v1.0 ? | Oui : IPA non signée publiée dès la v1.0 (décision du 06/12/2026), installation par AltStore / SideStore ; guide et source AltStore au jalon 3 | T05 |
| Appels réseau autorisés | CLAUDE.md : « GitHub (Pages, Releases) » | L'API GitHub Releases (`api.github.com`) est couverte, requête anonyme seulement (décision du 06/12/2026) | US17 |
| Paquets Linux | AppImage + tar.gz sur `ubuntu-latest` | AppImage sur `ubuntu-22.04`, avec la libmpv et le FFmpeg d'Ubuntu (GPL-2.0, HEVC compris) ; texte GPL et archive des paquets sources jointes à chaque release (option A, décision du 06/12/2026). tar.gz sur `ubuntu-24.04`, qui demande la `libmpv.so.2` du système : Ubuntu 22.04 n'a que `libmpv.so.1`, donc on y prend l'AppImage | T05, ADR 0022 |
| Version d'une release | — | Le tag `vX.Y.Z[-suffixe]` doit porter la version de `pubspec.yaml`, sinon le workflow s'arrête ; le numéro de build vient de `pubspec.yaml`, à augmenter avant chaque tag | T05, ADR 0022 |
| Installeur Windows | Inno Setup ou MSIX | Inno Setup, par utilisateur sans droits administrateur (« pour tous » au choix) ; runtime Visual C++ copié à côté de l'exe | T05, ADR 0022 |
| Icône de l'application | Absente de la spec et de la charte | Logo `VBrand` (pastille `inverse-bg`, icône lecture `inverse-text`) sur le fond `bg` sombre, sur les 4 plateformes ; générée par `tool/gen_icons.dart` depuis `tokens.json` (décision du 06/12/2026, intégrée à T05) | T05, ADR 0022 |
| AppImage (remplace en partie la ligne « Paquets Linux ») | AppImage + tar.gz | La v1.0 sort avec le tar.gz seul sous Linux (Ubuntu 24.04+, Debian 13+, Fedora) ; AppImage mise de côté (décision du 06/12/2026), job dans `appimage.yml` lancé à la main. Ubuntu 22.04 n'a pas de paquet dastv d'ici là | T05, ADR 0022 |
| Chaîne XMLTV (option A, 06/12/2026) | US04 puis US05 (« même chaîne de parsing que US04 ») | US05 pose la chaîne commune (tables, parseur en isolate, gzip, lots de 500, UTC, purge RG5) pour Xtream seulement ; US04 ajoute le rapprochement RG3, le guide `url-tvg` des M3U et l'affichage ; l'EPG public attend T08 | US05, US04, ADR 0024, ADR 0025 |
| Modèle EPG | `epg_channels` sans source | `source_id` nullable (NULL = EPG public), index unique `(ifnull(source_id, 0), tvg_id)` ; un guide par source | US05, ADR 0024 |
| Extension des flux Xtream | `.ts` ou `.m3u8` | `ts`, `m3u8` seulement si le compte n'autorise pas `ts` ; fixée à l'import | US05, ADR 0024 |
| Fiche d'une source Xtream (PC-03) | « Expire le 2 déc. », « 2 connexions max », films et séries | Méta « 2 connexions max » ; expiration à moins de 7 jours : badge `warning` « Expire le … », au-delà : méta « Expire le … », passée : badge `danger` « Expiré le … », sans date : rien ; un seul badge (erreur, puis compte, puis « À jour ») ; compteurs films et séries en v1.2 | US05 |
| URL du guide Xtream | `xmltv.php` | Le champ Guide sert s'il est rempli, sinon `xmltv.php`, jamais stockée ; un échec du guide ne bloque pas l'ajout (toast « guide indisponible ») | US05, ADR 0024 |
| Identifiants Xtream | Modifier non décrit | Dans « Modifier » : identifiant prérempli, mot de passe vide = inchangé ; sans identifiants dans le coffre : badge « Identifiants manquants », ressaisie obligatoire, échec sans « Réessayer » au lecteur | US05, ADR 0024 |
| Texte de l'écran Bienvenue | — | « Ajoutez la playlist ou le compte fourni par votre opérateur pour retrouver vos chaînes et le guide des programmes. » | US05 |
| EPG public (06/12/2026) | Repli sur l'EPG public du pipeline (Pages) quand la source n'a pas de guide | Mis de côté avec T08. Repli sur le guide par défaut (epgshare01) si l'utilisateur l'a activé, sinon aucun programme sans guide de source | US04, T08, ADR 0026 |
| Guide par défaut (06/12/2026) | Aucun appel réseau hors fournisseur et GitHub ; EPG public seulement par Pages | Guide public epgshare01 proposé une fois après l'ajout d'une source, et dans Réglages et l'écran Guide vide ; téléchargé seulement après « Activer ». Mise à jour une fois par jour app ouverte (démarrage puis toutes les heures), ETag, Wi-Fi seulement sur téléphone sauf réglage. Un seul guide gardé, programmes des seules chaînes sans guide propre, fichier téléchargé supprimé, `VACUUM` quand plus d'un quart de la base est libre. Exception ajoutée à CLAUDE.md ; `connectivity_plus` ajouté | US04, ADR 0026 |
| Rapprochement RG3 | `tvg-id`, puis nom normalisé si `tvg-id` absent | Le nom sert aussi quand le `tvg-id` existe mais est absent du guide ; d'abord dans le guide de la source de la chaîne, puis dans le guide par défaut ; entre homonymes, la chaîne du pays de l'appareil (`tvg-id` en `.fr`) d'abord ; calculé à l'import (`channels.epg_channel_id`) | US04, ADR 0025, ADR 0026 |
| Onglets de la Recherche (avec US04) | Tout, Chaînes, Programmes, Films, Séries | Tout, Chaînes, puis Programmes dès qu'une source active a un guide, Films dès qu'une source active a des films (US06) et Séries dès qu'une source active a des séries (US07) ; sinon aucun onglet. Un programme à venir ouvre le Guide (sur aujourd'hui, à l'heure courante) ; un programme en cours lance sa chaîne. Section « Films », « Séries » ou « Films et séries » selon le catalogue (US07) : une rangée d'affiches sous les autres sections sur Tout, une grille sur le chip Films ou Séries ; une affiche ouvre la fiche | US04, US16, US06, US07 |
| Méta « Guide : … » d'une source (PC-03) | « Guide : public (GitHub Pages) » | « Guide : fournisseur » sur PC quand la source a des programmes ; « Guide : fichier local » pour un guide choisi sur l'appareil ; « Guide : par défaut » quand des chaînes suivent le guide par défaut ; pas sur mobile (MO-03) ; « Guide : public » attend T08 | US04 |
| Guide depuis un fichier local (06/12/2026) | Guide d'une source par URL seulement (champ « Guide des programmes », `url-tvg`, `xmltv.php`) | « Choisir un fichier… » sous le champ Guide (Ajout et Modifier, M3U et Xtream) : fichier XMLTV `.xml` ou `.xml.gz` lu sur place, jamais copié ni gardé ; seul son nom est enregistré (`file:///nom.xml` dans `sources.epg_url`). Importé à l'ajout puis à chaque nouveau choix dans Modifier ; jamais relu au rafraîchissement, donc vidé par la purge RG5 au bout de 3 jours. Échec : « guide indisponible » dans le toast d'ajout, badge « Guide illisible » dans Sources après Modifier | US04, ADR 0025 |
| Détails des films M3U (08/12/2026) | RG10 : `get_vod_info` pour les films Xtream | Aussi pour une playlist M3U générée par un serveur Xtream (URL `/movie/{utilisateur}/{mot de passe}/{id}.{ext}`) : serveur et identifiants lus dans l'URL du film ; les autres films M3U n'ont que ce que la playlist donne | US06, ADR 0027 |
| Catalogue des films M3U (08/12/2026) | Une playlist M3U n'a que ce qu'elle donne (RG7) | Playlist générée par un serveur Xtream : après l'import, `get_vod_streams` du même serveur complète les films (date d'ajout, note, année, sortie, genres, affiche manquante) ; un échec n'annule pas l'import | US06, ADR 0027 |
| Chargement des affiches et des détails (08/12/2026) | Affiches à leur URL, détails à l'ouverture de la fiche (RG10, RG11) | Affiches TMDB en `w500` dans les grilles et rangées ; client des images aux délais courts (5 s, 12 s) ; file par serveur (10 à la fois sur TMDB, 4 ailleurs, par précaution), de la plus récente demande à la plus ancienne, serveur muet 3 fois de suite mis de côté 10 minutes ; un écran préchargé d'avance ; fiche : affiche en cache aussitôt, fond en fondu par-dessus ; détails préchargés au survol ou au focus (300 ms) et à l'appui | US06, ADR 0027 |
| Recherche des films (08/12/2026) | FTS5 sur le titre | `LIKE` sur `titre_normalise` (jokers échappés), comme les chaînes ; à mesurer sur 50 000 films | US06, ADR 0027 |
| Filtres de l'écran Films (08/12/2026) | Genre et Année (spec), boutons « Genre : Tous », « Année : Toutes » (PC-07) | Genre obligatoire : genres déduits du champ `genre` Xtream, de la catégorie et des détails (17 genres) ; choix dans un dialogue (feuille sur mobile) ; compteur « N titres » à côté du titre, mis à jour à chaque chip, filtre ou recherche | US06, ADR 0027 |
| Chips de l'écran Films (08/12/2026) | « Ajoutés récemment », puis les catégories (PC-07) | « Ajoutés récemment » (films ajoutés par leur source depuis 31 jours au plus : date du fournisseur, sinon date du rafraîchissement où le film est apparu ; le catalogue du premier import d'une playlist M3U n'est pas daté ; chip absent s'il est vide, choisi par défaut sinon), « Tous » (tout le catalogue, dans le même ordre : derniers ajoutés d'abord, puis les films sans date dans l'ordre du fournisseur), « Favoris » juste à côté, puis les catégories dans l'ordre du fournisseur et « Sans catégorie » en dernier | US06 |
| Fiche film (08/12/2026) | Badges 4K et 5.1, ligne « Audio », Reprendre / Depuis le début (PC-09) | Badge de qualité seul (4K, FHD, HD, SD), pas de ligne Audio ; badge « Nouveau » si le film est sorti depuis 31 jours au plus ; « Lecture » seul jusqu'à US08 ; bande-annonce si le fournisseur donne une vidéo YouTube, ouverte dans le navigateur ; retour par un bouton rond « < » à la place de « < Films » | US06, ADR 0027 |
| Navigation Films (08/12/2026) | Films et Séries toujours dans la pilule (PC) et Vidéothèque dans la barre d'onglets (mobile) | Films (PC) seulement si une source active a des films, Séries (PC) seulement si une source active a des séries (US07) ; Vidéothèque (mobile) si l'un ou l'autre existe, avec le segment Films / Séries de MO-07 quand les deux existent (US07) ; rangée « Reprendre » avec US08 | US06, US07 |
| Lecteur VOD (08/12/2026) | PC-12 | Mêmes commandes que le lecteur direct (fermer, audio et sous-titres, son et plein écran sur PC) ; −10 s, Pause, +10 s dans le transport sur PC et au centre sur mobile ; Espace, ← et → au clavier ; retour à la fiche à la fin du film. Épisode (US07) : bouton « Épisodes » (liste de la saison en cours dans le panneau d'options), carte « Épisode suivant » en bas à droite à la fin de l'épisode | US06, US07 |
| Schéma des séries et de la progression (10/12/2026) | `series` : id, source_id, id_fournisseur, titre, affiche, categorie, synopsis, details_maj_le ; `playback_progress` : content_key unique | `series` avec en plus `id_xtream`, `titre_normalise`, `fond`, `casting`, `annee`, `note`, `genres`, `ajoute_le`, `position` et l'index `series_latest` ; `playback_progress` à clé `(source_id, stream_url)` comme les favoris ; favori d'une série en `series:{id_fournisseur}` | US07, ADR 0028 |
| Épisodes M3U sans motif (10/12/2026) | RG8 : à défaut de motif, saison unique | Saison 1, numérotés dans l'ordre de la playlist ; rangés dans la série du même nom, sinon celle du `group-title` sans son préfixe (« Séries \| Les Veilleurs » → « Les Veilleurs »), sinon une série à leur nom | US07, ADR 0028 |
| Source de films ou de séries seulement (10/12/2026) | — | Acceptée : le refus « films et séries seulement » d'US06 disparaît ; une source n'est refusée que sans chaîne, film ni épisode | US07, ADR 0028 |
| Épisode suivant (10/12/2026) | US07 : à la fin d'un épisode, le suivant démarre après un compte à rebours de 10 s, annulable ; réglage des maquettes absent de la spec | Carte `VUpNext` 10 s avant la fin de l'épisode, compte à rebours sur le temps qui reste ; le suivant démarre dès la fin (demande du 10/12/2026). « Lire maintenant », « Annuler » et Échap ; annulée, ou revenu en arrière, la carte part ; annulée, retour à la fiche à la fin. Durée inconnue : carte à la fin, puis 10 s. Réglage « Épisode suivant automatique » dans Réglages › Lecture, activé par défaut ; désactivé, ou sans épisode suivant, retour à la fiche | US07, ADR 0028 |
| Fiche série (10/12/2026) | PC-10, MO-10 : « Reprendre S1 · É4 », barres de progression | « Lecture S1 · É5 » (premier épisode pas encore vu) et mention « Vu » jusqu'à US08 ; saison ouverte : celle de cet épisode ; série Xtream : épisodes chargés à l'ouverture (RG10), « Chargement des épisodes… » en attendant | US07 |
| Chips de l'écran Séries (10/12/2026) | PC-08 | Mêmes chips que l'écran Films (« Ajoutés récemment », « Toutes », « Favoris », catégories), sans Genre ni Année ; « Vues récemment » après « Favoris » dès qu'un épisode a été regardé, la dernière série regardée d'abord (demande du 10/12/2026 ; pas de chip côté Films, la rangée « Reprendre » arrive avec US08) ; compteur « N séries » ; légende des affiches « 2 saisons » ou « 1 saison · 8 épisodes » | US07 |
| Contenu entamé (10/12/2026) | RG9 : un contenu vu à plus de 90 % quitte la rangée « Reprendre » | Entamé : position d'au moins 30 s et inférieure à 90 % de la durée connue ; la règle suit la position, pas la mention « vu » (qui ne se perd plus) : un film vu puis revu jusqu'à la moitié revient dans la rangée | US08, ADR 0029 |
| Carte « Reprendre » (10/12/2026) | PC-04 : l'épisode ouvre le lecteur, le film sa fiche ; PC-07, PC-08 : la fiche | Toute carte reprend directement dans le lecteur, à la position enregistrée ; le choix « Depuis le début » reste sur la fiche | US08, ADR 0029 |
| Rangée « Reprendre » (10/12/2026) | Spec : contenus entamés ; maquettes : une carte par série | Une carte par série (son épisode entamé le plus récent), 20 contenus au plus ; masquée pendant une recherche (Films, Séries) ; sur PC, la rangée et les chips défilent avec la grille | US08, ADR 0029 |
| Temps restant d'une carte (10/12/2026) | PC-04 : « 1 h 02 restante » pour un film, « 18 min » pour un épisode ; MO-04 : « 18 min » | « 1 h 02 restantes », « 18 min restantes » pour tous, comme le hero de l'Accueil ; méta sur une ligne, coupée si le texte est agrandi (le temps restant garde au plus la moitié de la largeur) | US08, ADR 0029 |
| Fiche série (remplace la ligne du 10/12/2026 sur US07) | PC-10, MO-10 : « Reprendre S1 · É4 », barres de progression | Depuis US08 : « Reprendre S1 · É4 » si le dernier épisode regardé est entamé (reprise sans demander), sinon « Lecture » du premier épisode pas encore vu ; barre des épisodes entamés ; un épisode entamé de la liste ouvre le choix de reprise (dialogue sur PC, feuille sur mobile), absent des maquettes | US08, ADR 0029 |
| Méta des cartes sur mobile (10/12/2026) | MO-04 : « S1 · É4 » et « 18 min » ; MO-07, MO-08 : pas de méta | Comme les maquettes : méta sur l'Accueil mobile, aucune sur les écrans Films et Séries mobiles | US08 |

## À traiter

Ce qui a été repéré pendant une US mais sort de son périmètre, et ce que la spec prévoit hors MVP sans US.

- **Dette, essais à la main** (décision du 06/12/2026, ne bloquent pas la v1.0) : lecture sur les 4 plateformes (tableau T03, iOS à relancer avec le correctif `fix/t03-erreurs-mpv`) ; coffre sur les 4 plateformes (tableau T04) ; mesures Galaxy S8+ : import à 60 i/s (US01), démarrage d'une chaîne et mémoire 1080p (US02), recherche sur 10 000 chaînes en moins de 50 ms (US03). Détail des commandes dans les lignes US01, US02 et US03 ci-dessous.
- Chip « Récents » dans Direct (US12) : plus tard, aucune maquette.
- **EPG public mis de côté le 06/12/2026** : T08 (pipeline public) attend votre reprise ; recherche et décisions dans la fiche T08. À la reprise : guide public en repli dans le rapprochement RG3 (`matchChannelsToGuideSql`) et dans `watchHasGuide`, méta « Guide : public » de Sources (ADR 0025).
- Catch-up / replay : P1 v1.2, aucune US.
- Navigation télécommande sur l'ensemble des écrans TV : socle dans T09 (écrans actuels parcourables à la croix) ; mises en page TV propres à chaque écran (TV-03 à TV-14) : T10.
- Guide d'installation iOS dans le README et source AltStore : jalon 3.
- Écran Licences sous Linux (T05) : il indique « libmpv du système », faux dans l'AppImage (libmpv d'Ubuntu, GPL-2.0). Détecter l'AppImage (`APPIMAGE` dans l'environnement) et afficher la GPL-2.0 et le renvoi vers l'archive des sources ; le fichier de mentions joint suffit en attendant (ADR 0022).
- `ci.yml` et `ios-prototype.yml` : passer aux versions actuelles des actions (`checkout@v7`, `setup-java@v6`, `upload-artifact@v7`) et à Java 21, comme `release.yml` (T05).
- Écran de lancement Android : encore celui de Flutter (fond blanc en thème clair du système, noir en sombre), avant le fond `bg` de l'app. À aligner sur le thème Verre (T05 n'a traité que l'icône).
- Release : lancer l'AppImage dans la CI (smoke test sous `xvfb-run`) si cela reste fiable sans GPU (T05).
- **AppImage (T05), mise de côté le 06/12/2026** : la mettre au point avec `.github/workflows/appimage.yml` (Actions › AppImage (essai) › Run workflow), puis remettre le job dans `release.yml` et dans les `needs` de publish, les lignes AppImage des notes de release et du README, et retirer « not published yet » de `packaging/third_party_notices_header.txt`. Dernier échec : `jq` absent du conteneur pour `subosito/flutter-action` (ajouté depuis, non essayé).
- AppImage (T05) : essayer sur un Ubuntu 22.04 de bureau neuf (libjack, libva-wayland présentes ?) ; l'essai du 06/12/2026 couvre Fedora 43 (lancement et lecture) et la résolution des bibliothèques sur Debian 13 et Ubuntu 24.04 (ADR 0022).
- Archive des sources de l'AppImage : environ 500 Mo par release (option A). À réduire si besoin en retirant des dépendances de FFmpeg inutiles à dastv, ce qui demanderait une libmpv compilée par nos soins (option B).
- Picture-in-picture et synchronisation multi-appareils : P2, plus tard.
- Styles TV des widgets (jalon 4) : tailles `.v-tv` (bouton 68 px, bouton icône 68 px, pilule 24 px…), passage en blanc inversé au focus, voile blanc à 20 % sur l'onglet courant non focalisé : T09. T02 ne pose que le socle `VFocusable` (focus toujours visible, ×1.08).
- Détection Android TV / Fire TV pour `FormFactor.tv` (jalon 4) : T09 ; aujourd'hui injecté par `VerreLayout`.
- T09, essais à la main : émulateur Android TV (API 34, 1080p) et un Fire TV (lanceur, bannière, croix, OK, Retour, touches média) ; `flutter run -d linux --dart-define=DASTV_FORM_FACTOR=tv` pour un aperçu sur PC.
- T09 : boutons de zapping du lecteur (« Chaîne précédente · ↑ ») sans règle `.v-tv` dans `bundle.css`, textes de 11 et 13 px sur TV ; à revoir avec TV-11 (T10).
- T09 : le Guide TV garde une fenêtre de 3 h ; 2 h et 6 chaînes avec TV-06 (T10).
- T09 : sur TV, un champ texte focalisé ouvre le clavier du système ; clavier à l'écran `VTvKeyboard` créé par US09 (TV-02), à reprendre pour la Recherche TV-13 (T10).
- Coût de `BackdropFilter` (verre) sur Android milieu de gamme : à mesurer quand les premiers écrans existeront (ADR 0006).
- Questions ouvertes de la spec : sources EPG publiques et droits de redistribution, `channelFilter` du pipeline (tranchées dans T08 le 06/12/2026) ; version minimale d'Android pour media_kit (T03 : media_kit demande l'API 16, l'app garde le minSdk 24 de Flutter, Android 7) ?
- Réglages TV à deux volets (charte, TV-14) : jalon 4 ; US15 reprend la mise en page PC sans le thème.
- Test d'intégration de lecture sur émulateur Android en CI : aujourd'hui lancé à la main (T03), à automatiser si le coût du job reste raisonnable.
- RG16 (jalon 4) : démarrage en 10 s sans boucle de reconnexion, à régler dans `EnginePlayerService` (ADR 0008).
- Messages d'erreur du lecteur au design Verre et choix des pistes dans l'interface : US02 (T03 ne pose que `PlayerFailureKind` et les pistes dans `PlayerService`).
- iOS : exclure `dastv.sqlite` des sauvegardes iCloud (`NSURLIsExcludedFromBackupKey`, code natif) ; aujourd'hui la base, avec les URL M3U, suit la sauvegarde de l'appareil (ADR 0009).
- US06 et suivantes : ne jamais afficher `error.toString()` à l'utilisateur (une `SqliteException` recopie les URL de la requête) ; message traduit selon le type d'erreur, détail dans `AppLog` seulement (fait pour US01 et US05 : `PlaylistImportFailure`, ADR 0011).
- US15 : brancher `defaultHeadersProvider` (`core/network/network_provider.dart`) sur les réglages `user_agent` et `referer` ; brancher les rapports de plantage (ADR 0005) sur `AppLog`.
- US01 : mesurer à la main l'import de 10 000 entrées avec la vraie barre de progression sur Galaxy S8+ (`flutter run --profile -d <appareil>`, « Ajouter une source » avec un fichier de 10 000 entrées, DevTools) et compléter le tableau T07 ; objectif 60 i/s.
- US15 : « Vider le cache » doit vider aussi `<cache de l'app>/logos` (ADR 0011).
- Numéros de chaîne (PC-05, PC-11) : lire `tvg-chno` à l'import (colonne et migration) ; aucune US ne le prévoit.
- Icône « son coupé » : absente de la fiche Icônes ; à ajouter si la variante pleine du bouton Volume ne suffit pas (US02).
- US02 : mesurer à la main sur Galaxy S8+ le démarrage d'une chaîne et la mémoire pendant un flux 1080p, compléter le tableau US02.
- Release Linux (AppImage) : embarquer une libmpv et un FFmpeg avec HEVC. Sinon le HEVC dépend des codecs de la distribution : `ffmpeg-free` de Fedora ne l'a pas (ADR 0014). La commande `dnf swap` est dans le README (compilation depuis les sources).
- media_kit_video corrigé (`third_party/`, ADR 0015) : retirer la copie quand une version publiée contient les PR amont #1466 (affichage EGL) et #1497 (dessin logiciel, proposée par dastv).
- Lecteur TV (jalon 4) : OK = bandeau d'infos, ← = liste des chaînes en surimpression (TV-11), tailles `.v-tv` du transport et du panneau d'options.
- Route `/dev/import` (T07) : peut être retirée quand la mesure US01 sur appareil sera faite.
- US03 : mesurer sur Galaxy S8+ une recherche sur 10 000 chaînes (objectif : moins de 50 ms, ADR 0016).
- US15 : ajouter Réglages à `mainActions` (`lib/app/main_shell.dart`) ; boutons icône de la barre PC et des en-têtes mobiles (Rechercher y est depuis US16).
- Recherche TV (TV-13, jalon 4) : clavier `VTvKeyboard`, résultats en cartes `VMediaCard` et `VPoster`.
- Hero sans image ni logo : le haut du hero reste vide sur `surface-1` (chaîne sans guide, ou programme sans `<icon>`). Visuel de remplacement si la charte en prévoit un.
- Accueil TV (jalon 4) : hero sur tout l'écran, une seule rangée qui dépasse en bas, pilule visible seulement en haut de l'accueil, rangées calées sur l'élément focalisé.
- US15 : bouton Réglages dans la barre de l'écran Bienvenue PC (PC-01), via `mainActions`.
- US09, essais à la main : émulateur Android TV et un Fire TV avec un téléphone sur le même Wi-Fi (QR code, adresse et code, M3U et Xtream, refus puis correction, 60 s sans connexion, 5 minutes d'inactivité) ; une box qui isole les clients Wi-Fi et un réseau invité ; une TV en Ethernet. Aperçu sur PC : `flutter run -d linux --dart-define=DASTV_FORM_FACTOR=tv` (sur Fedora, ouvrir le port le temps de l'essai : `sudo firewall-cmd --add-port=8080/tcp`).
- US09 : la page du téléphone n'embarque pas Inter (police du système) ; à servir depuis `assets/fonts/` si l'écart se voit.
- US09 : Réglages absents de Bienvenue TV, comme la maquette TV-01 ; à ajouter si les Réglages TV (TV-14, T10) doivent être joignables avant la première source.
- Aperçu TV sur Linux (13/12/2026) : avec Impeller, des bandes blanches à rayures traversent l'écran (Réglages, popups) et le journal répète « Frame bounds are not present in the atlas » (lettres manquantes dans la texture de texte) ; sans Impeller (`--no-enable-impeller`), plus aucune icône. Propre à l'aperçu sur PC : à vérifier en recette sur une vraie TV (Android TV, Fire TV).
- US15 : intercaler l'écran Réglages entre le bouton icône (aujourd'hui « Sources ») et l'écran Sources : libellé « Réglages », fil d'Ariane de PC-03, retour « Réglages » de MO-03 (ADR 0020).
- `get_short_epg` (programme en cours d'une chaîne Xtream sans attendre le guide complet) : non utilisé par US05 ni US04 (ADR 0024, 0025).
- US04 : mesurer à la main, en mode profile sur Galaxy S8+, l'ouverture du Guide sur une journée en cache (objectif : moins de 1 s), avec un vrai guide de plusieurs centaines de chaînes.
- Guide par défaut : mesurer sur Galaxy S8+ la durée de la mise à jour (fichier de 1,8 Go décompressé, 1 min 33 s sur PC) et l'effet sur la batterie ; mise à jour app fermée (`workmanager`, Android) si le besoin se confirme.
- Guide par défaut : une source rafraîchie qui apporte de nouvelles chaînes attend la mise à jour quotidienne suivante pour leurs programmes (seul l'ajout d'une source force une relecture).
- Guide local sur Android et iOS : vérifier sur appareil si le sélecteur du système copie le fichier dans le cache de l'app avant de le donner (place prise par un guide de plus de 1 Go) et la durée de lecture d'un tel guide sur Galaxy S8+.
- Guide local : rappeler qu'il faut le choisir de nouveau (il n'est jamais relu) ; un guide `.xml.gz` est bien plus léger à garder et à lire qu'un `.xml`.
- Recherche : un programme à venir ouvre le Guide sur aujourd'hui à l'heure courante ; l'ouvrir sur le jour et l'heure du programme, programme sélectionné.
- Sources : pendant l'import du guide Xtream, la barre « Mise à jour du guide… » montre l'avancement global de l'import, pas celui du guide seul.
- Guide TV (TV-06, jalon 4) : aperçu du programme focalisé, 2 h × 6 chaînes, tailles `.v-tv`.
- v1.2 : compteurs films et séries de la ligne d'une source (PC-03) ; les séries sont en base depuis US07.
- Essai à la main de US05 contre un vrai compte Xtream (catalogue de plusieurs milliers de chaînes, guide de plusieurs dizaines de Mo) sur Galaxy S8+ : durée et mémoire de l'import du guide.
- Écran Sources TV (TV-03, jalon 4) : liste et panneau de détail (« Rafraîchir maintenant », « Source active », « Supprimer la source »), tailles `.v-tv` de la ligne et de l'interrupteur.
- US06, essais à la main : contre un vrai compte Xtream (catalogue de plusieurs dizaines de milliers de films : durée de l'import, recherche en `LIKE` en moins de 50 ms sur Galaxy S8+, défilement de la grille), lecture d'un film MKV et d'un film MP4 sur les 4 plateformes, éviction du cache des images à la limite.
- US07, essais à la main : contre un vrai compte Xtream (catalogue de séries, `get_series_info` de plusieurs saisons, lecture d'un épisode MKV) et une vraie playlist M3U de séries (regroupement des noms sans motif) ; enchaînement des épisodes sur les 4 plateformes.
- Rapprochement des séries d'une playlist M3U d'un serveur Xtream : par nom (sans l'année finale) ; essayer aussi par numéro de flux des épisodes si des séries restent sans détails sur un vrai compte (ADR 0028). Une série non rapprochée garde le logo de son premier épisode comme affiche, souvent une image de l'épisode recadrée.
- Fiche film : afficher le casting en ligne cliquable (recherche par acteur) si une maquette le prévoit.
- Écran Films : chips de genre sur la ligne des catégories (possibles, décision du 08/12/2026) si les boutons Genre et Année ne suffisent pas.
- Préfixes films et séries : relancer le classement des sources M3U dès l'enregistrement (aujourd'hui au prochain rafraîchissement).
- US08, essais à la main : reprise d'un film MKV, d'un film MP4 et d'un épisode HLS à la position enregistrée sur les 4 plateformes (`Media(start:)` de media_kit), contre un vrai compte Xtream.
- US08 : barre de progression sur les affiches de la grille Séries (MO-08) ; la maquette ne dit pas ce qu'elle mesure (épisodes vus, ou épisode en cours).
- US08 : une série dont le dernier épisode regardé est fini ne propose pas l'épisode suivant dans « Reprendre » (seuls les contenus entamés y sont, comme le dit le critère) ; à proposer si la rangée doit servir de « À suivre ».
- Reprise sur TV (jalon 4) : TV-09 (fiche film, boutons Reprendre et Depuis le début) et rangée « Reprendre » de TV-04, tailles `.v-tv` de `VMediaCard` (420 px, déjà dans `FormFactor.mediaCardWidth`).
