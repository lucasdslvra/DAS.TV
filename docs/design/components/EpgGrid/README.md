# Guide (EPG)
Grille du guide : chaînes en lignes, temps en colonnes par demi-heure, ligne rouge « maintenant », cellules proportionnelles à la durée.

- `.v-epg` (grille 200 px + temps) > `.v-epg__times`, puis par chaîne `.v-epg__channel` et `.v-epg__row` de `.v-epg__cell` (largeur = durée).
- États : `--past` (passé, contour), `--now` (en cours), `.is-focused` (sélection, inversé). `.v-epg__nowline` positionnée à l'heure courante.
- Navigation par jour (veille à J+2, RG5) avec un contrôle segmenté. Chaîne sans EPG : une cellule « Aucune information » sur toute la ligne.
