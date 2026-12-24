# 0035 — ExoPlayer sur Android TV (version d'essai)

**Statut** : à l'essai (24/12/2026)

**Contexte** : sur un Fire TV Stick HD, la lecture n'est pas assez fluide. Avec media_kit, mpv dessine chaque image par le GPU dans une texture, que Flutter recompose avec l'interface. Android recommande une `SurfaceView` : images mieux cadencées et consommation plus faible.

**Décision**

- Version d'essai seulement, compilée avec `DASTV_ESSAI=true` : app séparée « DAStv Essai » (`….dastv.essai`), installée à côté de DAStv. Les autres versions gardent media_kit, sans changement.
- **Lecteur** : Media3 ExoPlayer (`media3-exoplayer`, `-hls`, `-ui`, licence Apache 2.0), dépendance validée pour l'essai le 24/12/2026. `ExoVideoPlayer.kt` parle à `ExoEngine` par le canal `dastv/exo`. `ExoEngine` remplit l'interface `PlayerEngine` : reconnexion, écrans et contrôleurs ne changent pas.
- **Affichage** : la `SurfaceView` est sous la vue Flutter, rendue sur une surface transparente. `VideoHole` y perce un trou et donne sa place. Pas de vue de plateforme : elle ferait repasser l'interface ou la vidéo par une composition.
- **Secours** : `FallbackEngine` passe à mpv quand ExoPlayer refuse le format, le son ou l'image. libmpv n'est chargée qu'à ce moment.
- **Mesures** : la touche Menu affiche décodeur, images perdues, tampon et mémoire, puis relit la même chaîne avec mpv, puis revient à ExoPlayer.

**Conséquences**

- Les dépendances Media3 sont dans tous les APK de cette branche. Avant une fusion : décider de garder ExoPlayer, ajouter la licence à l'écran Licences, retirer la touche Menu et le workflow `essai-tv.yml`.
- Un fondu qui passe par une image intermédiaire masque la vidéo le temps du fondu.
