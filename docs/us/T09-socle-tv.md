# T09 — Socle TV

**Jalon** : J4 · **Version** : v2 · **Priorité** : P2 · **Statut** : En revue

## Récit

Tâche technique : faire tourner l'app sur Android TV et Fire TV avec la télécommande seule. L'app reconnaît une TV, s'affiche à l'échelle 10 pieds des maquettes TV, se parcourt à la croix directionnelle, et ses widgets prennent les tailles et le focus `.v-tv` de la charte. Les écrans gardent leur mise en page PC, agrandie, en attendant leurs mises en page TV propres ; US09 et US10 s'appuient sur ce socle.

## Critères d'acceptation

- [x] Sur Android TV et sur Fire TV, l'app démarre en `FormFactor.tv` ; un téléphone, une tablette et un PC restent en mobile ou en PC. Sur PC, `--dart-define=DASTV_FORM_FACTOR=tv` force la TV pour les essais.
- [x] L'app apparaît dans le lanceur Android TV et dans celui de Fire TV, avec une bannière, et s'installe sur un appareil sans écran tactile. Un seul APK sert aux téléphones et aux TV.
- [x] En TV, l'interface est dessinée sur une surface logique de 1920×1080, mise à l'échelle de l'écran (720p, 1080p, 4K), pour reprendre les tailles en pixels des maquettes TV. Les marges de sécurité sont de 96 px sur les côtés (`space-tv`) et de 54 px en haut et en bas.
- [x] Télécommande : la croix déplace le focus vers l'élément voisin dans la direction appuyée, OK active l'élément focalisé, Retour ferme la surcouche ouverte (dialogue, feuille, panneau) puis revient à l'écran précédent ; Retour sur l'écran d'accueil quitte l'app.
- [x] Toujours un élément focalisé : chaque écran donne le focus à un élément dès son ouverture ; si l'élément focalisé disparaît, le focus passe à un voisin ; au retour sur un écran, le focus revient sur le dernier élément focalisé (fiche Focus TV).
- [x] Chaque écran existant se parcourt entièrement à la croix, sans élément inatteignable ni impasse. Dans une rangée ou une liste, le défilement suit le focus et cale la rangée sur l'élément focalisé (charte : pas de défilement libre).
- [x] Les touches lecture/pause, avance rapide et retour rapide de la télécommande agissent dans les lecteurs comme Espace, → et ←.
- [x] Les widgets existants prennent leurs tailles `.v-tv` (`components/bundle.css`) et leur focus TV (fiche Focus TV) : blanc inversé pour les boutons, boutons icône, onglets de la pilule, chips, lignes de chaîne, lignes de réglages, options du panneau et cellules du guide ; agrandissement, ombre et liseré blanc de 4 px pour les cartes, affiches, cartes source et épisodes ; voile blanc à 20 % sur l'élément sélectionné non focalisé (onglet courant, chip actif).
- [x] La galerie `/dev/gallery` montre chaque widget en TV, au repos et focalisé.

## Règles de gestion

Aucune RG de la spec. Spec : « l'architecture doit déjà permettre une navigation au focus (D-pad) sans réécrire les écrans » ; « les widgets interactifs passent par `FocusTraversalGroup` ». Règles design de CLAUDE.md : focus visible, sombre seul sur TV, aucune valeur en dur. Charte : « Adapter aux écrans » et « TV : ce qui change vraiment ».

## Écrans et composants

| Plateforme | Maquette | Composants (fiches) |
| --- | --- | --- |
| PC | — | — |
| Mobile | — | — |
| TV | Toutes les maquettes `docs/design/screens/tv/` pour les tailles et le focus ; aucune mise en page d'écran reprise ici | TvFocus, bloc `.v-tv` de `bundle.css` appliqué aux widgets existants (Button, IconButton, NavPill, Chips, Badge, Progress, ChannelLogo, Rail, MediaCard, Poster, Hero, ChannelRow, EpgGrid, PlayerControls, OptionsPanel, UpNext, SettingsGroup, Toggle, Field, SourceCard, Toast, EmptyState, Episode) |

## Données

Aucune.

## Notes techniques

- Détection, côté Android, par un canal de plateforme dans `MainActivity` (sans dépendance) : fonction système `android.software.leanback`, mode d'interface `UI_MODE_TYPE_TELEVISION`, fonction `amazon.hardware.fire_tv` pour Fire TV. Lue une fois au démarrage, avant le premier écran.
- Manifeste : catégorie `LEANBACK_LAUNCHER`, `android:banner` (320×180), `uses-feature` `android.software.leanback` et `android.hardware.touchscreen` en `required="false"`.
- Échelle : sur une TV 1080p, Android annonce en général 960×540 dp ; les tailles en px des maquettes (bouton 68 px, carte 420 px) y seraient deux fois trop grandes. La surface logique de 1920×1080 évite de recalculer chaque taille. Décision à consigner dans un ADR.
- Flutter associe déjà la croix à `DirectionalFocusIntent` et OK (`select`) à `ActivateIntent` ; `VFocusable` répond déjà à OK.
- Tailles des composants reprises de `bundle.css` dans `verre_metrics.dart` (ADR 0006), pas dans `tokens.json`.
- `tokens.json` n'avait pas de style `tv-headline` (30/38, graisse 600), que `bundle.css` définit : ajouté (accord du 13/12/2026).

### Décisions (13/12/2026)

- Bannière : icône de l'app sur fond `bg`, sans texte, en `layer-list` vectoriel.
- `tv-headline` ajouté à `tokens.json`.
- Tailles de `bundle.css` suivies, même sous 24 px (badges, métadonnées).
- Retour depuis un onglet : d'abord l'Accueil, puis sortie de l'app.
- Détail dans [ADR 0030](../adr/0030-socle-tv.md).

## Hors périmètre

- Mises en page TV propres à chaque écran (Accueil plein écran TV-04, Direct en rangées TV-05, Guide avec aperçu TV-06, Films et Séries TV-07 et TV-08, fiches TV-09 et TV-10, lecteurs TV-11 et TV-12, Recherche avec clavier TV-13, Réglages à deux volets TV-14, Sources TV-03) : T10.
- Écrans Bienvenue et Ajout de source TV (TV-01, TV-02), `VTvPairing`, `VTvKeyboard` : US09.
- Lancement sur la dernière chaîne : US10.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Détection TV, forçage sur PC | unitaire (canal de plateforme simulé : leanback, Fire TV, téléphone) | `test/core/design/layout/tv_detection_test.dart` |
| Lanceur, bannière, tactile non requis | unitaire (lecture du manifeste) + essai à la main sur émulateur Android TV | `test/android/manifest_test.dart` |
| Surface 1920×1080 mise à l'échelle | widget (écrans 1280×720, 1920×1080 et 3840×2160) | `test/core/design/layout/tv_viewport_test.dart` |
| Croix, OK, Retour | widget (touches simulées) | `test/app/tv_navigation_test.dart` |
| Toujours un élément focalisé | widget (ouverture, disparition, retour) | `test/core/design/layout/tv_focus_keeper_test.dart`, `test/app/tv_navigation_test.dart` |
| Chaque écran parcourable à la croix | widget (14 écrans : Accueil, Direct, Guide, Recherche, Réglages, Sources, Ajouter et Modifier une source, Rapports de plantage, Bienvenue, Films, Séries et leurs fiches ; les lecteurs prennent la croix pour leurs commandes) | `test/app/tv_screens_traversal_test.dart` |
| Touches média des lecteurs, Retour sur un panneau | widget (`PlayerService` factice) | `test/features/player/presentation/live_player_screen_test.dart`, `vod_controls_test.dart` |
| La croix sort d'un champ texte | widget | `test/core/design/widgets/v_tv_text_keys_test.dart` |
| Tailles et focus `.v-tv` des widgets | widget, dans les fichiers existants `test/core/design/widgets/v_*_test.dart` | `test/core/design/widgets/` |
| Galerie TV | widget | `test/core/design/gallery/gallery_route_test.dart` |
