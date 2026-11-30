# Ligne de chaîne
Ligne de liste pour l'écran Direct et la recherche : logo, nom, programme en cours, heure de fin, progression.

- `<li><a class="v-channel-row">` > `.v-logo` + `.v-channel-row__body` (`__top`, `__program`, `.v-progress`). Numéro facultatif `.v-channel-row__num`.
- Chaîne en lecture : `.is-playing` (nom en `accent`). Variante `--card` pour la liste du lecteur et la TV (fond au focus).
- Liste de 10 000 chaînes : rendu paresseux (`ListView.builder`).
