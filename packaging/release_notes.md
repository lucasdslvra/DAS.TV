> **dastv ne fournit aucun contenu.** Ajoutez votre propre playlist M3U. · *dastv provides no content: bring your own M3U playlist.*

| Plateforme | Fichier | Installation |
| --- | --- | --- |
| Android 7+ | `dastv-@VERSION@-android-arm64-v8a.apk` (la plupart des téléphones), `-armeabi-v7a` (anciens), `-x86_64` (émulateurs, Chromebook) | Autoriser l'installation depuis cette source. [Obtainium](https://github.com/ImranR98/Obtainium) peut suivre les nouvelles versions. |
| Windows 10+ | `dastv-@VERSION@-windows-x64-setup.exe` ou `dastv-@VERSION@-windows-x64.zip` (portable) | Sans signature : SmartScreen avertit, « Informations complémentaires » puis « Exécuter quand même ». |
| Linux | `dastv-@VERSION@-linux-x86_64.AppImage` (Ubuntu 22.04+, toute distribution récente) | `chmod +x` puis lancer. |
| Linux | `dastv-@VERSION@-linux-x86_64.tar.gz` | Utilise la libmpv 2 du système : voir `README.txt` dans l'archive. |
| iOS | `dastv-@VERSION@-ios-unsigned.ipa` | Non signée : à installer avec AltStore, SideStore ou Sideloadly. |

Vérifier un fichier : `sha256sum -c SHA256SUMS.txt --ignore-missing`.

Licence MIT. Mentions des bibliothèques tierces (libmpv, FFmpeg…) : `THIRD_PARTY_NOTICES.txt`. L'AppImage embarque la libmpv d'Ubuntu, sous GPL-2.0 : ses sources sont dans `dastv-@VERSION@-linux-sources.tar.gz`.
