# 0009 — Socle données : SQLite, clé stable, réseau et sauvegardes

**Statut** : accepté (04/12/2026)

**Contexte** : T04 pose la base drift, le coffre et le client réseau. La spec fixe `drift` + `sqlite3_flutter_libs`, mais pub résout aujourd'hui `sqlite3_flutter_libs 0.6.0+eol` : depuis `sqlite3` 3.x (tiré par `drift` 2.35), c'est `sqlite3` qui embarque SQLite. Il faut aussi un emplacement pour le fichier de la base, une forme pour la clé stable « source + URL » et une règle pour les sauvegardes du système, alors que la base contient les URL M3U avec identifiants (ADR 0002).

**Décision**

- **SQLite** : pas de `sqlite3_flutter_libs`. `sqlite3` 3.x fournit par ses hooks de build une SQLite identique sur les 4 plateformes, avec FTS5. Les binaires viennent des GitHub Releases de `sqlite3.dart` et sont vérifiés par empreinte sha256 au build. Aucun appel réseau à l'exécution.
- **Emplacement** : `path_provider` (paquet de l'équipe Flutter, ajouté à la liste autorisée) donne le dossier privé de l'app. La base `dastv.sqlite` s'ouvre au premier accès dans un isolate d'arrière-plan.
- **Clé stable** : `favorites` et `history` portent deux colonnes, `source_id` et `stream_url`, en clé primaire, au lieu d'une chaîne `channel_key`. Pas de clé étrangère vers `channels` : un rafraîchissement complet ne les touche pas (RG4). Une clé étrangère vers `sources`, avec suppression en cascade : supprimer une source supprime ses chaînes, favoris et historique (US11). L'historique a une ligne par chaîne (« sans doublon », US02).
- **Nom de source** : unique sans tenir compte de la casse (`COLLATE NOCASE`).
- **Recherche** : table FTS5 `channels_fts` à contenu externe sur `channels.nom`, tokenizer `unicode61 remove_diacritics 2` (casse et accents ignorés), tenue à jour par trois triggers. US03 garde le choix final entre FTS5 et préfixe sur `nom_normalise` après mesure.
- **Migrations** : version de schéma 1, exportée dans `drift_schemas/`. Chaque version suivante ajoute une étape `n → n + 1` dans `lib/core/database/migrations.dart`, après `dart run drift_dev make-migrations`. Une étape manquante ou une base plus récente que l'app lèvent une erreur, et drift annule la migration. La CI vérifie que le code généré et le schéma exporté sont à jour.
- **Réseau** : `NetworkClient` enveloppe dio, qui n'est importé que dans `core/network/`. Les délais sont de 15 s pour la connexion et l'envoi, et de 30 s de silence en réception. L'annulation passe par `CancelToken`. Le client décode le texte en UTF-8 lui-même, quel que soit le `charset` annoncé. Toute `DioException` devient une `NetworkException` (type, code HTTP, `schéma://hôte:port/…`), sans URL, en-têtes, corps ni erreur d'origine. Le corps est exclu parce que `player_api.php` y renvoie les identifiants.
- **En-têtes** : par ordre de priorité, ceux de la chaîne, puis ceux de la source, puis ceux des réglages. Une valeur vide n'impose rien. User-Agent par défaut : `dastv/<version>` (US15 écrit « PhoneTv/<version> » : le nom de l'app est dastv).
- **Journal** : `AppLog` (`core/utils/`) est la seule écriture de journal, et un test d'architecture l'impose. Message, erreur et trace de pile passent par `maskSecrets`. La précaution compte : `SqliteException.toString()` recopie les paramètres de la requête, donc les URL M3U.
- **Sauvegardes** :
  - Android : sauvegarde et transfert d'appareil désactivés (`allowBackup="false"`, `data_extraction_rules.xml`). La base ne part pas sur Google Drive, et le coffre, qui ne se déchiffre que sur l'appareil qui l'a écrit, ne revient pas illisible après une restauration.
  - iOS : les éléments du trousseau sont en `first_unlock_this_device`.

**Conséquences** :
- Le premier build après un `pub get` télécharge SQLite depuis GitHub. Un build hors ligne demande un cache déjà rempli.
- Linux : `libsecret` est nécessaire pour compiler (`libsecret-devel` sur Fedora, `libsecret-1-dev` sur Ubuntu) et pour exécuter.
- Après une restauration iOS ou un changement d'appareil, les sources Xtream sont là mais sans identifiants. US05 doit les redemander.
- La base iOS, dans Application Support, reste incluse dans les sauvegardes iCloud de l'appareil. L'exclure demande du code natif (`NSURLIsExcludedFromBackupKey`) : voir « À traiter ».
