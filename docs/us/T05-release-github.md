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

## Règles de gestion

Aucune RG. Spec § Qualité, CI/CD et distribution.

## Écrans et composants

Aucun.

## Données

Aucune.

## Notes techniques

- La spec mentionne « 3 runners » pour 4 plateformes (ubuntu sert Android et Linux).
- Versions d'actions à vérifier au moment de l'implémentation.
- Licence du projet (T06) à fixer avant la première release publique.

## Hors périmètre

- Flatpak (« dans un second temps »), source AltStore et guide d'installation iOS (jalon 3), vérification des mises à jour dans l'app (US17).

## Tests prévus

À définir après validation : un tag de test sur une branche ou un dépôt fork.
