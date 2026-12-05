# 0013 — Lecture fluide sous Linux : `video-timing-offset=0`

**Statut** : remplacé par l'ADR 0015 (05/12/2026). Le réglage `video-timing-offset=0` est retiré : la copie corrigée de media_kit_video ne bloque plus le dessin, en rendu matériel comme en logiciel, avec les réglages par défaut de mpv.

**Contexte** : sous Linux (Fedora 43, Wayland, Flutter 3.50.1, media_kit_video 2.0.1, libmpv 0.40), la vidéo saccadait en permanence, en debug comme en profile, sous Wayland comme sous X11. Pourtant, `mpv` seul et l'app sur Android étaient fluides. media_kit_video fait dessiner chaque image par mpv (`mpv_render_context_render`) : en accélération matérielle, pendant que Flutter compose l'écran ; en dessin logiciel, sur le thread principal de GTK. Sur le poste de mesure, le moteur Flutter (Impeller, OpenGL ES) ne donne pas de contexte EGL au greffon (« EGL display or context is invalid ») : media_kit passe en dessin logiciel. Par défaut, mpv attend l'heure d'affichage prévue de l'image avant de rendre la main (`video-timing-offset`, 50 ms).

**Mesure** : l'appel de dessin de mpv a été intercepté au lancement (`LD_PRELOAD`) sur un flux réel à 25 images/s.

| `video-timing-offset` | Temps bloqué par image | Images dessinées | Pertes mpv |
| --- | --- | --- | --- |
| 0,05 (défaut) | 39 ms en moyenne | 25/s | 0 |
| 0 | 1 ms en moyenne | 25/s | 0 |

Avec le réglage par défaut, le thread principal restait bloqué 39 ms sur 40 : Flutter ratait des rafraîchissements de l'écran.

**Décision** : sous Linux seulement, `MediaKitEngine` règle `video-timing-offset` à `0` dès sa création, avant la première ouverture (`mpvPlatformOptions`). mpv dessine l'image tout de suite. La synchronisation audio et vidéo reste assurée par `video-sync=audio`, que media_kit pose déjà.

**Conséquences**

- media_kit avait déjà posé ce réglage, puis l'avait retiré : il provoquait des pertes d'images avec la sortie audio `pulse` (ticket SlotSun/dart_simple_live#42). Sur le poste de mesure, la sortie est `pipewire`, sans aucune perte. Sur une machine qui utilise encore PulseAudio, il faudra surveiller `frame-drop-count`.
- Windows n'est pas concerné tant qu'il n'a pas été mesuré : media_kit_video y passe par un autre chemin de rendu. Android et iOS n'utilisent pas l'API de rendu de mpv.
- Le dessin logiciel de media_kit est limité à 1920 × 1080 (la 4K est réduite) et coûte du processeur. L'accélération matérielle est rétablie par une copie corrigée de media_kit_video (ADR 0015) ; ce réglage reste utile si elle échoue.
- Le test d'intégration `play_channel_test.dart` vérifie sous Linux que l'option est bien active pendant la lecture.
