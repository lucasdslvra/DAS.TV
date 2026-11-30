# Dialogue et feuille
Dialogue centré (PC, TV) et feuille ancrée en bas (mobile) pour une décision courte.

- `.v-backdrop` > `.v-dialog` (`__title`, `__text`, `__actions`). Mobile : `.v-sheet` avec `.v-sheet__grabber`.
- Usages : reprise de lecture (« Reprendre à 42:10 » / « Depuis le début », US8), confirmation de suppression d'une source.
- Action principale en haut, en `v-btn--primary --block` ; Échap / retour ferme.
