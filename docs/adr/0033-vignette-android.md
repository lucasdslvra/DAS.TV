# 0033 — Vignette (picture in picture) sur Android

**Statut** : accepté (14/12/2026)

**Contexte** : la spec classe le picture in picture en P2 (« plus tard », Android et iOS). L'utilisateur l'a demandé le 14/12/2026, pendant T10. Aucune dépendance nouvelle n'est souhaitée. Le lecteur est mpv (media_kit), qui dessine dans une texture Flutter.

**Décision**

- **Android 8 et plus seulement**, hors TV. `MainActivity` déclare `supportsPictureInPicture` et expose le canal `dastv/pip` :
  - `setAutoEnter(enabled)` arme ou désarme la vignette. Android 12 et plus : `setPictureInPictureParams` avec `setAutoEnterEnabled`, le système passe seul en vignette. Android 8 à 11 : `onUserLeaveHint` appelle `enterPictureInPictureMode`. Format 16:9.
  - `changed` (`active`, `dismissed`) remonte chaque entrée et sortie. Une sortie alors que l'activité est arrêtée (`onStop`) est une fermeture de la vignette.
- **Domaine** : interface `PictureInPicture` (`setAutoEnter`, `events`). `NoPictureInPicture` par défaut ; `AndroidPictureInPicture` (`player/data/`) branché dans `app/providers.dart` sur Android.
- **Écrans** : le mixin `PlayerPictureInPicture` arme la vignette tant que la lecture joue (direct et films), la désarme en pause, en échec et à la fermeture. Dans la vignette, l'écran n'affiche que la vidéo. Fermer la vignette arrête le direct et ferme le lecteur ; un film se met en pause, à la même position.
- **iOS** : pas de vignette. `AVPictureInPictureController` demande un `AVPlayerLayer` ou des `CMSampleBuffer` fournis à un `AVSampleBufferDisplayLayer` ; mpv ne fournit ni l'un ni l'autre sans réécrire la sortie vidéo de media_kit.

**Conséquences**

- Pas de test automatique côté Android natif : essai à la main sur un téléphone Android 12 ou plus et un Android 8 à 11 (« À traiter »).
- Le format de la vignette est fixe (16:9) : un film au format cinéma garde des bandes noires dans la vignette.
- Pas de bouton « vignette » dans le lecteur : seul le départ de l'app la déclenche.
