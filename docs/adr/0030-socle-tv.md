# 0030 — Socle TV

**Statut** : accepté (13/12/2026)

**Contexte** : le jalon 4 porte l'app sur Android TV et Fire TV. Jusqu'ici, `FormFactor.tv` n'était qu'injecté (`VerreLayout`, ADR 0006) pour la galerie et les tests. T09 doit reconnaître une TV, afficher les tailles des maquettes TV et permettre de tout faire à la télécommande. Les mises en page propres à chaque écran viennent ensuite (T10). Décisions de l'utilisateur du 13/12/2026 : bannière selon la recommandation, `tv-headline` ajouté à `tokens.json`, tailles de `bundle.css` suivies même sous 24 px, Retour d'un onglet vers l'Accueil puis sortie de l'app.

**Décision**

- **Détection** :
  - `MainActivity` répond à `isTelevision` sur le canal `dastv/device`. Une TV est un appareil qui a la fonction `android.software.leanback` ou `amazon.hardware.fire_tv` (Fire TV), ou dont le mode d'interface est `UI_MODE_TYPE_TELEVISION`.
  - `detectTelevision` est lu une fois dans `main.dart` et passé à `DastvApp(isTv:)`. Pas de dépendance ajoutée.
  - Hors Android, ce n'est jamais une TV. Pour les essais sur PC, `--dart-define=DASTV_FORM_FACTOR=tv` force la TV.
- **Un seul APK** :
  - Le manifeste ajoute la catégorie `LEANBACK_LAUNCHER` et une bannière.
  - `android.software.leanback` et `android.hardware.touchscreen` y sont déclarés facultatifs.
  - La bannière (`drawable/tv_banner.xml`) est un `layer-list` vectoriel : fond `bg` et avant-plan de l'icône adaptative (`tool/gen_icons.dart`). Elle ne porte pas de texte et n'ajoute aucun binaire. Remplacée par une PNG de 320 × 180 px depuis T11 (ADR 0034).
- **Surface de 1920 × 1080** (`VTvViewport`) :
  - Sur TV, toute l'app (dialogues compris) est dessinée sur une surface logique de 1920 × 1080, mise à l'échelle de l'écran. Un écran d'un autre rapport garde des bandes `bg`.
  - Android annonce une TV 1080p à 960 × 540 dp : sans la surface, les tailles en pixels des maquettes (bouton de 68 px, carte de 420 px) y seraient deux fois trop grandes, et il faudrait recalculer chaque valeur de `bundle.css`.
  - Les marges système sont remises à zéro : les marges de sécurité de la charte (96 × 54 px) les remplacent.
- **Thème** : sombre forcé sur TV (`themeMode`), quel que soit le réglage.
- **Télécommande** :
  - Flutter associe déjà la croix au focus directionnel et OK (`select`) à `ActivateIntent`, auquel `VFocusable` répond.
  - `VTvFocusKeeper` garde toujours un élément focalisé. À l'ouverture d'un écran, il focalise son premier élément dans l'ordre de lecture. Quand l'élément focalisé disparaît, il passe au plus proche dans la même portée. Le retour sur un écran rend déjà le focus à son dernier élément (portée de la route).
  - Retour ferme d'abord la surcouche ouverte : les dialogues et feuilles sont des routes, et les panneaux des lecteurs passent par un `PopScope`. Ensuite, Retour ramène d'un onglet à l'Accueil (`MainShell`), puis quitte l'app.
  - Dans les rangées (`VRail`), la carte focalisée est calée contre la marge de gauche (charte : pas de défilement libre).
  - Un champ texte d'une ligne rend ↑/↓ à la croix, ainsi que ←/→ quand le curseur est au bout du texte (`VTvTextKeys`). Sinon, la télécommande ne pourrait plus en sortir.
  - Lecteurs : lecture/pause partout ; chaîne +/− pour zapper dans le direct ; avance et retour rapides de ±10 s en VOD.
- **Tailles et focus des widgets** :
  - Les valeurs du bloc `.v-tv` de `bundle.css` sont regroupées dans `VerreMetrics` avec le suffixe `Tv`, comme les autres tailles de composants (ADR 0006).
  - Chaque widget choisit ses tailles d'après `FormFactor.of(context)`.
  - Focus TV : blanc inversé (boutons, chips, lignes, cellules, options) ou agrandissement avec un liseré blanc de 4 px (cartes, affiches, cartes source, épisodes). L'élément sélectionné non focalisé prend un voile blanc à 20 %.
  - `tv-headline` (30/38, 600) rejoint `tokens.json`.
  - Les tailles sous 24 px de `bundle.css` (badges, métadonnées) sont gardées telles quelles.

**Conséquences**

- Les écrans gardent leur mise en page PC, agrandie, jusqu'à T10 ; ils se parcourent déjà entièrement à la croix (test `tv_screens_traversal_test`).
- Le focus initial d'un écran est son premier élément dans l'ordre de lecture (souvent la pilule). T10 choisira un meilleur point de départ par écran.
- La bannière sans texte peut être remplacée par une version avec le nom si une maquette en donne une.
- Essais à la main sur un émulateur Android TV et un Fire TV en dette (« À traiter » de `PROGRESS.md`).
