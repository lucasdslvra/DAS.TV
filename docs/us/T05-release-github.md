# T05 — Publier les releases GitHub

**Jalon** : J1 · **Version** : MVP · **Priorité** : P0 · **Statut** : À faire

> **Tâche ajoutée (validée le 30/11/2026).** Le jalon 1 de la spec inclut « CI et release GitHub automatique pour les 4 plateformes », et la porte P2 exige « v1.0 publiée sur GitHub Releases ». T01 ne couvre que `ci.yml`. Critères proposés à partir de la spec.

## Récit

Tâche technique : publier automatiquement les binaires des 4 plateformes sur GitHub Releases à chaque tag `v*`, sans étape manuelle.

## Critères d'acceptation

- [ ] `.github/workflows/release.yml` se déclenche sur un tag `v*` et lance des jobs parallèles, puis crée une GitHub Release qui regroupe les artefacts.
- [ ] Android (ubuntu-latest) : APK par ABI et AAB, signés avec un keystore stocké en secret GitHub (base64).
- [ ] Windows (windows-latest) : installeur Inno Setup et ZIP portable, sans signature. Inno Setup plutôt que MSIX, qui exige un certificat pour s'installer.
- [ ] Linux (ubuntu-latest) : AppImage et tar.gz, avec sommes SHA-256 publiées.
- [ ] iOS (macos-latest) : IPA non signée (`--no-codesign`, dossier `Payload` zippé) [dès la v1.0 ? question ouverte de la spec].
- [ ] Aucun secret n'apparaît dans les journaux du workflow.
- [ ] Chaque release joint un fichier de mentions tierces : textes LGPL-2.1 (mpv) et LGPL-3.0 (FFmpeg), mentions des dépendances natives, liens vers les sources exactes des binaires libmpv (`libmpv-android-video-build` v1.1.7, `libmpv-darwin-build` v0.6.0, `libmpv-win32-video-build` 2023-09-24) ([ADR 0010](../adr/0010-licence-du-projet.md)).
- [ ] Si l'AppImage embarque la libmpv d'Ubuntu (compilée en GPL), elle joint le texte GPL-2.0 et le lien vers les sources de mpv et FFmpeg de la version embarquée ; sinon, elle embarque une libmpv compilée avec `-Dgpl=false`.
- [ ] Le README a une section Licence : MIT, avec renvoi aux licences LGPL de libmpv et FFmpeg.
- [ ] Le relevé de licence de l'ADR 0010 est refait sur les binaires libmpv de la release (et à chaque montée de version de `media_kit_libs_*`) ; automatisé dans le workflow si le coût reste faible.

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

## Tests prévus

À définir après validation : un tag de test sur une branche ou un dépôt fork.
