# PhoneTv — Verre

Le thème de PhoneTv, lecteur IPTV pour Android, iOS, Windows, Linux et, plus tard, Android TV / Fire TV. Inspiré de tvOS : l'image plein écran d'abord, l'interface en verre dépoli par-dessus, et rien qui ne serve pas à regarder.

## Principes

1. **Le contenu est l'interface.** L'image du programme occupe le haut de l'accueil et le fond du lecteur. Les commandes flottent dessus dans des panneaux en verre (`glass` + `blur-glass`), jamais dans des bandeaux opaques.
2. **Une seule couleur forte à la fois.** L'interface est neutre (`bg`, `surface-1`, `text-primary`). Le blanc inversé (`inverse-bg`) marque l'action principale et l'élément sélectionné. Le rouge `live` est réservé au direct. L'`accent` bleu ne sert qu'aux liens, interrupteurs, champs actifs et au focus clavier.
3. **Le focus se voit de loin.** Sur TV et au clavier, l'élément focalisé grandit (`focus-scale`) et se soulève (`shadow-focus`). Pas d'anneau de couleur sur les cartes : c'est la profondeur qui guide.
4. **L'app ne fournit aucun contenu.** Aucun logo, nom de chaîne réel ou affiche réelle dans les maquettes et captures : les exemples (Canal Nord, Atlas Info, Découverte HD…) sont fictifs, conformément à la spec et aux règles des stores.

## Ton et contenus

- Français par défaut, anglais dès le MVP. Phrases courtes, verbes d'action : « Ajouter une source », « Regarder », « Reprendre à 42:10 ».
- Horaires au format 24 h (`21:45`), durées « 1 h 02 » ou « 18 min ».
- Messages d'erreur : ce qui s'est passé, puis quoi faire. « Impossible de joindre le serveur. Vérifiez l'URL ou réessayez. »
- Badges en capitales (`label`) : EN DIRECT, 4K, HD, NOUVEAU.

## Couleurs

Deux thèmes, **Sombre** (par défaut, et seul thème sur TV) et **Clair**, réglables dans Réglages › Thème.

| Rôle | Token | Usage |
| --- | --- | --- |
| Fond | `bg` | Toutes les pages |
| Surfaces | `surface-1`, `surface-2` | Cartes, tuiles, champs ; survol et piste d'interrupteur |
| Verre | `glass`, `glass-strong`, `glass-border` | Navigation, onglets, lecteur, dialogues |
| Texte | `text-primary`, `text-secondary`, `text-tertiary` | Titres ; méta ; aide et placeholders |
| Inversé | `inverse-bg`, `inverse-text` | Bouton principal, onglet et chip sélectionnés |
| Sur image | `on-media`, `scrim`, `media-track` | Tout texte posé sur une image ou une vidéo |
| Signal | `live`, `accent`, `success`, `warning`, `danger` | Direct ; interaction ; états |

Règle : un texte posé sur une image a toujours un voile (`.v-hero__scrim`, `.v-feature__scrim`, `.v-player__shade`) et utilise `on-media`, même en thème clair.

## Typographie

Une seule famille, **Inter** (Google Fonts, 400 à 800), proche de SF Pro. Repli : la police système.

- **Écran** : `display` (hero PC), `title-1` (titre mobile, fiche), `title-2` (titre d'écran PC), `title-3` (titres de rangée).
- **Texte** : `headline`, `body`, `callout`, `footnote`, `caption`, `label` (badges), `tab` (barre d'onglets).
- **TV** : `tv-display`, `tv-title`, `tv-body`, `tv-caption`. Rien sous 24 px sur TV.

Les titres sont serrés (letter-spacing négatif), le texte courant ne l'est jamais. Chiffres tabulaires (`font-variant-numeric: tabular-nums`) pour les horaires du lecteur et du guide.

## Espace, formes, profondeur

- Grille de 4 px : `space-1` à `space-16`. Marges latérales : `space-5` (mobile), `space-12` (PC), `space-tv` (TV, zone de sécurité de 5 %).
- Rayons : `radius-xs` badges, `radius-md` affiches et champs, `radius-lg` cartes, `radius-xl` panneaux de verre, `radius-full` boutons et barres.
- Profondeur : seulement deux ombres, `shadow-float` (éléments flottants) et `shadow-focus` (élément focalisé).
- Verre : `glass` + `glass-border` + `backdrop-filter: blur(var(--blur-glass)) saturate(160%)`. Sur une vidéo, `blur-bar`.

## Formats d'image

| Format | Ratio | Où |
| --- | --- | --- |
| Hero | plein écran, 640 px de haut sur PC | Accueil, fiches |
| Carte média | 16:9 | Reprendre, épisodes, vignettes de direct |
| Affiche | 2:3 | Films, séries |
| Logo de chaîne | carré, fond `surface-1` | Listes, guide, lecteur |

Les logos fournis par les playlists (`tvg-logo`) sont souvent de qualité variable : toujours les centrer dans une tuile `surface-1` avec une marge de 15 %, jamais en plein cadre. Sans logo, afficher les initiales de la chaîne (`.v-logo`).

## Iconographie

Icônes en trait, grille 24 px, trait 2 px, extrémités et jonctions arrondies, `stroke="currentColor"`, classe `.v-icon` (20 px), `.v-icon--sm` (16), `.v-icon--lg` (24). Jeu de base dans la fiche **Icônes**. Les icônes seules ont toujours un `aria-label`. Pas d'emoji.

## Adapter aux écrans

| | Mobile (390 pt) | PC (1280–1440 px) | TV (1920×1080, 10 pieds) |
| --- | --- | --- | --- |
| Navigation | Barre d'onglets flottante en bas (`.v-tabbar`) | Pilule en verre en haut (`.v-nav`) | Pilule en haut, révélée en remontant ; focus D-pad |
| Marges | `space-5` | `space-12` | `space-tv` |
| Hero | Carte vedette 176 px (`.v-feature`) | Plein écran 640 px | Plein écran 100 % de la hauteur |
| Cartes 16:9 | 240 px | 320 px | 420 px |
| Affiches | grille 3 colonnes | 160 px | 220 px |
| Typo | styles Écran/Texte | styles Écran/Texte | styles TV |
| Lecteur | paysage forcé, gestes : glisser haut/bas = zapping | clavier : ↑/↓ zapping, espace pause, ←/→ ±10 s | télécommande : ↑/↓ zapping, OK = infos, retour = fermer |
| Focus | aucun (tactile) | survol + `:focus-visible` | toujours un élément focalisé, `focus-scale` 1.08 |

## TV : ce qui change vraiment

La TV n'est pas un PC agrandi : on la regarde à 3 m, sans souris ni clavier, et on navigue à la croix directionnelle. Les écrans TV posent `.v-tv` sur leur racine 1920×1080, ce qui agrandit tous les composants et active le focus télécommande.

- **Un seul élément focalisé, toujours.** Les cartes s'agrandissent (×1.08) avec un liseré blanc ; les boutons, chips, lignes et cellules passent en blanc inversé. L'onglet courant non focalisé prend un voile blanc à 20 % (fiche **Focus TV**).
- **Rien à taper.** L'ajout de source passe par un QR code et un code à 6 chiffres saisis sur le téléphone (fiche **Jumelage TV**), le clavier à l'écran n'est qu'un repli. La recherche utilise une grille de lettres (fiche **Clavier à l'écran**).
- **Accueil plein écran.** Le hero occupe tout l'écran ; une seule rangée dépasse en bas et invite à descendre. La pilule de navigation n'est visible qu'en haut de l'accueil.
- **Direct en rangées.** Au lieu d'une liste et d'un aperçu, les chaînes sont des cartes 16:9 groupées par catégorie, parcourues à gauche/droite.
- **Guide avec aperçu.** Le haut de l'écran détaille le programme focalisé ; la grille montre 2 h et 6 chaînes à la fois.
- **Lecteur.** OK affiche le bandeau d'infos ; ←  ouvre la liste des chaînes en surimpression ; ↑/↓ zappent avec un bandeau minimal ; Retour ferme la surcouche puis le lecteur.
- **Réglages à deux volets.** Catégories à gauche, détail à droite.
- **Marges de sécurité** `space-tv` (96 px) sur les côtés et 54 px en haut et en bas. Texte jamais sous 24 px (`tv-caption`). Pas de défilement libre : chaque rangée se cale sur son premier élément focalisé.
- **Thème** : sombre uniquement.

## Composants

Bouton, Bouton icône, Navigation PC, Barre d'onglets, En-tête mobile, Chips et contrôle segmenté, Recherche, Champ, Interrupteur, Badges, Progression, Rangée, Carte média, Logo de chaîne, Tuile de chaîne, Affiche, Ligne de chaîne, Hero, Carte vedette, Lecteur, Panneau d'options, Épisode suivant, Guide (EPG), Carte source, Épisode, Groupe de réglages, Dialogue et feuille, Toast, État vide, Icônes. Pour la TV : Focus TV, Jumelage TV, Clavier à l'écran, et le bloc `.v-tv` de `bundle.css`.

Chaque composant est une classe CSS `v-*` de `components/bundle.css`, à poser sur du HTML sémantique (`<button>`, `<a href>`, `<input>` + `<label>`). Sa fiche donne le balisage exact. Correspondance Flutter : un widget par composant, ses couleurs lues dans un `ThemeExtension` généré depuis `tokens.json`.

## Utiliser ce système

- **Pages et maquettes HTML** : charger `tokens.css` puis `components/bundle.css`, poser `class="v-root"` sur le conteneur de l'écran. `bundle.css` contient un repli des tokens du thème sombre au cas où `tokens.css` manquerait.
- **Canvas de design** : copier `tokens.json` et `components/bundle.css` dans `ds/verre/`, puis lier dans chaque artboard `ds/verre/components/bundle.css` (après `tokens.css` s'il a été copié). Aucun script : les composants sont des classes CSS, il n'y a pas de bundle JavaScript.
- **Thème clair** : `data-theme="light"` sur `<html>` ou sur le conteneur (nécessite `tokens.css`).
