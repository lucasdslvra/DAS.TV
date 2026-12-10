# 0028 — Séries : schéma, regroupement des épisodes et progression

**Statut** : accepté (10/12/2026)

**Contexte** : US07 affiche les séries et enchaîne les épisodes. Les épisodes sont déjà en base depuis US06 (`vod_items`, type épisode). Ils restaient masqués. Il faut maintenant une table des séries, une progression de lecture (RG9) et une règle pour ranger les épisodes M3U dont le nom ne suit pas RG8. Décisions de l'utilisateur du 10/12/2026 (« fais tes recommandations ») :

- épisode M3U sans motif : rangé par nom, puis par groupe ;
- playlist M3U d'un serveur Xtream : complétée par `get_series` et `get_series_info` ;
- réglage « Épisode suivant automatique », activé par défaut ;
- carte « Épisode suivant » à la fin de l'épisode ;
- fiche réduite à « Vu » et « Lecture S1 · É5 » (la reprise est pour US08) ;
- chips de l'écran Séries calqués sur ceux des Films, sans Genre ni Année.

**Décision**

- **Schéma v8** (migration `addSeriesAndProgress`, SQL figé) :
  - `series` : colonnes de la spec, plus `id_xtream`, `titre_normalise`, `fond`, `casting`, `annee`, `note`, `genres`, `ajoute_le` et `position`. Index unique `(source_id, id_fournisseur)` et index `series_latest (ajoute_le DESC, source_id, position)` pour « Ajoutés récemment » et « Toutes ».
  - `id_fournisseur` est la clé stable de la série :
    - Xtream : le `series_id`.
    - M3U : `m3u:` suivi du titre normalisé.
    - Le favori d'une série pointe vers `(source_id, 'series:' || id_fournisseur)` dans `favorites`, jamais vers l'id interne.
    - `id_xtream` porte le `series_id` Xtream, aussi pour une playlist M3U d'un serveur Xtream, sans changer la clé du favori.
  - `playback_progress` : clé `(source_id, stream_url)` au lieu de `content_key`, comme les favoris et `vod_details` (ADR 0002, 0027), et index `maj_le` pour la rangée « Reprendre » d'US08.
- **Rafraîchissement** :
  - Les séries sont mises à jour sur place par `(source_id, id_fournisseur)`. Les ids internes restent stables, et avec eux les épisodes Xtream déjà chargés.
  - Une valeur absente du catalogue ne remplace pas celle de la base.
  - Une série disparue part avec ses épisodes.
  - Une série M3U voit ses épisodes remplacés en bloc, par lots de 500.
  - Une série nouvelle prend la date du rafraîchissement, sauf au premier import (comme les films, ADR 0027).
- **Épisodes M3U (RG8)** :
  - Nom au motif `S01E02` ou `1x02` : la série est le texte avant le motif, le titre celui d'après.
  - Sans motif, l'épisode va dans la série du même nom si elle existe ; sinon dans celle qui porte le `group-title` sans son préfixe (« Séries | Les Veilleurs » → « Les Veilleurs ») ; sinon dans une série à son propre nom. Il est rangé en saison 1 et numéroté dans l'ordre de la playlist.
  - Deux noms qui ne diffèrent que par la casse ou les accents forment une seule série.
  - Une source qui n'a que des films ou des séries est acceptée : le refus « films et séries seulement » d'US06 disparaît.
- **Xtream** :
  - À l'import : `get_series_categories` et `get_series` après les films. Un échec garde les chaînes et les films.
  - À l'ouverture de la fiche, `get_series_info` charge les détails et les épisodes, gardés 7 jours (RG10). Les URL sont stockées sans identifiants (`/series/{id}.{ext}`) et reconstruites à la lecture.
  - Une playlist M3U d'un serveur Xtream est rapprochée après l'import par nom (sans l'année finale) avec `get_series`. L'affiche du fournisseur remplace alors celle de la playlist, qui n'est que le logo du premier épisode : chez un fournisseur réel, une image de l'épisode recadrée en portrait, floue (10/12/2026). `get_series_info` fait de même à l'ouverture de la fiche. `get_series_info` ne fait que compléter ses épisodes, retrouvés par numéro de flux : titre, saison, numéro, vignette, durée et résumé. L'URL de la playlist reste celle du fournisseur.
- **Progression (RG9)** :
  - Le lecteur enregistre la position toutes les 10 s, quand l'épisode ou le film se termine (durée entière), quand on change d'épisode et à la fermeture. Une position inchangée n'est pas réécrite.
  - « Vu » s'acquiert à 90 % et ne se perd plus : revoir le début d'un épisode vu le laisse vu.
- **Épisode suivant** :
  - La carte `VUpNext` apparaît 10 s avant la fin de l'épisode, avec les secondes qui restent ; à la fin, l'épisode suivant (ordre saison puis numéro) démarre aussitôt (demande du 10/12/2026). Elle propose aussi « Lire maintenant » et « Annuler », et Échap l'annule. Annulée, elle ne revient pas, et la fin ramène à la fiche ; un retour en arrière avant les 10 dernières secondes la retire. Durée inconnue : la carte attend la fin, puis compte 10 s.
  - Sans épisode suivant, ou si le réglage est désactivé, le lecteur revient à la fiche.
  - Un bouton « Épisodes » du lecteur liste les épisodes de la saison en cours.
- **Vues récemment** (demande du 10/12/2026) : rubrique `MovieSection.watched`, les séries dont un épisode a une position enregistrée, la dernière regardée d'abord (`MAX(maj_le)` de `playback_progress`). Chip après « Favoris » sur l'écran Séries, seulement s'il y en a une. Les films savent lire la rubrique, mais l'écran Films ne la propose pas : la rangée « Reprendre » arrive avec US08.
- **Navigation** : la section Séries s'affiche sur PC si une source active a des séries. Sur mobile, Films et Séries partagent l'onglet Vidéothèque avec un segment Films / Séries (MO-07). La Recherche ajoute un chip Séries et une section « Films et séries ».

**Conséquences**

- La spec garde `content_key` pour `playback_progress` : la clé source + URL est à y reporter à la prochaine révision.
- Le regroupement sans motif peut réunir dans une même série des épisodes qui n'en font pas partie, si la playlist donne à des contenus différents le même nom de série dans `group-title`. Les noms à motif restent la règle sûre.
- Le rapprochement par nom avec `get_series` peut manquer une série dont le titre diffère entre la playlist et l'API. Elle garde alors seulement ce que la playlist donne.
