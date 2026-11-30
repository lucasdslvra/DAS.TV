# Affiche
Affiche 2:3 de film ou de série, avec barre de reprise et badge facultatifs.

- `<a class="v-poster">` avec l'image en fond (ou la couleur dominante en attendant le chargement), titre en bas tant que l'image n'est pas chargée.
- 160 px sur PC, `--sm` 120 px, `--fluid` dans une grille (`.v-grid`, `.v-grid--mobile`).
- `.v-poster__bar` pour la reprise, `.v-poster__badge` pour NOUVEAU. Légende optionnelle `.v-poster-caption` (titre + année).
- Affiches chargées à l'affichage, cache disque plafonné (RG11).
