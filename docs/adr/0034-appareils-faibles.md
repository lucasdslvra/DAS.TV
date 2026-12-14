# 0034 — Appareils faibles (Fire TV Stick à 1 Go) et lecture rapide du guide

**Statut** : accepté (14/12/2026)

**Contexte** : sur un Fire TV Stick HD (2024, 1 Go de mémoire vive), l'import du guide d'un fournisseur prend plusieurs minutes. Les animations et le direct saccadent. L'app ne se voit pas sur l'accueil de Fire OS.

Trois causes ont été relevées :

- Le guide passait par le paquet `xml` (`toXmlEvents`, `selectSubtreeEvents`, `toXmlNodes`). Il construisait un arbre complet pour chaque `<programme>`, y compris ceux des chaînes absentes de la source, que l'import jetait ensuite. Chaque élément traversait aussi des flux asynchrones.
- Le verre (`BackdropFilter`) floute à chaque image ce qui est dessous, la vidéo comprise. Les ombres de focus floutées s'animent. Les deux sont coûteux pour le GPU d'une clé TV.
- La mémoire était laissée aux valeurs par défaut : tampons de mpv (150 Mio devant, 50 Mio derrière), cache d'images de Flutter (100 Mo), images de fond TMDB d'origine (jusqu'à 3840 px, soit 33 Mo décodées).

**Décision**

- **Lecteur XMLTV écrit à la main** (`XmltvScanner`), qui remplace l'API événementielle de `xml` exigée par la spec § Stack (écart validé le 14/12/2026). Il lit par morceaux et ne reconnaît que `<channel>` et `<programme>`. Il lit `channel`, `start` et `stop` d'un programme, puis demande au filtre de l'import (chaîne voulue et fenêtre RG5). Un programme refusé est sauté jusqu'à `</programme>` sans autre analyse. Les entités, le CDATA, les commentaires, les préfixes et les enfants directs (`title`, `desc`, `category`, `icon`) se lisent comme avant. Une fin de texte au milieu d'un élément, ou sans `</tv>`, lève `XmltvFormatException` après les éléments lus. Mesure sur PC (guide fictif de 145 Mo, 10 % gardés) : 4,4 s avant, 0,65 s après ; le décodage UTF-8 seul prend 0,23 s. Le paquet `xml` reste dans les dépendances (test du manifeste Android).
- **Appareil faible** : 1,5 Go de mémoire vive au plus, ou `ActivityManager.isLowRamDevice`. Méthode `isLowEndDevice` du canal `dastv/device` ; `--dart-define=DASTV_LOW_END=true` sur PC. Lu une fois par `bootstrap` (`lowEndDeviceProvider`).
- **Effets réduits, sur les appareils faibles seulement** (écart à la charte validé le 14/12/2026) : `VerreTheme.reduced()` met les flous à 0 et retire les ombres floutées. Il garde le liseré du focus (ombre sans flou), l'agrandissement et les durées. Sans flou, `VGlass` ne pose pas de `BackdropFilter` et prend `glass-strong` pour garder le texte lisible sur une image ou une vidéo. Aucun widget ne teste lui-même l'appareil : tout passe par `context.verre`.
- **Mémoire, sur les appareils faibles** :
  - mpv : `demuxer-max-bytes` 32 Mio, `demuxer-max-back-bytes` 8 Mio et les réglages du profil `fast` de mpv (`scale` et `dscale` bilinéaires, ni dithering ni calcul HDR) ;
  - cache des images décodées à 40 Mo ;
  - images de fond TMDB demandées en `w1280`.
- **Partout** : images de fond décodées au plus grand côté de l'écran ; miniatures (épisode, « Ensuite », aperçu du Guide TV) décodées à leur taille affichée (`ResizeImage`).
- **Décodeur vidéo** : media_kit choisit `hwdec=auto-safe` avec `vo=gpu`. Le décodeur réellement pris (`hwdec-current`) est journalisé à chaque vidéo, pour vérifier sur l'appareil avant de toucher à ce choix.
- **Bannière** : PNG de 320 × 180 px (`drawable-xhdpi/tv_banner.png`), générée par `tool/gen_icons.dart`. Elle remplace la `layer-list` vectorielle de l'ADR 0030, car le lanceur Fire TV attend une image. Fire OS ne place jamais sur l'accueil une app installée hors Appstore : l'utilisateur l'épingle depuis la bibliothèque d'apps.

**Conséquences**

- Sur un appareil faible, le verre n'est plus dépoli : il devient un panneau sombre presque opaque. Les autres appareils ne changent pas.
- Le lecteur XMLTV est propre à l'app : tout nouveau besoin du format (autre enfant de `<programme>`) s'y ajoute à la main.
- Les mesures sur le Fire TV Stick (durée de l'import, fluidité, décodeur) restent à faire à la main.
