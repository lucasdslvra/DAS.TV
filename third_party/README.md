# Paquets corrigés

## media_kit_video 2.0.1

Copie de [media_kit_video](https://pub.dev/packages/media_kit_video) 2.0.1 (licence MIT, `media_kit_video/LICENSE`), branchée par `dependency_overrides` dans `pubspec.yaml`. Seul le code Linux change : `media_kit_video.patch` (ADR 0015). L'exemple du paquet est retiré ; les fichiers Dart sont reformatés au format du projet, sans autre changement.

- **Affichage EGL de Flutter** : Flutter 3.3x et plus ne laisse aucun contexte EGL actif sur le thread principal. media_kit_video passait alors en dessin logiciel. La copie retrouve l'affichage EGL de Flutter comme le moteur le crée (`eglGetPlatformDisplayEXT` sur l'affichage Wayland ou X11 de GDK).
- **Libération** : sans contexte actif au départ, aucun contexte n'est laissé actif après la libération.
- **media-kit/media-kit#1440** (amont, non publié) : `MPV_RENDER_PARAM_BLOCK_FOR_TARGET_TIME = 0` en rendu matériel, pour ne pas bloquer le thread de rendu de Flutter.
- **Même réglage en dessin logiciel** (absent en amont, proposé par dastv : PR media-kit/media-kit#1497) : sinon le thread principal reste bloqué jusqu'à l'heure d'affichage de chaque image.

**Mise à jour** : quand une version publiée de media_kit_video contient ces corrections (affichage EGL : PR amont #1466 ; dessin logiciel : PR amont #1497), retirer `dependency_overrides` et ce dossier. Sinon, réappliquer `media_kit_video.patch` sur la nouvelle version (`patch -p1` depuis `third_party/`).
