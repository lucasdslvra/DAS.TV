# Commandes du lecteur
Couche de commandes posée sur la vidéo : boutons du haut, barre de transport en verre, boutons de zapping.

- `.v-player` > vidéo `.v-player__media` + `.v-player__shade` + `.v-player__top` + `.v-player__bottom` (`.v-transport` + `.v-zap`).
- Direct : logo + chaîne · numéro, titre, Pause (`--primary`), `.v-scrubber` de l'heure de début à l'heure de fin, badge EN DIRECT.
- VOD : `.v-scrubber` avec durée écoulée/restante, curseur `__knob`, mémoire tampon `__buffer`, boutons −10 s / +10 s.
- Les commandes disparaissent après 4 s sans interaction ; le zapping (↑/↓, glisser vertical) reste disponible.
