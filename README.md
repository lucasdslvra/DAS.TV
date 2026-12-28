# DAStv

Lecteur IPTV gratuit et open source pour Android, Android TV, Fire TV, iOS, Windows et Linux. Vous y ajoutez votre propre playlist M3U ou votre compte Xtream Codes et vous regardez vos chaînes, vos films et vos séries.

> **Cette application ne fournit aucun contenu.** Elle ne contient, ne vend et ne suggère aucune playlist, chaîne ou URL de fournisseur. Vous n'y lisez que les sources que vous ajoutez vous-même, et vous êtes responsable de leur légalité.

## État du projet

La v2.0.3 est publiée sur la page [Releases](https://github.com/lucasdslvra/DAS.TV/releases) pour Android (téléphones, tablettes, Android TV et Fire TV), iOS, Windows et Linux.

Ce que fait la v2.0 :

- **Ajouter une playlist M3U** par URL ou depuis un fichier, avec un rapport d'import. Une playlist de 10 000 entrées s'importe en quelques secondes sans figer l'interface.
- **Se connecter à un compte Xtream Codes** (serveur, identifiant, mot de passe), avec la date d'expiration et le nombre de connexions du compte.
- **Gérer plusieurs sources** : les activer ou les désactiver, les modifier, les rafraîchir (automatiquement au lancement après 24 h) ou les supprimer.
- **Parcourir les chaînes** par groupe, avec les logos. Sur ordinateur et sur TV, Direct présente d'abord les catégories, puis les chaînes de la catégorie choisie.
- **Rechercher une chaîne** dans toutes les sources, sans tenir compte des accents ni des majuscules.
- **Ajouter des chaînes aux favoris** et les retrouver dans un onglet dédié.
- **Regarder une chaîne** en plein écran, avec reconnexion automatique, zapping, choix des pistes audio et des sous-titres.
- **Vignette sur Android** : quitter l'app pendant la lecture d'une chaîne ou d'un film réduit la vidéo dans une petite fenêtre flottante (Android 8 et plus, téléphones et tablettes).
- **Guide des programmes** : programme en cours et à suivre sur les chaînes, l'accueil et le lecteur, grille du guide, programmes dans la recherche. Le guide vient de la source (Xtream, `url-tvg` de la playlist), d'une adresse ou d'un fichier XMLTV de l'appareil. Un guide par défaut, public, peut aussi être activé : il complète les chaînes sans guide et se met à jour une fois par jour.
- **Films** : catalogue de la playlist ou du compte Xtream, par catégorie, genre et année, « Ajoutés récemment » et favoris ; fiche avec synopsis, casting, bande-annonce et films de la même catégorie.
- **Séries** : saisons et épisodes dans l'ordre, épisodes vus signalés, épisode suivant lancé automatiquement à la fin (désactivable).
- **Reprendre la lecture** : un film ou un épisode entamé reprend là où vous vous êtes arrêté, ou depuis le début ; la rangée « Reprendre » liste ce que vous regardiez.
- **Accueil** : contenus à reprendre, dernière chaîne regardée, favoris, chaînes récemment regardées, films et séries ajoutés récemment.
- **Réglages** : thème, langue, mémoire tampon, langue audio préférée, épisode suivant automatique, préfixes des groupes films et séries, User-Agent et Referer par défaut, cache des images et sa limite, rapports de plantage gardés sur l'appareil.
- **Android TV et Fire TV** : interface pensée pour la télécommande (croix, OK, Retour, touches lecture, avance et retour rapides), app visible dans le lanceur de la TV, clavier à l'écran. Sur les clés à 1 Go de mémoire (Fire TV Stick HD et Lite), l'app allège ses effets visuels et sa mémoire pour rester fluide.
- **Ajouter une source depuis son téléphone** : la TV affiche un QR code ; on remplit le formulaire sur le téléphone, sur le même réseau Wi-Fi, et la source arrive sur la TV.
- **Mises à jour** : l'app signale une nouvelle version publiée sur GitHub.
- Thème « Verre » sombre et clair, en français et en anglais.

Feuille de route :

| Version | Contenu |
| --- | --- |
| v1.0 (MVP), publiée | Plusieurs sources (activation, rafraîchissement, suppression), écran de bienvenue, recherche globale, réglages, publication sur GitHub Releases |
| v1.1, publiée | Guide des programmes (EPG), connexion Xtream Codes |
| v1.2, publiée | Films et séries, reprise de la lecture |
| v2.0, publiée | Android TV / Fire TV : navigation à la télécommande, ajout d'une source depuis le téléphone par QR code |
| v2.0.1, publiée | Fire TV Stick à 1 Go : guide importé bien plus vite, interface et direct plus fluides, bannière du lanceur |
| v2.0.2, publiée | Linux : script d'installation dans l'archive, avec raccourci et logo dans le menu des applications |
| v2.0.3, publiée | Séries : l'épisode suivant proposé dans « Reprendre » ; TV : carte « Épisode suivant » et textes plus lisibles |
| v2.1 | Démarrage sur la dernière chaîne (TV) |

L'avancement détaillé est suivi dans [docs/PROGRESS.md](docs/PROGRESS.md).

## Vie privée

- Aucun compte, aucun serveur DAStv, aucune télémétrie.
- L'application ne contacte que votre fournisseur et GitHub (Releases et Pages). Pour signaler une nouvelle version, elle interroge GitHub au plus une fois par jour, sans aucune donnée vous concernant.
- Seule exception, le guide par défaut : il n'est téléchargé que si vous l'activez, depuis l'adresse affichée dans Réglages (epgshare01 par défaut, modifiable). Chaque mise à jour, une fois par jour au plus, transmet l'adresse IP de l'appareil à ce site. Sur téléphone, il attend le Wi-Fi, sauf si vous autorisez les données mobiles.
- Vos données restent sur votre appareil, dans une base SQLite locale.
- Les identifiants Xtream sont rangés dans le coffre sécurisé du système (Keystore, Keychain, Credential Manager, libsecret), jamais dans la base ni dans les journaux.
- Les URL de flux contiennent souvent vos identifiants : DAStv ne les écrit jamais en entier dans ses journaux ni dans ses messages d'erreur.

## Installation

Les binaires sont publiés sur la page [Releases](https://github.com/lucasdslvra/DAS.TV/releases) à chaque version. C'est le seul canal de distribution : rien sur Google Play, l'App Store, F-Droid ni Flathub.

| Plateforme | Format |
| --- | --- |
| Android 7+ | APK par architecture (`arm64-v8a` pour la plupart des téléphones), à installer en autorisant les sources inconnues ; [Obtainium](https://github.com/ImranR98/Obtainium) peut suivre les nouvelles versions |
| Android TV, Fire TV | Les mêmes APK : `armeabi-v7a` pour la plupart des Fire TV Stick, `arm64-v8a` pour les box Android TV récentes. À installer par `adb install` ou avec une app de téléchargement de la TV, après avoir autorisé les sources inconnues. Sur Fire TV, une app installée ainsi n'apparaît que dans la bibliothèque d'applis : la sélectionner, bouton Menu, puis « Déplacer » pour la mettre sur l'accueil |
| Windows 10+ | Installeur (sans droits administrateur) et ZIP portable, non signés : SmartScreen avertit au premier lancement |
| Linux | tar.gz, qui utilise la libmpv 2 du système (Ubuntu 24.04+, Debian 13+, Fedora) ; une AppImage sans dépendance, pour Ubuntu 22.04 et les autres distributions, viendra plus tard. Depuis la v2.0.2, l'archive contient `install.sh` : lancé sans sudo, il installe l'app dans `~/.local/opt/dastv`, ou la met à jour, et crée le raccourci du menu ; `./install.sh --uninstall` la retire |
| iOS | IPA non signée, à installer avec AltStore, SideStore ou Sideloadly (un guide pas à pas viendra plus tard) |

Chaque release publie `SHA256SUMS.txt` : `sha256sum -c SHA256SUMS.txt --ignore-missing` vérifie les fichiers téléchargés.

## Compiler depuis les sources

Prérequis : [Flutter](https://docs.flutter.dev/get-started/install) 3.50 (stable) et les outils de la plateforme visée (Android SDK, Xcode, Visual Studio ou la chaîne de compilation Linux).

Sous Linux, il faut aussi les bibliothèques de développement de libmpv et libsecret :

```bash
# Fedora
sudo dnf install mpv-devel libsecret-devel
# Ubuntu / Debian
sudo apt install libmpv-dev libsecret-1-dev
```

Puis :

```bash
git clone https://github.com/lucasdslvra/DAS.TV.git
cd DAS.TV
flutter pub get
flutter run -d linux        # ou windows, ou un appareil Android ou iOS
```

Sur Fedora, le paquet `ffmpeg-free` ne décode pas le HEVC. Pour lire ces flux, remplacez-le par FFmpeg complet (dépôt RPM Fusion) : `sudo dnf swap ffmpeg-free ffmpeg --allowerasing`.

Vérifications lancées par la CI à chaque push :

```bash
dart run tool/gen_tokens.dart --check                       # tokens du thème à jour
dart run build_runner build --delete-conflicting-outputs    # code drift
dart format --set-exit-if-changed .
flutter analyze
flutter test
```

## Technique

- **Flutter / Dart**, une seule base de code pour les quatre plateformes, sans backend.
- **Lecture** : [media_kit](https://github.com/media-kit/media-kit) (libmpv). Une copie corrigée de `media_kit_video` est embarquée pour Linux en attendant la correction amont ([third_party/README.md](third_party/README.md)).
- **Données** : drift (SQLite embarquée), flutter_secure_storage pour les secrets.
- **État et navigation** : Riverpod, go_router.
- **Réseau** : dio, avec User-Agent et Referer par source.
- **Design** : thème « Verre » maison, police Inter embarquée, focus visible partout pour préparer la navigation à la télécommande.

Les playlists volumineuses sont analysées dans un isolate et enregistrées par lots, pour garder l'interface fluide.

## Documentation

| Quoi | Où |
| --- | --- |
| Spécification technico-fonctionnelle | [docs/spec/](docs/spec/spec-technico-fonctionnelle.md) |
| User stories et critères d'acceptation | [docs/us/](docs/us/) |
| Avancement et écarts avec la spec | [docs/PROGRESS.md](docs/PROGRESS.md) |
| Décisions d'architecture (ADR) | [docs/adr/](docs/adr/) |
| Charte graphique, tokens, composants, maquettes | [docs/design/](docs/design/README.md) |

## Licence

Le code de DAStv est sous [licence MIT](LICENSE).

DAStv s'appuie sur libmpv et FFmpeg. Les binaires embarqués sur Android, iOS et Windows sont sous LGPL (mpv : LGPL-2.1, FFmpeg : LGPL-3.0) et restent des bibliothèques séparées, remplaçables. Sous Linux, le tar.gz utilise la libmpv du système. L'AppImage prévue embarquera la libmpv et le FFmpeg d'Ubuntu, compilés en GPL : ils y seront sous GPL-2.0, avec leurs sources jointes à la release. Le code de DAStv reste sous MIT. Le détail est dans l'[ADR 0010](docs/adr/0010-licence-du-projet.md) et l'[ADR 0022](docs/adr/0022-publication-des-releases.md).

Chaque release joint `THIRD_PARTY_NOTICES.txt` : textes des licences tierces et liens vers les sources exactes des binaires libmpv.

La police [Inter](https://rsms.me/inter/) est distribuée sous licence SIL Open Font License ([assets/fonts/OFL.txt](assets/fonts/OFL.txt)).
