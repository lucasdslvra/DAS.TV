# T05 — Publier les releases GitHub

**Jalon** : J1 · **Version** : MVP · **Priorité** : P0 · **Statut** : Terminé (06/12/2026)

> **Tâche ajoutée (validée le 30/11/2026).** Le jalon 1 de la spec inclut « CI et release GitHub automatique pour les 4 plateformes », et la porte P2 exige « v1.0 publiée sur GitHub Releases ». T01 ne couvre que `ci.yml`. Critères proposés à partir de la spec.

## Récit

Tâche technique : publier automatiquement les binaires des 4 plateformes sur GitHub Releases à chaque tag `v*`, sans étape manuelle.

## Critères d'acceptation

- [x] `.github/workflows/release.yml` se déclenche sur un tag `v*` et lance des jobs parallèles, puis crée une GitHub Release qui regroupe les artefacts.
- [x] Android (ubuntu-latest) : APK par ABI et AAB, signés avec un keystore stocké en secret GitHub (base64).
- [x] Windows (windows-latest) : installeur Inno Setup et ZIP portable, sans signature. Inno Setup plutôt que MSIX, qui exige un certificat pour s'installer.
- [x] Linux (ubuntu-latest) : AppImage et tar.gz, avec sommes SHA-256 publiées. tar.gz et `SHA256SUMS.txt` publiés ; **AppImage mise de côté** (décision du 06/12/2026) : la v1.0 sort avec le tar.gz seul ; le job vit dans `.github/workflows/appimage.yml`, lancé à la main, en attendant d'être remis dans `release.yml`.
- [x] iOS (macos-latest) : IPA non signée (`--no-codesign`, dossier `Payload` zippé), dès la v1.0 (décision du 06/12/2026).
- [x] Aucun secret n'apparaît dans les journaux du workflow.
- [x] Chaque release joint un fichier de mentions tierces : textes LGPL-2.1 (mpv) et LGPL-3.0 (FFmpeg), mentions des dépendances natives, liens vers les sources exactes des binaires libmpv (`libmpv-android-video-build` v1.1.7, `libmpv-darwin-build` v0.6.0, `libmpv-win32-video-build` 2023-09-24) ([ADR 0010](../adr/0010-licence-du-projet.md)).
- [x] Si l'AppImage embarque la libmpv d'Ubuntu (compilée en GPL), elle joint le texte GPL-2.0 et le lien vers les sources de mpv et FFmpeg de la version embarquée ; sinon, elle embarque une libmpv compilée avec `-Dgpl=false`.
- [x] Le README a une section Licence : MIT, avec renvoi aux licences LGPL de libmpv et FFmpeg.
- [x] Le relevé de licence de l'ADR 0010 est refait sur les binaires libmpv de la release (et à chaque montée de version de `media_kit_libs_*`) ; automatisé dans le workflow si le coût reste faible.
- [x] L'app a sa propre icône sur les 4 plateformes, à la DA de l'app : le logo `VBrand` (pastille `inverse-bg`, icône lecture) sur le fond `bg` du thème sombre (ajouté le 06/12/2026).

## Règles de gestion

Aucune RG. Spec § Qualité, CI/CD et distribution.

## Écrans et composants

Aucun.

## Données

Aucune.

## Notes techniques

- La spec mentionne « 3 runners » pour 4 plateformes (ubuntu sert Android et Linux).
- Versions d'actions à vérifier au moment de l'implémentation.
- Licence du projet : MIT, fixée par T06 ([ADR 0010](../adr/0010-licence-du-projet.md)). Commande du relevé de licence des binaires dans l'ADR.

## Hors périmètre

- Flatpak (« dans un second temps »), source AltStore et guide d'installation iOS (jalon 3), vérification des mises à jour dans l'app (US17).

## Réalisation

[ADR 0022](../adr/0022-publication-des-releases.md). Fichiers : `.github/workflows/release.yml`, `packaging/` (mentions, relevé de licence, AppImage, sources, installeur Inno Setup, notes de release), `android/app/build.gradle.kts` (signature), `assets/licenses/gpl-2.0.txt`, `test/release_test.dart`. Icône : `tool/gen_icons.dart` (`dart run tool/gen_icons.dart`, ImageMagick requis), sources dans `packaging/icon/`, fichiers générés dans `android/`, `ios/`, `windows/` et `packaging/linux/dastv.png`.

Les critères encore décochés se vérifient sur le premier run réel du workflow (tag `v1.0.0-rc1`).

## Tests

| Critère | Test | Résultat |
| --- | --- | --- |
| Déclenchement sur `v*`, jobs en parallèle, une release | `test/release_test.dart` (structure du workflow) ; actionlint et shellcheck sans remarque | à confirmer sur `v1.0.0-rc1` |
| APK par ABI et AAB signés | `release_test.dart` ; build local avec une clé jetable passée par les variables d'environnement : les 3 APK signés par cette clé (`apksigner`) ; sans clé, AAB signé `CN=Android Debug`, cas que le workflow refuse | vérifié en local le 06/12/2026 |
| Installeur Inno Setup et ZIP Windows | `release_test.dart` (script `.iss`, runtime Visual C++) | à confirmer sur `v1.0.0-rc1` |
| AppImage, tar.gz, SHA-256 | AppImage construite dans un conteneur `ubuntu:22.04` (85 Mo), puis lancée sur Fedora 43 : l'app démarre, la libmpv embarquée (mpv 0.34.1) lit le flux HLS de test, le décodeur HEVC est présent. Bibliothèques résolues sur Fedora 43, Debian 13 et Ubuntu 24.04 (conteneurs minimaux : seules manquent libgcrypt, libgpg-error et libusb, que la liste officielle AppImage suppose présentes sur un poste de bureau). tar.gz et sommes : à confirmer | AppImage vérifiée le 06/12/2026 |
| IPA non signée | `release_test.dart` | à confirmer sur `v1.0.0-rc1` |
| Aucun secret dans les journaux | `release_test.dart` : secrets limités au job android, ni `set -x` ni `echo` d'un secret, clé supprimée en fin de job, `contents: write` seulement pour la publication | à relire dans les journaux du rc1 |
| Mentions tierces | `release_test.dart` : textes cités présents, versions de `media_kit_libs_*` égales à celles de `pubspec.lock`, `notices.sh` assemble tous les textes | vérifié |
| AppImage GPL : texte et sources | `release_test.dart` ; `collect_sources.sh` en conteneur : 514 Mo de paquets sources en 2 min 40, avec repli sur Launchpad quand le dépôt n'a plus la version installée | vérifié le 06/12/2026 |
| README, section Licence | `release_test.dart` | vérifié |
| Relevé de licence automatisé | `check_native_licenses.sh` sur les APK locaux (LGPL v3, `-Dgpl=false`) et dans le build de l'AppImage (GPL v2 attendue) ; refuse la libmpv GPL de Fedora en mode LGPL | vérifié le 06/12/2026 |
| Icône de l'application | `release_test.dart` : proportions de `VBrand` et couleurs de `tokens.json`, toutes les tailles iOS (RVB sans alpha) et Android (classique, adaptative, monochrome), `.ico` à 8 tailles, PNG de l'AppImage, pixels de l'icône iOS ; build Android debug accepté | vérifié le 06/12/2026 |

### Premier essai : `v1.0.0-rc1` (06/12/2026)

Run 47663608245 : `check`, Windows, tar.gz et iOS réussis. Deux échecs, corrigés, aucune release créée :

- Android : le lint des builds release plante sous Java 17 (`List.removeLast`, API de Java 21). Le job passe à Java 21.
- AppImage : 404 sur Launchpad en cherchant les sources d'une bibliothèque embarquée. Le runner `ubuntu-22.04` a des dépôts tiers (PPA) ; l'AppImage se construit maintenant dans un conteneur `ubuntu:22.04` propre, comme l'essai local. `collect_sources.sh` nomme désormais le paquet en cause.

### Deuxième essai : `v1.0.0-rc2` (06/12/2026)

Run 47666574743 : Android (Java 21), Windows, tar.gz et iOS réussis. AppImage en échec : `subosito/flutter-action` demande `jq`, absent du conteneur `ubuntu:22.04`. Aucune release créée, puisque la publication attendait tous les jobs. L'AppImage est mise de côté (décision du 06/12/2026) : retirée de `release.yml`, déplacée dans `appimage.yml` (lancé à la main, `jq` ajouté) ; notes de release et README sans AppImage.

### Recette : `v1.0.0-rc3` (06/12/2026)

Run 47667807570, tous les jobs réussis. Release publiée et marquée prerelease (https://github.com/lucasdslvra/DAS.TV/releases/tag/v1.0.0-rc3) : 3 APK, AAB, installeur et ZIP Windows, tar.gz, IPA, `THIRD_PARTY_NOTICES.txt`, `SHA256SUMS.txt`. Relevé de licence LGPL (`-Dgpl=false`, « LGPL version 3 or later ») sur Android, iOS et Windows. Secrets masqués (`***`) dans les journaux. Recette à la main validée par l'utilisateur.

### Essai sur la prérelease

1. Mettre à jour `version:` dans `pubspec.yaml` si besoin (le tag doit porter la même version : `1.0.0` pour `v1.0.0-rc1`).
2. Optionnel : lancer le workflow « Release » à la main (onglet Actions, *Run workflow*) : tout se construit, rien n'est publié.
3. `git tag v1.0.0-rc3 && git push origin v1.0.0-rc3` (`v1.0.0-rc1` et `rc2` pointent sur des versions d'avant les corrections).
4. Vérifier la release, marquée prerelease : 3 APK, AAB, installeur et ZIP Windows, tar.gz, IPA, `THIRD_PARTY_NOTICES.txt`, `SHA256SUMS.txt` ; le résumé du job « publish » (relevé de licence) et celui du job « android » (empreinte SHA-256 du certificat).
5. Installer : APK sur un téléphone, installeur Windows, tar.gz sous Linux, IPA par AltStore.
6. Cocher les critères restants.
