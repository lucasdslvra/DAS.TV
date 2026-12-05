# 0014 — Vidéo sans décodeur : échec immédiat « format non pris en charge »

**Statut** : accepté (05/12/2026)

**Contexte** : sous Linux, media_kit utilise la libmpv du système, donc le FFmpeg du système. Fedora installe par défaut `ffmpeg-free` : pas de décodeur HEVC (H.265), et H.264 seulement par OpenH264, qui échoue sur certains flux High (plus de références que prévu). Sur un échantillon de 20 chaînes FHD, UHD et 4K d'une vraie playlist, 3 étaient en HEVC, dont les deux vraies 4K. mpv signale `vd: Failed to initialize a decoder for codec 'hevc'.`, puis joue le son sur un écran noir. L'app ignorait cette erreur : les erreurs des décodeurs ne disent rien du réseau (ADR 0008). Et le son qui avance fait passer l'état à « lecture », où les erreurs sont ignorées. La spec (§ Risques) demande un message clair pour une chaîne illisible.

**Décision**

- `PlayerEngine` expose `fatalErrors`, distinct de `errors` : les erreurs après lesquelles la lecture ne peut pas aboutir.
- `MediaKitEngine` y place la ligne d'erreur mpv `vd` « Failed to initialize a decoder », seulement pour la vidéo : un codec audio absent ne bloque pas l'image. Les échecs du décodage matériel (« Could not create device ») restent ignorés, car mpv repasse en décodage logiciel.
- `EnginePlayerService` échoue tout de suite en `unsupported`, sans délai de grâce ni reconnexion, même si le son joue. Il arrête le moteur. L'écran affiche « Ce format de flux n'est pas pris en charge. » sans bouton Réessayer.

**Conséquences**

- Sous Fedora, lire le HEVC demande le FFmpeg complet de RPM Fusion (`sudo dnf swap ffmpeg-free ffmpeg --allowerasing`). L'app ne peut pas le faire à la place de l'utilisateur.
- L'AppImage de la release devra embarquer une libmpv et un FFmpeg avec HEVC (spec § Distribution), pour ne pas dépendre des codecs de la distribution.
- Un flux H.264 qu'OpenH264 décode mal reste lisible par à-coups : aucune erreur de décodeur n'est définitive dans ce cas.
