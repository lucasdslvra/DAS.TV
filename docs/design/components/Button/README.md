# Bouton
Bouton en pilule pour toutes les actions : principal (blanc inversé), verre (sur image), plein (sur fond), danger et lien.

- `<button class="v-btn v-btn--primary">` : une seule action principale par écran (Regarder, Lecture, Ajouter).
- `v-btn--glass` : action secondaire posée sur une image (hero, lecteur).
- `v-btn--plain` : action secondaire sur `bg`. `v-btn--danger` : supprimer une source. `v-btn--link` : action tertiaire.
- Tailles : 52 px par défaut, `v-btn--sm` 40 px, `v-btn--block` pleine largeur (formulaires mobiles).
- Icône optionnelle avant le libellé (`.v-icon`). Focus : `focus-scale` + `shadow-focus` (`.is-focused` pour la maquette).
