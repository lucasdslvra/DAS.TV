> **DAStv ne fournit aucun contenu.** Ajoutez votre propre playlist M3U ou votre compte Xtream. · *DAStv provides no content: bring your own M3U playlist or Xtream account.*

Nouveau dans la v1.2 : films, séries (épisode suivant automatique) et reprise de la lecture. · *New in v1.2: movies, series (autoplay next episode) and resume playback.*

| Plateforme | Fichier | Installation |
| --- | --- | --- |
| Android 7+ | `dastv-@VERSION@-android-arm64-v8a.apk` (la plupart des téléphones), `-armeabi-v7a` (anciens), `-x86_64` (émulateurs, Chromebook) | Autoriser l'installation depuis cette source. [Obtainium](https://github.com/ImranR98/Obtainium) peut suivre les nouvelles versions. |
| Windows 10+ | `dastv-@VERSION@-windows-x64-setup.exe` ou `dastv-@VERSION@-windows-x64.zip` (portable) | Sans signature : SmartScreen avertit, « Informations complémentaires » puis « Exécuter quand même ». |
| Linux | `dastv-@VERSION@-linux-x86_64.tar.gz` | Utilise la libmpv 2 du système : voir `README.txt` dans l'archive. |
| iOS | `dastv-@VERSION@-ios-unsigned.ipa` | Non signée : à installer avec AltStore, SideStore ou Sideloadly. |

Vérifier un fichier : `sha256sum -c SHA256SUMS.txt --ignore-missing`.

Licence MIT. Mentions des bibliothèques tierces (libmpv, FFmpeg…) : `THIRD_PARTY_NOTICES.txt`.
