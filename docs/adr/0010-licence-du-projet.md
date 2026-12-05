# 0010 — Licence du projet et licence de libmpv

**Statut** : accepté (05/12/2026)

**Contexte** : la spec (§ Licences) laisse ouverte la licence du projet : GPL-3.0 pour rester simple vis-à-vis de libmpv, ou MIT si les binaires libmpv fournis par media_kit sont en LGPL. Les paquets `media_kit_libs_*` sont sous MIT mais ne disent rien des binaires qu'ils téléchargent au build. Ces binaires viennent de trois dépôts `media-kit/*` dont seule la branche `main` est lisible, pas les versions figées. On a donc vérifié les binaires eux-mêmes : mpv et FFmpeg inscrivent en clair leurs options de compilation et leur licence.

**Vérification** (05/12/2026, `media_kit_libs_video` 1.0.7)

| Plateforme | Binaire et version épinglée par le paquet | Empreinte | Relevé dans le binaire | Licence |
| --- | --- | --- | --- | --- |
| Android | `media_kit_libs_android_video` 1.3.8 → `libmpv-android-video-build` v1.1.7, `default-{arm64-v8a,armeabi-v7a,x86,x86_64}.jar` (`libmpv.so`, FFmpeg n6.0 lié en statique) | sha256 `4363dfa5…6b09df9` (arm64-v8a) | mpv : `-Dgpl=false` ; FFmpeg : « libavcodec license: LGPL version 3 or later » (idem libavformat, libavfilter, libavutil, libswresample, libswscale) | LGPL |
| iOS | `media_kit_libs_ios_video` 1.1.4 → `libmpv-darwin-build` v0.6.0, `libmpv-xcframeworks_v0.6.0_ios-universal-video-default.tar.gz` (frameworks dynamiques séparés : Mpv, Avcodec, Avformat…) | sha256 `a95bc185…2e28d36ae`, conforme au `Makefile` du paquet | mpv 0.36.0 : `-Dgpl=false` ; FFmpeg 6.0 : `--enable-version3`, ni `--enable-gpl` ni `--enable-nonfree`, « LGPL version 3 or later » | LGPL |
| Windows | `media_kit_libs_windows_video` 1.0.11 → `libmpv-win32-video-build` 2023-09-24, `mpv-dev-x86_64-20230924-git-652a1dd.7z` (`libmpv-2.dll`, FFmpeg n6.0 lié en statique) | md5 `a832ef24…b9d04cd8`, conforme au `CMakeLists.txt` du paquet | mpv v0.36.0-403-g652a1dd907 : `-Dgpl=false` ; FFmpeg : `--disable-gpl --disable-nonfree --enable-version3`, aucune bibliothèque GPL (ni libx264 ni libx265), « LGPL version 3 or later » | LGPL |
| Linux | `media_kit_libs_linux` 1.2.1 ne livre rien : il compile contre la libmpv du système (`libmpv-dev` sur Ubuntu, `mpv-devel` sur Fedora) | — | Fedora 43, `mpv-libs` 0.40.0 : pas de `-Dgpl=false` dans la configuration, donc mpv compilé avec ses options GPL ; paquet annoncé « GPL-2.0-or-later AND LGPL-2.1-or-later ». Debian et Ubuntu gardent aussi l'option par défaut | GPL (v2 ou ultérieure) |

Dépendances embarquées par les variantes « default » (README de `libmpv-darwin-build` et `buildscripts/include/depinfo.sh` d'Android) : libass (ISC), freetype (FreeType), fribidi (LGPL-2.1), harfbuzz (MIT), libpng (zlib), uchardet (MPL-1.1 / GPL-2 / LGPL-2.1), mbedtls (Apache-2.0), dav1d (BSD-2), libxml2 (MIT). mbedtls sous Apache-2.0 explique `--enable-version3` : FFmpeg passe en LGPL v3, compatible avec Apache-2.0.

Sources consultées :

- binaires : jars Android du dossier `build/media_kit_libs_android_video/v1.1.7/` ; archives iOS et Windows téléchargées depuis les GitHub Releases ci-dessous, empreintes vérifiées ; `/usr/lib64/libmpv.so.2` (Fedora 43) ;
- paquets du pub cache : `media_kit_libs_android_video-1.3.8/android/build.gradle`, `media_kit_libs_ios_video-1.1.4/ios/Makefile`, `media_kit_libs_windows_video-1.0.11/windows/CMakeLists.txt`, `media_kit_libs_linux-1.2.1/linux/CMakeLists.txt` ;
- https://github.com/media-kit/libmpv-android-video-build : `LICENSE`, `buildscripts/flavors/default.sh` (`--disable-gpl`, `--enable-version3`), `buildscripts/scripts/mpv.sh` (`-Dgpl=false`), `buildscripts/include/depinfo.sh`, release v1.1.7 ;
- https://github.com/media-kit/libmpv-darwin-build : `README.md` (tableau « Default, Full flavors »), `LICENSE.txt`, `nix/packages/mk-pkg-mpv/default.nix`, `nix/packages/mk-pkg-ffmpeg/meson.build`, release v0.6.0 ;
- https://github.com/media-kit/libmpv-win32-video-build (archivé depuis le 09/10/2024) : `packages/mpv.cmake`, `packages/ffmpeg.cmake`, `.github/workflows/mpv_gcc.yml`, release 2023-09-24.

Le README de `libmpv-darwin-build` annonce FFmpeg en « LGPL-2.1 » : c'est inexact, `--enable-version3` le fait passer en LGPL v3 ou ultérieure, comme l'indique le binaire. Les fichiers `LICENSE` des dépôts de build (MIT pour les variantes default et full, GPL-3.0 pour encoders-gpl) couvrent les scripts de build, pas les bibliothèques compilées.

**Décision**

- Le projet est sous **licence MIT** (`LICENSE`, © 2026 Lucas Da Silveira). La condition de la spec est remplie : les trois binaires que l'app embarque sont en LGPL.
- MIT est compatible avec la LGPL et avec la GPL : le code de dastv reste sous MIT même si un paquet Linux embarque une libmpv GPL. Ce paquet doit alors respecter la GPL pour la partie libmpv.

**Conséquences**

- **libmpv doit rester remplaçable** : `libmpv.so` séparé dans l'APK, frameworks dynamiques sur iOS, `libmpv-2.dll` à côté de l'exécutable sur Windows, libmpv du système sur Linux. Ne jamais lier libmpv ou FFmpeg en statique dans l'exécutable de l'app. Le code de dastv est public : qui veut relier l'app à une autre libmpv peut la recompiler.
- **Mentions à livrer** : chaque release porte les textes LGPL-2.1 (mpv) et LGPL-3.0 (FFmpeg), les mentions des dépendances et les liens vers les sources exactes des binaires (dépôts et versions ci-dessus). L'écran Licences de l'app doit les afficher : `showLicensePage` ne voit que les paquets Dart, il faut enregistrer ces textes dans `LicenseRegistry` (US15). Le fichier de mentions des releases relève de T05.
- **Linux** : un tar.gz qui demande la libmpv du système n'embarque rien. Une AppImage (T05) ou un Flatpak qui embarque la libmpv d'Ubuntu embarque une bibliothèque GPL : y joindre le texte GPL-2.0 et le lien vers les sources de mpv et FFmpeg de la version embarquée, ou compiler une libmpv avec `-Dgpl=false`.
- **Montée de version** de `media_kit_libs_*` : refaire ce relevé sur les nouveaux binaires (`strings <binaire> | grep -E "license: |Configuration: |--(en|dis)able-(gpl|nonfree|version3)"`) avant de fusionner. Une variante `encoders-gpl` ou un `--enable-gpl` imposerait de revoir cet ADR.
- **App Store** : hors périmètre (distribution par GitHub Releases seulement). La LGPL v3 de FFmpeg exige que l'utilisateur puisse installer une version modifiée : c'est le cas avec une IPA re-signée par l'utilisateur, pas forcément avec l'App Store.
