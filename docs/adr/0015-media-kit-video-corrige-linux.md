# 0015 — media_kit_video corrigé pour l'accélération matérielle sous Linux

**Statut** : accepté (05/12/2026)

**Contexte** : sous Linux, media_kit_video 2.0.1 crée le contexte EGL de mpv à partir du contexte que Flutter laisse actif sur le thread principal. Flutter 3.50 n'en laisse aucun : le moteur ne rend son contexte actif que pendant le dessin (`fl_opengl_manager.cc`). Le greffon affiche « EGL display or context is invalid » et passe en dessin logiciel. Ce mode est limité à 1920 × 1080, sans décodage matériel, et dessine sur le thread principal (ADR 0013). La dernière version publiée est la 2.0.1. Le dépôt amont ne corrige pas ce cas ; il corrige seulement le blocage du dessin (#1440, non publié).

**Décision** : une copie corrigée de media_kit_video 2.0.1 vit dans `third_party/media_kit_video/`, branchée par `dependency_overrides`. Le correctif (`third_party/media_kit_video.patch`, code Linux seulement) :

- retrouve l'affichage EGL de Flutter comme le moteur le crée : `eglGetPlatformDisplayEXT` sur l'affichage Wayland ou X11 de GDK, ce qui renvoie le même `EGLDisplay`, et les attributs de configuration de Flutter. Il y crée le contexte isolé de mpv. Les images passent à Flutter par EGLImage, comme avant ;
- ne laisse aucun contexte actif après la libération quand il n'y en avait pas ;
- reprend le correctif amont #1440 : en rendu matériel, le dessin de mpv n'attend plus l'heure d'affichage de l'image ;
- applique le même réglage (`MPV_RENDER_PARAM_BLOCK_FOR_TARGET_TIME = 0`) au dessin logiciel, que l'amont n'a pas corrigé : il ne bloque plus le thread principal.

Le réglage `video-timing-offset=0` de l'ADR 0013 devient inutile et il est retiré : il risquait des pertes d'images avec la sortie audio PulseAudio.

**Mesure** (Fedora 43, Radeon 780M, flux 720p à 25 images/s) :

| | Avant | Après |
| --- | --- | --- |
| Rendu media_kit | logiciel | matériel (« H/W rendering with isolated EGL context ») |
| Décodage | processeur | GPU (`hwdec=vaapi`) |
| Temps bloqué par image, réglages mpv par défaut | 39 ms | 0,3 ms en matériel, 1,1 ms en logiciel |
| Image | correcte | correcte, sous Wayland et sous X11 |

**Conséquences**

- Une dépendance corrigée à maintenir : à chaque mise à jour de media_kit_video, retirer la copie si l'amont publie les deux corrections, sinon réappliquer le correctif. En amont, l'affichage EGL est traité par la PR media-kit/media-kit#1466 (ouverte) ; le blocage du dessin logiciel est proposé par dastv dans la PR media-kit/media-kit#1497 (05/12/2026).
- Le décodage matériel ne remplace pas un décodeur absent : le HEVC reste illisible avec le FFmpeg « free » de Fedora (ADR 0014).
- Pas de test automatique du rendu matériel : la CI Linux n'a pas de GPU. Vérification à la main : la console affiche « H/W rendering with isolated EGL context ».
