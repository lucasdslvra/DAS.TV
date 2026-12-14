# 0032 — Écrans TV

**Statut** : accepté (14/12/2026)

**Contexte** : T09 a posé le socle TV (détection, surface 1920 × 1080, télécommande, tailles `.v-tv` des widgets, ADR 0030). Les écrans gardaient leur mise en page PC agrandie. T10 donne à chacun sa mise en page TV d'après les maquettes TV-03 à TV-14, dans le même fichier que les variantes PC et mobile. Décisions de l'utilisateur du 13/12/2026, prises sur les recommandations du plan :
- Direct en catégories sur deux colonnes, puis chaînes comme sur PC (écart à TV-05) ;
- Films et Séries en grille filtrée par les chips (et non une rangée par catégorie) ;
- boutons du lecteur direct dans le bandeau ouvert par OK ;
- pas de champ de recherche ni de pilule au niveau 2 de Direct.

**Décision**

- **Focus de départ et calage** (`core/design/layout/`) :
  - `VTvInitialFocus` donne le focus au premier élément de son sous-arbre quand les données arrivent après la première image : l'`autofocus` seul perd contre `VTvFocusKeeper`, qui a déjà focalisé la pilule ou le bouton Retour.
  - `VTvRowSnap` cale une rangée (ou une ligne d'affiches) sous la marge sûre de 54 px quand l'un de ses éléments prend le focus. La dernière rangée réserve la hauteur de l'écran pour pouvoir se caler elle aussi.
  - `VRail` ne fait défiler que sa propre liste horizontale : `Scrollable.ensureVisible` faisait aussi défiler la page et contrariait le calage.
  - `keepVerticalFocusIn` garde ↑/↓ dans un volet de détail (Réglages, Sources). Sans lui, ↓ sur la dernière ligne sautait dans la colonne de gauche et changeait de catégorie.
- **Direct** : `/live` affiche les catégories (Favoris, Toutes les chaînes, groupes, Sans groupe) en `VSettingsRow.link` sur deux colonnes, avec leur nombre de chaînes. Le nombre vient d'une requête `GROUP BY` (`watchGroupCounts`). OK pousse `/live/channels?filter=…`, qui reprend la liste et l'aperçu du PC sans chips ni recherche. Retour revient à la catégorie quittée : chaque route garde son focus. Depuis le 14/12/2026, le PC suit le même parcours, en tailles PC, avec un bouton rond « < » au niveau 2 ; le mobile garde les chips.
- **Guide** : aperçu du programme focalisé en haut, 2 h et 6 chaînes. Les cellules gardent leur hauteur de texte et prennent la place libre en marge. Le filtre des chaînes passe par un bouton et une boîte de dialogue. Un bouton rond « < » à gauche des jours ramène à l'Accueil, comme Retour.
- **Films et Séries** : chips, puis grille d'affiches de 220 px (7 par ligne en 1920). Sur Films, les chips sont rognés à droite, avant les filtres Genre et Année, et ne passent plus dessous. Chaque ligne se cale comme une rangée. La pagination de la grille reste celle du PC. Fiche film : hero plein écran, Réalisation et Avec en bas, « Dans la même catégorie » sous la ligne de flottaison. Fiche série : infos, Reprendre et favori en haut, puis saisons en chips et épisodes en dessous, qui dépassent du bas de l'écran (demande du 14/12/2026, la maquette met les épisodes à droite). ↑/↓ passent d'une ligne à l'autre ; les saisons se calent en haut.
- **Images des fiches** : l'image de fond d'une fiche film ou série, et les miniatures de ses épisodes, sont téléchargées en priorité. Elle passe devant les affiches de la grille encore en attente et peut ouvrir 2 connexions de plus que la limite du serveur (`ImageDiskCache.priorityExtra`).
- **Lecteur direct (TV-11)** :
  - OK ou → montrent le bandeau et donnent le focus à son premier bouton. Audio et sous-titres, Guide et Favori tiennent sur une ligne, que ←/→ parcourent. Pas de bouton Pause : la touche lecture/pause de la télécommande suffit.
  - ↑/↓ zappent toujours. Sans bouton focalisé, un bandeau minimal (le transport seul, `VPlayerControls.minimal`) reste 3 s.
  - ← sur l'image ouvre la liste des chaînes de la file de zapping (`VTvChannelPanel`), centrée sur la chaîne en cours. OK la lance, → ou Retour la ferment.
  - Ni bouton de fermeture ni boutons de zapping à l'écran.
  - Sur TV, les commandes masquées sont exclues du focus.
- **Lecteur VOD (TV-12)** : sans bouton de fermeture ni de transport. ←/→ reculent ou avancent de 10 s, OK met en pause, ↑ mène à « Audio et sous-titres » (bouton texte), ↓ cache les commandes ou les montre (sur tous les formats, demande du 14/12/2026). Une aide rappelle les touches sous la barre de temps.
- **Recherche (TV-13)** :
  - Saisie affichée, sans champ éditable : il ouvrirait le clavier du système.
  - `VTvKeyboard` gagne une disposition `search` : lettres, ⌫, 123, Espace, Effacer, apostrophe.
  - Résultats en rangées : programmes et chaînes en `VMediaCard` de 440 px, avec le logo de la chaîne quand il n'y a pas d'image et le badge DIRECT ; films et séries en `VPoster`. Pas de chips.
- **Réglages (TV-14)** :
  - Volet de gauche : Sources, Contenu, Lecture, Langue, Stockage, Confidentialité, À propos, avec une valeur courte. Sources ouvre l'écran Sources.
  - Volet de droite : le groupe de la catégorie focalisée.
  - → ou OK entrent dans le détail par sa première ligne, ← revient à la catégorie.
- **Sources (TV-03)** :
  - Liste de `VSourceCard.row` focalisables (`onPressed`, `selected`), puis « Ajouter une source ».
  - Panneau de 760 px : compte, expiration, mise à jour en cours, « Rafraîchir maintenant », « Source active », « Modifier la source », « Supprimer la source ».
  - Bouton rond « < » à la place de la légende « Réglages ».
- **Widgets** : `VTvChannelPanel` (nouveau, galerie). Autres paramètres ajoutés :
  - `VHero` : `contentBottom`, `fadeHeight` ;
  - `VMediaCard` : `width`, `placeholder`, `badge` ;
  - `VEpgCell` : `onFocused`, `focusNode` ; `VEpgGrid` : `visibleRows` ;
  - `VChannelRow` : `autofocus`, `focusNode` ;
  - `VSettingsRow.link` : `current`, `autofocus` ;
  - `VSourceCard.row` : `onPressed`, `selected`, `focusNode` ;
  - `VPlayerControls` : `minimal`, `transportStart` ;
  - `VTvKeyboard` : `layout`.

  Les tailles des maquettes TV sont regroupées dans `VerreMetrics` (section « Écrans TV (T10) »).

**Conséquences**

- Chaque écran garde un seul fichier ; la variante TV est une méthode ou un widget privé du même fichier.
- Le parcours à la croix de chaque écran reste vérifié par `tv_screens_traversal_test`, niveau 2 de Direct compris.
- Hors périmètre, notés dans `PROGRESS.md` :
  - vignette d'aperçu pendant l'avance rapide et « OK : reprendre à 52:30 » (TV-12) ;
  - touche ✱ pour les favoris (TV-06) ;
  - ligne Audio de TV-09 ;
  - écran Modifier une source en TV.
