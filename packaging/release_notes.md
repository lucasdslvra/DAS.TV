> **DAStv ne fournit aucun contenu.** Ajoutez votre propre playlist M3U ou votre compte Xtream. · *DAStv provides no content: bring your own M3U playlist or Xtream account.*

Nouveau dans la v2.0.3 : quand un épisode est terminé, la rangée « Reprendre » propose le suivant, y compris celui de la saison d'après. Sur Android TV et Fire TV, la carte « Épisode suivant » est plus grande et s'utilise à la télécommande, et plusieurs textes trop petits sont agrandis. · *New in v2.0.3: when you finish an episode, the “Continue watching” row offers the next one, including the first of the next season. On Android TV and Fire TV, the “Next episode” card is larger and works with the remote, and several texts that were too small are now bigger.*

Nouveau dans la v2.0.2 : sous Linux, l'archive contient un script d'installation. `./install.sh` installe l'app ou la met à jour, sans sudo, et crée le raccourci avec le logo dans le menu des applications ; `./install.sh --uninstall` la retire. Rien ne change sur les autres plateformes. · *New in v2.0.2: on Linux, the archive includes an install script. `./install.sh` installs or updates the app, without sudo, and adds a shortcut with the logo to the applications menu; `./install.sh --uninstall` removes it. Nothing changes on other platforms.*

Nouveau dans la v2.0.1 : sur Fire TV Stick à 1 Go (HD, Lite), le guide des programmes s'importe bien plus vite, l'interface et le direct sont plus fluides (effets visuels et mémoire allégés), et la bannière s'affiche dans le lanceur. · *New in v2.0.1: on 1 GB Fire TV Sticks (HD, Lite), the program guide imports much faster, the interface and live TV are smoother (lighter visual effects and memory use), and the banner shows in the launcher.*

Nouveau dans la v2.0 : version Android TV et Fire TV (télécommande, clavier à l'écran), ajout d'une source depuis le téléphone par QR code, vignette flottante sur Android, Direct en catégories sur ordinateur, films et séries ajoutés récemment sur l'Accueil. · *New in v2.0: Android TV and Fire TV version (remote control, on-screen keyboard), add a source from your phone with a QR code, picture-in-picture on Android, Live TV by category on desktop, recently added movies and series on Home.*

| Plateforme | Fichier | Installation |
| --- | --- | --- |
| Android 7+ | `dastv-@VERSION@-android-arm64-v8a.apk` (la plupart des téléphones), `-armeabi-v7a` (anciens), `-x86_64` (émulateurs, Chromebook) | Autoriser l'installation depuis cette source. [Obtainium](https://github.com/ImranR98/Obtainium) peut suivre les nouvelles versions. |
| Android TV, Fire TV | Les mêmes APK : `-armeabi-v7a` (la plupart des Fire TV Stick), `-arm64-v8a` (box Android TV récentes) | `adb install` ou une app de téléchargement de la TV, après avoir autorisé les sources inconnues. Sur Fire TV, l'app se trouve dans la bibliothèque d'applis : bouton Menu, puis « Déplacer » pour l'épingler sur l'accueil. |
| Windows 10+ | `dastv-@VERSION@-windows-x64-setup.exe` ou `dastv-@VERSION@-windows-x64.zip` (portable) | Sans signature : SmartScreen avertit, « Informations complémentaires » puis « Exécuter quand même ». |
| Linux | `dastv-@VERSION@-linux-x86_64.tar.gz` | Extraire l'archive, puis lancer `./install.sh` dans son dossier, sans sudo : il installe l'app, ou la met à jour, et crée le raccourci. Utilise la libmpv 2 du système : voir `README.txt` dans l'archive. |
| iOS | `dastv-@VERSION@-ios-unsigned.ipa` | Non signée : à installer avec AltStore, SideStore ou Sideloadly. |

Vérifier un fichier : `sha256sum -c SHA256SUMS.txt --ignore-missing`.

Licence MIT. Mentions des bibliothèques tierces (libmpv, FFmpeg…) : `THIRD_PARTY_NOTICES.txt`.
