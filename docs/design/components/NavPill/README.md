# Navigation PC
Barre du haut sur PC et TV : logo à gauche, pilule en verre au centre, Recherche et Réglages à droite.

- Conteneur `.v-topbar`, logo `.v-brand` (+ `.v-brand__mark`), pilule `<nav class="v-nav">` avec des `<a class="v-nav__item">`.
- L'onglet courant porte `aria-current="page"` (blanc inversé).
- Entrées : Accueil, Direct, Guide, Films, Séries. Films et Séries n'apparaissent qu'avec une source qui en contient (v1.2).
- Posée sur le hero, elle reste en verre ; sur un écran sans hero, même rendu sur `bg`.
