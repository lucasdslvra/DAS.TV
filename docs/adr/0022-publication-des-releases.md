# 0022 — Publication des releases GitHub

**Statut** : accepté (06/12/2026). AppImage mise de côté le même jour : la v1.0 sort avec le tar.gz seul sous Linux ; le job est dans `.github/workflows/appimage.yml`, lancé à la main, jusqu'à sa remise dans `release.yml`. Le reste de la décision sur l'AppImage tient.

**Contexte** : la spec (§ Qualité, CI/CD et distribution) demande qu'un tag `v*` publie les binaires des 4 plateformes sur GitHub Releases, seul canal de distribution. Trois points restaient à trancher : la signature Android, le contenu des paquets Linux, et ce qu'impose la licence de la libmpv embarquée dans l'AppImage (ADR 0010).

**Décision**

- **Workflow** `.github/workflows/release.yml` :
  - un tag `v*` lance les jobs ;
  - un lancement manuel (`workflow_dispatch`) construit tout sans publier, pour essayer ;
  - un job `check` refuse un tag qui ne porte pas la version de `pubspec.yaml`, suffixe de prerelease mis à part. US17 compare la version de l'app au dernier tag ;
  - la publication passe par `gh release create`, préinstallé sur les runners : pas d'action tierce avec le jeton du dépôt. Seul ce job a `contents: write` ;
  - prerelease si le tag contient `-`.
- **Android** :
  - Gradle lit la clé dans `DASTV_KEYSTORE_PATH`, `DASTV_KEYSTORE_PASSWORD`, `DASTV_KEY_ALIAS` et `DASTV_KEY_PASSWORD`, ou dans `android/key.properties` en local ;
  - sans clé, la release est signée avec la clé debug, pour que `flutter run --release` marche ;
  - le workflow refuse ce cas : `apksigner` et `keytool` ne doivent pas trouver `CN=Android Debug` ;
  - les secrets ne vont qu'au job android, le keystore est décodé dans `$RUNNER_TEMP` et supprimé à la fin du job.
  - Java 21 : le lint des builds release (`lintVitalAnalyzeRelease`) appelle des API absentes de Java 17 (`List.removeLast`). `ci.yml` garde Java 17 : il ne construit qu'en debug, sans ce lint.
- **Windows** :
  - installeur Inno Setup, par utilisateur sans droits administrateur, avec un `AppId` fixe ;
  - ZIP portable ;
  - le runtime Visual C++ (`msvcp140`, `vcruntime140`, `vcruntime140_1`) est copié à côté de l'exe depuis le dossier redistribuable de Visual Studio. Sans lui, l'app ne démarre pas sur un Windows neuf.
- **Linux, deux jobs** : le greffon `media_kit_video` est lié à la libmpv présente au build. Ubuntu 22.04 fournit `libmpv.so.1` ; Ubuntu 24.04, Debian 13 et Fedora fournissent `libmpv.so.2`. Un seul build ne sert donc pas toutes les distributions.
  - **AppImage**, construite dans un conteneur `ubuntu:22.04` propre : elle tourne partout où la glibc est au moins celle de la 22.04 (exigence « Ubuntu 22.04+ » de la spec). Pas directement sur le runner `ubuntu-22.04` : il a des dépôts tiers (PPA), dont les bibliothèques finiraient dans l'AppImage sans sources disponibles. Le premier essai du tag `v1.0.0-rc1` a échoué ainsi : 404 en cherchant des sources sur Launchpad.
  - **tar.gz**, construit sur Ubuntu 24.04 : il utilise la `libmpv.so.2` du système et n'embarque rien. Depuis le 23/12/2026, il contient aussi `install.sh`, le logo et `dastv.desktop` : le script copie l'app dans `~/.local/opt/dastv`, sans droits administrateur, et crée le raccourci `io.github.lucasdslvra.dastv.desktop`. Le relancer depuis une nouvelle archive met l'app à jour ; `--uninstall` la retire sans toucher aux données.
- **Contenu de l'AppImage** (`packaging/linux/build_appimage.sh`) :
  - elle embarque libmpv, FFmpeg et leurs dépendances depuis Ubuntu, ce qui donne le HEVC partout (ADR 0014) ;
  - elle n'embarque pas les bibliothèques de `packaging/linux/excludelist` : liste officielle du projet AppImage (glibc, libstdc++, libGL/libEGL, libdrm…), plus libva. Une libva plus ancienne que le pilote VA-API de la machine ne sait pas le charger ;
  - elle embarque en revanche les chargeurs libvdpau, libvulkan et libOpenCL : FFmpeg et libplacebo en ont besoin pour démarrer, et ils chargent les pilotes du système ;
  - elle n'embarque pas non plus ce que GTK 3 tire avec lui, qui vient du système. Exception, listée dans `packaging/linux/includelist` : `libjpeg.so.8`, dont libmpv dépend directement et que Fedora et Debian n'ont pas (elles ont `libjpeg.so.62`) ;
  - chaque bibliothèque embarquée a un RUNPATH `$ORIGIN` (patchelf). Pas de `LD_LIBRARY_PATH`, qui passerait aux programmes lancés par l'app, comme le navigateur ;
  - `AppRun` donne à media_kit le chemin de sa libmpv (`LIBMPV_LIBRARY_PATH`). Sinon, `dlopen("libmpv.so")` pourrait charger celle du système en plus de celle liée au greffon ;
  - outils épinglés, empreintes SHA-256 vérifiées : appimagetool 1.9.1, type2-runtime 20251108.
- **Licence de l'AppImage** : on embarque la libmpv d'Ubuntu, compilée en GPL (option A, décision du 06/12/2026), plutôt que de compiler une libmpv LGPL. Ce que la GPL demande, l'AppImage le fournit :
  - le texte GPL-2.0, dans `THIRD_PARTY_NOTICES.txt` ;
  - la liste des bibliothèques embarquées et de leurs paquets Ubuntu (`usr/share/doc/dastv/bundled-libraries.txt`) ;
  - une archive des paquets sources Ubuntu de ces versions exactes, jointe à chaque release (`dastv-<version>-linux-sources.tar.gz`, `collect_sources.sh`).

  Le code de dastv reste sous MIT : il est public et compatible avec la GPL.
- **Icône de l'application** : ni la spec ni la charte n'en définissent. Elle reprend le logo de l'app (`VBrand`, décision du 06/12/2026 : « la même DA que l'app ») :
  - pastille `inverse-bg` aux coins arrondis (rayon 8/28) et icône lecture `inverse-text` (16/28), sur le fond `bg` du thème sombre ;
  - pastille sur 55 % de la partie visible, sur toutes les plateformes ;
  - variantes : plein cadre sans transparence pour iOS ; plaque arrondie avec le liseré `glass-border` pour Windows, Linux et Android 7 ; icône adaptative et monochrome pour Android 8 et 13+ ; variante agrandie, sans liseré, pour les tailles Windows de 24 px et moins.

  `tool/gen_icons.dart` lit les couleurs dans `tokens.json`, écrit les SVG sources dans `packaging/icon/` et les convertit avec ImageMagick. La sortie est reproductible et les fichiers générés sont versionnés, donc la CI n'a pas besoin d'ImageMagick. Aucune dépendance ajoutée : `flutter_launcher_icons` n'a pas été retenu.
- **Mentions** : `packaging/notices.sh` écrit `THIRD_PARTY_NOTICES.txt`, une seule fois par release. Il contient l'en-tête `packaging/third_party_notices_header.txt` (sources exactes des binaires libmpv), puis tous les textes de `assets/licenses/` et la licence d'Inter. Le fichier est joint à la release, au ZIP, à l'installeur, au tar.gz et à l'AppImage.
- **Relevé de licence automatisé** (`packaging/check_native_licenses.sh`) : à chaque release, `strings` sur les binaires livrés.
  - Android, iOS et Windows doivent rester LGPL : `-Dgpl=false` et licence LGPL présents, aucune trace de GPL ou de nonfree.
  - Pour l'AppImage, seule une trace de nonfree bloque.
  - `test/release_test.dart` échoue si les versions de `media_kit_libs_*` de `pubspec.lock` ne sont plus celles des mentions : une montée de version oblige à refaire le relevé.

**Conséquences**

- Avant chaque tag, il faut mettre à jour `version:` dans `pubspec.yaml`, et augmenter le numéro de build : Android refuse une mise à jour dont le `versionCode` n'augmente pas.
- La clé Android ne doit jamais changer. Si elle est perdue, les utilisateurs doivent désinstaller l'app, et perdre leurs données, pour passer à la version suivante.
- L'AppImage dépend de l'image `ubuntu-22.04` de GitHub. À son retrait, passer à la plus ancienne image disponible, et décider si l'on abandonne Ubuntu 22.04.
- Le décodage matériel de l'AppImage passe par la libva du système, qui doit être présente.
- L'archive des sources pèse environ 500 Mo par release : FFmpeg d'Ubuntu tire beaucoup de bibliothèques (gcc-12 pour libquadmath, icu, codec2…). C'est le prix de l'option A.
- Vérifié le 06/12/2026 : AppImage construite dans un conteneur `ubuntu:22.04`, puis lancée sur Fedora 43, où la libmpv embarquée lit un flux HLS et a le décodeur HEVC. Bibliothèques résolues aussi sur Debian 13 et Ubuntu 24.04. libjack, libgcrypt, libgpg-error et libusb restent attendues du système, comme le prévoit la liste officielle AppImage. Un poste Ubuntu 22.04 neuf reste à essayer.
- L'écran Licences de l'app indique « libmpv du système » sous Linux, ce qui est faux pour l'AppImage. Le fichier de mentions joint suffit à la GPL ; la correction de l'écran est notée dans `docs/PROGRESS.md`.
- Pas de signature Windows (certificat payant) : SmartScreen avertit au premier lancement. Pas de signature iOS : l'utilisateur signe à l'installation.
