# Hero
Bandeau plein écran de l'accueil et des fiches : image du programme, voiles, puis titre et actions en bas à gauche.

- `.v-hero` > `.v-hero__art` + `.v-hero__scrim` (voile latéral) + `.v-hero__fade` (fondu vers `bg`) + `.v-hero__content`.
- Contenu : `__eyebrow` (badge + chaîne · horaire), `h1.v-display`, `__desc` (2 lignes max), `__progress`, `__actions`.
- Hauteur 640 px sur PC, 100 % sur TV. Sur mobile, utiliser la Carte vedette.
- Le texte est toujours `on-media`, quel que soit le thème.
