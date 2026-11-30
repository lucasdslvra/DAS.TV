# Focus TV
Règles du focus télécommande : toujours un, et un seul, élément focalisé, visible de loin.

- Poser `.v-tv` sur la racine 1920×1080, puis `.is-focused` sur l'élément focalisé (en Flutter : `Focus` / `FocusTraversalGroup`, cf. spec).
- Cartes et affiches : agrandissement 1.08, ombre `shadow-focus` et liseré blanc 4 px (le liseré compense les téléviseurs mal calibrés).
- Boutons, chips, lignes de liste, cellules du guide, réglages : passent en blanc inversé (`inverse-bg`) au focus.
- L'élément sélectionné mais non focalisé (onglet courant, chip actif) prend un voile blanc à 20 %, jamais le blanc plein, pour ne pas être confondu avec le focus.
- Au retour sur un écran, le focus revient sur le dernier élément focalisé.
