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
| [T04](us/T04-socle-donnees.md) | Socle données : `AppDatabase` drift et migrations, coffre sécurisé, client dio avec en-têtes par source, masquage des secrets dans les logs | En revue | `feat/t04-socle-donnees` (non poussée) | Inclut la table `settings` ; ADR 0009 ; reste le coffre sur les 4 plateformes (tableau ci-dessous) |
| [T06](us/T06-licence-libmpv.md) | Vérifier la licence des binaires libmpv, choisir la licence du projet | En revue | `feat/t06-licence-libmpv` (non poussée) | Binaires LGPL sur Android, iOS, Windows (FFmpeg LGPL v3+) ; libmpv système GPL sur Linux ; projet sous MIT ; ADR 0010 |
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

Porte : US1 à US3 validées, v1.0 publiée sur GitHub Releases. Écart validé : la porte inclut aussi US11, US13 à US16 et T05.

| ID | Titre | Statut | Branche / PR | Notes |
| --- | --- | --- | --- | --- |
| [US01](us/US01-ajouter-playlist-m3u.md) | Ajouter une playlist M3U | À faire | | Films et séries masqués jusqu'à la v1.2 |
| [US13](us/US13-premier-lancement.md) | Découvrir l'app au premier lancement | À faire | | US ajoutée |
| [US14](us/US14-accueil.md) | Accueil et navigation principale | À faire | | US ajoutée ; pose le shell de navigation |
| [US02](us/US02-regarder-une-chaine.md) | Regarder une chaîne | À faire | | Écrit l'historique |
| [US03](us/US03-retrouver-mes-chaines.md) | Retrouver mes chaînes (recherche, favoris) | À faire | | |
| [US16](us/US16-recherche-globale.md) | Recherche globale | À faire | | US ajoutée ; chaînes seulement au MVP |
| [US11](us/US11-gerer-mes-sources.md) | Gérer mes sources (plusieurs sources, activation, rafraîchissement, suppression) | À faire | | US ajoutée |
| [US15](us/US15-reglages.md) | Régler l'application | À faire | | US ajoutée |
| [US12](us/US12-chaines-recentes.md) | Revoir mes chaînes récentes (affichage de l'historique) | À valider | | Emplacement de l'affichage à décider |
| [US17](us/US17-mise-a-jour-application.md) | Être prévenu d'une nouvelle version | À valider | | Version à décider |
| [T05](us/T05-release-github.md) | Publier les releases GitHub (`release.yml`, 4 plateformes) | À faire | | Nécessaire à la porte |

## Jalon 2 — v1.1 : EPG et Xtream

Porte : US4 et US5 validées, guide affiché en moins de 1 s.

| ID | Titre | Statut | Branche / PR | Notes |
| --- | --- | --- | --- | --- |
| [US04](us/US04-voir-le-programme.md) | Voir le programme | À faire | | Dépend du repo `epg-pipeline` |
| [US05](us/US05-se-connecter-en-xtream.md) | Se connecter en Xtream | À faire | | |

## Jalon 3 — v1.2 : films et séries

Porte : US6 à US8 validées, v1.2 publiée.

| ID | Titre | Statut | Branche / PR | Notes |
| --- | --- | --- | --- | --- |
| [US06](us/US06-parcourir-et-lancer-un-film.md) | Parcourir et lancer un film | À faire | | |
| [US07](us/US07-regarder-une-serie.md) | Regarder une série épisode par épisode | À faire | | |
| [US08](us/US08-reprendre-la-lecture.md) | Reprendre là où je me suis arrêté | À faire | | |

## Jalon 4 — Version TV (v2)

| ID | Titre | Statut | Branche / PR | Notes |
| --- | --- | --- | --- | --- |
| [US09](us/US09-ajouter-source-depuis-telephone.md) | Ajouter une source depuis mon téléphone (QR code) | À faire | | Jumelage aussi sur l'écran Bienvenue, code à 6 chiffres |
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
| Jumelage TV | RG12 : seulement sur « Ajouter une source » | Aussi sur l'écran Bienvenue ; code à 6 chiffres pour la saisie de secours | US09 |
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
| Sauvegarde Android | — | Désactivée (`allowBackup="false"`, règles d'extraction) : la base contient les URL M3U avec identifiants | ADR 0009, T04 |

## À traiter

Ce qui a été repéré pendant une US mais sort de son périmètre, et ce que la spec prévoit hors MVP sans US.

- Pipeline EPG (repo `epg-pipeline`, GitHub Actions + Pages) : P1 v1.1, aucune US ni tâche ; prérequis de US04.
- Catch-up / replay : P1 v1.2, aucune US.
- Navigation télécommande sur l'ensemble des écrans TV : jalon 4, à découper au début du jalon (seuls US09 et US10 existent).
- Guide d'installation iOS dans le README et source AltStore : jalon 3.
- Mention « Cette application ne fournit aucun contenu. » dans le README du repo.
- README : section Licence (MIT, avec renvoi aux licences LGPL de libmpv et FFmpeg, ADR 0010) ; le README est encore celui de `flutter create`.
- Picture-in-picture et synchronisation multi-appareils : P2, plus tard.
- Styles TV des widgets (jalon 4) : tailles `.v-tv` (bouton 68 px, bouton icône 68 px, pilule 24 px…), passage en blanc inversé au focus, voile blanc à 20 % sur l'onglet courant non focalisé. T02 ne pose que le socle `VFocusable` (focus toujours visible, ×1.08).
- Détection Android TV / Fire TV pour `FormFactor.tv` (jalon 4) ; aujourd'hui injecté par `VerreLayout`.
- Coût de `BackdropFilter` (verre) sur Android milieu de gamme : à mesurer quand les premiers écrans existeront (ADR 0006).
- Questions ouvertes de la spec : IPA iOS dès la v1.0 ? sources EPG publiques et droits de redistribution ? `channelFilter` du pipeline ? version minimale d'Android pour media_kit (T03 : media_kit demande l'API 16, l'app garde le minSdk 24 de Flutter, Android 7) ?
- Test d'intégration de lecture sur émulateur Android en CI : aujourd'hui lancé à la main (T03), à automatiser si le coût du job reste raisonnable.
- RG16 (jalon 4) : démarrage en 10 s sans boucle de reconnexion, à régler dans `EnginePlayerService` (ADR 0008).
- Messages d'erreur du lecteur au design Verre et choix des pistes dans l'interface : US02 (T03 ne pose que `PlayerFailureKind` et les pistes dans `PlayerService`).
- iOS : exclure `dastv.sqlite` des sauvegardes iCloud (`NSURLIsExcludedFromBackupKey`, code natif) ; aujourd'hui la base, avec les URL M3U, suit la sauvegarde de l'appareil (ADR 0009).
- US01, US05 et suivantes : ne jamais afficher `error.toString()` à l'utilisateur (une `SqliteException` recopie les URL de la requête) ; message traduit selon le type d'erreur, détail dans `AppLog` seulement.
- US05 : sources Xtream sans identifiants après restauration iOS ou changement d'appareil (trousseau `this_device`) : redemander les identifiants.
- US15 : brancher `defaultHeadersProvider` (`core/network/network_provider.dart`) sur les réglages `user_agent` et `referer` ; brancher les rapports de plantage (ADR 0005) sur `AppLog`.
- Triggers FTS5 pendant l'import : gardés (T07, environ 0,2 s d'insertion pour 10 000 chaînes sur PC) ; à revoir seulement si la mesure sur l'appareil de référence dépasse le budget (désactiver puis `rebuild`).
- US01 : viser 60 i/s strict pendant l'import (T07 : 51 i/s sur Galaxy S8+). Sortir tout l'import de l'isolate principal : parsing et insertion dans l'isolate de la base (`computeWithDatabase` de drift), playlist transmise en octets par `TransferableTypedData` (sans copie) ; puis refaire la mesure avec la vraie barre de progression.
- US01 : une même URL deux fois dans une playlist viole la clé (source, URL) et fait échouer tout l'import (T07) : dédoublonner au parsing (première occurrence gardée, doublons comptés dans le rapport).
- US01 : compléter `parseM3u` (guillemets manquants, `url-tvg` / `x-tvg-url`, entrées sans URL comptées, classement RG7) et décider du nom d'une entrée sans titre ni `tvg-name` (aujourd'hui vide, jamais l'URL).
- US15 : l'écran Licences (`showLicensePage`) ne voit que les paquets Dart ; enregistrer dans `LicenseRegistry` les textes LGPL-2.1 de mpv, LGPL-3.0 de FFmpeg et ceux des dépendances natives (libass, freetype, fribidi, harfbuzz, libpng, uchardet, mbedtls, dav1d, libxml2) (ADR 0010).
- T05 : joindre à chaque release un fichier de mentions tierces (textes LGPL, liens vers les sources exactes des binaires libmpv : `libmpv-android-video-build` v1.1.7, `libmpv-darwin-build` v0.6.0, `libmpv-win32-video-build` 2023-09-24). Si l'AppImage embarque la libmpv d'Ubuntu (GPL), y joindre le texte GPL-2.0 et le lien vers ses sources, ou compiler une libmpv avec `-Dgpl=false` (ADR 0010).
- Montée de version de `media_kit_libs_*` : refaire le relevé de licence sur les nouveaux binaires avant de fusionner (commande dans l'ADR 0010) ; à automatiser en CI si le coût reste faible.
