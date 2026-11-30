# Clavier à l'écran
Clavier grille pour la recherche et les saisies courtes sur TV, piloté au D-pad.

- `.v-keyboard` (7 colonnes de 64 px) de `<button class="v-key">` ; `--wide` sur 2 colonnes, `--full` sur 7.
- Touche focalisée : `.is-focused` (inversée, agrandie). Les résultats se mettent à jour à chaque lettre, dès la 2e.
- Sur Android TV / Fire TV, préférer le clavier système quand il est disponible ; ce clavier sert de repli et de maquette.
