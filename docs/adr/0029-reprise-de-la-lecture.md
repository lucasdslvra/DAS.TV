# 0029 — Reprise de la lecture

**Statut** : accepté (10/12/2026)

**Contexte** : depuis US07, le lecteur enregistre la position des films et des épisodes dans `playback_progress` (RG9, ADR 0028). US08 la relit pour deux choses : proposer « Reprendre à 42:10 » ou « Depuis le début », et afficher la rangée « Reprendre » sur l'Accueil, l'écran Films et l'écran Séries. Il fallait trancher ce qui compte comme « entamé », ce que fait une carte de la rangée, et la place d'une série dans la rangée. Décisions de l'utilisateur du 10/12/2026 (« suis tes recommandations »).

**Décision**

- **Contenu entamé** : position d'au moins 30 s (`resumeMinimum`) et inférieure à 90 % de la durée quand elle est connue (`canResume`).
  - La durée retenue est celle du lecteur, sinon celle du fournisseur (`vod_items.duree_s`). Sans durée, 30 s suffisent.
  - La règle regarde la position, pas la mention `vu`. Depuis ADR 0028, `vu` ne se perd plus ; elle ne sert qu'à la coche « Vu » des épisodes. Un film vu puis revu jusqu'à la moitié revient donc dans « Reprendre ».
  - Un contenu fini est enregistré à sa durée entière (ADR 0028) : il quitte la rangée (RG9).
- **Choix de reprise** :
  - Fiche film PC (PC-09) : avancement « 42:10 sur 1 h 44 » dans le hero, boutons « Reprendre à 42:10 » (focus au départ) et « Depuis le début ».
  - Fiche film mobile (MO-09) : « Lecture » ouvre la feuille « Reprendre la lecture ? ».
  - Fiche série (PC-10, MO-10) :
    - Le bouton principal devient « Reprendre S1 · É4 » quand le dernier épisode regardé est entamé, et reprend sans demander. Sinon, « Lecture » du premier épisode pas encore vu, comme en US07.
    - Toucher un épisode entamé de la liste ouvre le choix : dialogue sur PC, feuille sur mobile (`showResumePrompt`).
  - La position passe au lecteur par le paramètre de route `?start=<secondes>`.
  - « Épisode suivant » et la liste « Épisodes » du lecteur partent du début.
- **Rangée « Reprendre »** (`watchResume`) :
  - Contenus entamés des sources actives, du plus récent au plus ancien (`maj_le`), 20 au plus, masquée si vide.
  - Une seule carte par série : son dernier épisode regardé (30 s au moins) s'il est entamé, sinon l'épisode qui le suit, saison suivante comprise (demande de l'utilisateur du 28/12/2026 ; avant, la série quittait la rangée ou montrait un épisode plus ancien encore entamé).
    - L'épisode suivant part du début, sans barre de reprise, ou de sa position s'il est déjà entamé. Déjà vu, il est proposé quand même : c'est le cas d'une série qu'on revoit.
    - Une série quitte la rangée quand son dernier épisode disponible est fini, et y revient si un nouvel épisode apparaît en base. Pour une série Xtream, les épisodes ne sont relus qu'à l'ouverture de la fiche (RG10).
  - Accueil : films et séries, en tête des rangées. Écran Films : films seuls. Écran Séries : séries seules.
  - Sur les écrans Films et Séries, la rangée est masquée pendant une recherche.
  - Sur PC, la rangée et les chips défilent avec la grille (PC-07, PC-08). La grille vide garde la rangée et les chips au-dessus de l'état vide.
  - **Toucher une carte reprend la lecture à la position enregistrée**, sans repasser par la fiche : le nom de la rangée le promet, et PC-04 le fait pour l'épisode.
- **Carte média** (`VMediaCard`, fiche MediaCard) :
  - Image : le fond du film (détails) ou celui de la série, à défaut la vignette de l'épisode, à défaut l'affiche.
  - Méta sur une ligne, que la rangée prend comme hauteur (carte modèle). Avec un texte agrandi, la méta se coupe d'abord et le temps restant garde au plus la moitié de la largeur. Le libellé d'accessibilité dit tout.
  - Temps restant « 18 min restantes », « 1 h 02 restantes », comme le hero de l'Accueil.
- **Affiches** : la grille Films montre la barre de reprise d'un film entamé, lue dans la même page que le film par jointure sur la clé primaire de `playback_progress`.
- **Données** : pas de migration. `playback_progress` et son index `maj_le` datent du schéma v8. `DriftPlaybackProgressRepository` sort de `drift_series_repository.dart` dans son propre fichier.

**Conséquences**

- Un contenu arrêté avant 30 s ne laisse pas de trace visible, même s'il a une position en base.
- La rangée lit toutes les positions avant de garder une carte par série ; l'historique d'un utilisateur reste petit (quelques centaines de lignes au plus).
- Les cartes Films et Séries de l'Accueil disent « 18 min restantes » là où MO-04 et PC-04 écrivent « 18 min » ; écart listé dans `PROGRESS.md`.
