# Icônes
Jeu d'icônes en trait de PhoneTv : grille 24 px, trait 2 px, extrémités arrondies, couleur héritée (`currentColor`).

- Classe `.v-icon` (20 px), `.v-icon--sm` (16 px), `.v-icon--lg` (24 px) sur un `<svg viewBox="0 0 24 24">`.
- Décoratives : `aria-hidden="true"`. Seules dans un bouton : `aria-label` sur le bouton.
- Seules exceptions remplies : lecture (`play`) et pause, plus lisibles pleines.
- Noms : play, pause, search, settings, heart, guide, home, live, film, series, source, plus, close, down, up, left, right, cc (audio/sous-titres), back10, fwd10, refresh, trash, check, alert, more, link, file, server, globe, moon, storage, info, speaker, expand.
- Côté Flutter : exporter ces tracés en SVG (flutter_svg) ou utiliser une police d'icônes générée, avec le même trait.
