# T11 — Fire TV et appareils à 1 Go

**Jalon** : J4 · **Version** : v2 · **Priorité** : P1 · **Statut** : En revue

## Récit

Tâche technique, ouverte le 14/12/2026 après un essai sur un Fire TV Stick HD (2024, 1 Go de mémoire vive) :

- l'import du guide est très long ;
- les animations saccadent, et le direct aussi ;
- l'app n'apparaît ni sur l'écran d'accueil ni dans les apps récentes : il faut passer par la bibliothèque d'apps.

L'app doit rester fluide sur ces appareils. Elle doit aussi importer un guide de fournisseur en un temps raisonnable et s'afficher correctement dans le lanceur Fire TV.

## Critères d'acceptation

- [x] La lecture d'un guide XMLTV saute, sans les analyser, les programmes des chaînes absentes de la source et ceux qui sortent de la fenêtre RG5. Sur un guide fictif de 145 Mo (2 000 chaînes, 200 000 programmes, 10 % gardés), la lecture passe de 4,4 s à 0,65 s sur PC.
- [x] Le résultat de l'import est le même qu'avant : entités, CDATA, préfixes, `<icon>` enfant direct seulement, programme sans fin ou à l'horaire illisible, fichier tronqué (ce qui précède est gardé), fichier qui n'est pas du XMLTV (échec).
- [x] L'app reconnaît un appareil faible : 1,5 Go de mémoire vive au plus, ou déclaré « peu de mémoire » par Android. Sur PC, `--dart-define=DASTV_LOW_END=true` simule ce mode.
- [x] Sur un appareil faible, le thème Verre réduit ses effets :
  - les panneaux en verre ne floutent plus l'arrière-plan et prennent le fond `glass-strong` ;
  - les ombres floutées disparaissent ; le liseré du focus, l'agrandissement et les durées restent.
- [x] Sur un appareil faible, le lecteur :
  - plafonne sa mémoire tampon à 32 Mio devant et 8 Mio derrière ;
  - prend le profil rapide de mpv (mise à l'échelle bilinéaire, sans dithering) ;
  - garde en mémoire 40 Mo d'images décodées au plus ;
  - demande les images de fond TMDB en `w1280` au lieu de l'original.
- [x] Partout, les images de fond (hero, fiches) sont décodées à la taille de l'écran, et les miniatures (épisode, « Ensuite », aperçu du Guide TV) à leur taille affichée.
- [x] Le décodeur vidéo réellement utilisé (matériel ou logiciel) apparaît dans le journal à chaque vidéo, lisible par `adb logcat`.
- [x] La bannière du lanceur Android TV et Fire TV est une image PNG de 320 × 180 px, générée par `tool/gen_icons.dart`.

## Règles de gestion

Aucune RG nouvelle. RG5 (fenêtre du guide) s'applique désormais avant l'analyse des programmes. Spec § Stack : « `xml` (API événementielle) » pour le guide, remplacé par un lecteur écrit à la main (écart validé le 14/12/2026).

## Écrans et composants

Aucun écran nouveau. `VGlass` (aide interne) et le thème `VerreTheme` portent les effets réduits ; `VEpisode` et `VUpNext` décodent leur miniature à sa taille.

## Données

Aucune table, aucune migration.

## Notes techniques

- Lecteur : `XmltvScanner` (`features/epg/data/xmltv_parser.dart`). Il lit le texte par morceaux, ne reconnaît que `<channel>` et `<programme>` et traverse les autres balises. Le filtre `keepProgramme(chaîne, début, fin)` est consulté pendant le parcours, qui est paresseux : une chaîne retenue juste avant un programme compte déjà. `parseXmltvTime` est lu à la main, sans expression régulière.
- Détection : méthode `isLowEndDevice` du canal `dastv/device` (`ActivityManager.isLowRamDevice`, `MemoryInfo.totalMem`), lue par `bootstrap`. Elle alimente `lowEndDeviceProvider` et `DastvApp.reducedEffects`.
- Effets : `VerreTheme.reduced()` et `buildVerreTheme(reducedEffects:)`, sans valeur en dur (flous à 0, ombres sans flou, `glass-strong` existant).
- Lanceur : Fire OS n'ajoute jamais une app installée hors Appstore à l'accueil ni aux récents. On l'y épingle depuis la bibliothèque d'apps : bouton Menu, puis « Déplacer » ou « Ajouter à l'accueil ».
- Détail dans [ADR 0034](../adr/0034-appareils-faibles.md).

## Hors périmètre

- Décodage vidéo sans copie (`hwdec=mediacodec` direct) : à envisager seulement si le journal montre `mediacodec-copy` ou un décodage logiciel sur le Fire TV Stick (« À traiter »).
- Mesures sur l'appareil : à faire à la main (« À traiter »).

## Tests prévus

| Critère | Test |
| --- | --- |
| Programmes sautés, filtre au fil du parcours, mesures | `test/features/epg/data/xmltv_parser_test.dart` (groupe XmltvScanner) |
| Même résultat qu'avant | `xmltv_parser_test.dart` (morceaux de 1 à 1 000 caractères, CDATA, entités, préfixes, enfants directs, racine non refermée), `epg_import_test.dart`, `default_guide_import_test.dart` |
| Appareil faible reconnu | `test/core/design/layout/tv_detection_test.dart` (groupe Appareil faible) |
| Effets réduits | `test/core/design/theme/verre_theme_test.dart`, `test/core/design/widgets/src/v_glass_test.dart` |
| Lecteur, cache, fonds | `test/features/player/data/low_end_mpv_test.dart`, `test/features/vod/domain/poster_url_test.dart`, `test/features/vod/presentation/poster_image_test.dart` |
| Images décodées à leur taille | `test/core/design/layout/image_sizing_test.dart`, `test/core/design/widgets/v_episode_test.dart` |
| Bannière PNG | `test/android/manifest_test.dart` |
