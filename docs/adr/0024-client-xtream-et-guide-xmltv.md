# 0024 — Client Xtream, URL reconstruites à la lecture, guide XMLTV par source

**Statut** : accepté (06/12/2026)

**Contexte** : US05 ajoute les comptes Xtream Codes. Les URL de flux contiennent l'identifiant et le mot de passe, qui ne vont qu'au coffre (RG6). L'ADR 0002 fixe déjà le principe : URL stockées sans identifiants. US05 doit aussi récupérer le guide par `xmltv.php`, avec la même chaîne de parsing XMLTV qu'US04, qui n'est pas encore faite (option A, validée le 06/12/2026).

**Décision**

- **Client** : `XtreamApi` (`features/sources/data/`) passe par `NetworkClient` : compte (`player_api.php` sans `action`), `get_live_categories`, `get_live_streams` lu en octets avec progression. Une réponse qui n'est pas du JSON donne `notXtream`. `auth` différent de 1, 401 ou 403 donnent `rejected`. Le message du serveur est masqué (`maskSecrets` sur le mot de passe et l'identifiant) et tronqué à 300 caractères. `exp_date` est lu en secondes Unix UTC.
- **Serveur saisi** : `normalizeXtreamServer` ajoute `http://` s'il manque. Il retire `user:pass@`, `player_api.php`, `get.php`, `xmltv.php` et `panel_api.php`, ainsi que les paramètres, le fragment et la barre finale, mais garde un chemin de base. `sources.url` contient cette adresse, sans identifiants.
- **Import des chaînes** : le catalogue devient une `M3uPlaylist` (`prepareXtreamCatalog`), puis passe par l'import M3U (`DriftPlaylistImporter.run` : transaction unique, lots de 500, isolate au-delà de 200 Kio). Un `stream_id` qui n'est pas composé de chiffres est ignoré. URL stockée : `/live/{stream_id}.{ext}`. L'extension vaut `ts`, ou `m3u8` si le compte n'autorise que celle-ci. Elle est fixée à l'import. `tv_archive_duration` remplit `catchup_jours`. Les identifiants sont écrits au coffre après l'insertion. Si l'écriture échoue, la source est supprimée (`vault`).
- **Compte** : colonnes `statut_compte`, `expire_le` (UTC) et `connexions_max` sur `sources` (migration v3 → v4), relues à chaque rafraîchissement.
- **Lecture** : interface `StreamLocator` du domaine `channels`. `SourceStreamLocator` (`features/sources/data/`) rend telle quelle une URL absolue (M3U). Pour une URL relative, il relit la source et le coffre à chaque ouverture et insère l'identifiant et le mot de passe après le premier segment (`/live/{user}/{pass}/{id}.ts`). Sans identifiants, il lève `credentialsMissing` : le lecteur affiche un échec, sans « Réessayer ». Un compteur de génération du contrôleur ignore une localisation dépassée par un zapping.
- **Guide** : tables `epg_channels` (`source_id` nullable : NULL = EPG public d'US04 ; index unique `(ifnull(source_id, 0), tvg_id)`) et `programmes` (UTC). Le guide est téléchargé en flux vers un fichier temporaire. gzip est détecté par ses deux premiers octets. Le parsing passe par l'API événementielle de `xml` dans `computeWithDatabase`. Les insertions se font par lots de 500, dans une transaction qui remplace le guide de la source. Fenêtre gardée : de minuit la veille à minuit J+3, heure locale. Une chaîne XMLTV est gardée si son `id` ou son nom normalisé correspond à une chaîne de la source. Un document où aucun élément n'est lu annule la transaction (`invalid`) : une page HTML ne vide pas l'ancien guide. Purge RG5 après l'import.
- **URL du guide** : celle saisie dans « Guide des programmes » si elle a un schéma, sinon `xmltv.php` construite à la volée, jamais stockée. Un échec du guide ne fait pas échouer l'import : le toast l'indique.
- **Modifier** : identifiant prérempli depuis le coffre. Un mot de passe vide garde celui du coffre. Si le coffre est vide, le mot de passe est obligatoire, sinon `credentialsMissing`. Changer le serveur, les en-têtes ou les identifiants relance un rafraîchissement.

**Conséquences**

- Changer le mot de passe ne perd ni favoris ni historique (clé source + URL sans identifiants), et vaut dès la chaîne suivante.
- `get_short_epg` n'est pas utilisé : à voir avec US04.
- US04 reprend `DriftEpgImporter` pour l'EPG public (`source_id` NULL) et l'`url-tvg` des M3U, et ajoute le rapprochement RG3 et l'affichage.
- Le guide d'une source n'existe que dans la fenêtre J-1 à J+3. Un guide plus long est tronqué à l'import.
