# 0011 — Import M3U hors de l'isolate principal, cache disque des logos

**Statut** : accepté (05/12/2026)

**Contexte** : T07 parsait la playlist dans `Isolate.run` puis insérait les chaînes depuis l'isolate principal. Sur Galaxy S8+, l'import tenait l'objectif de 10 s mais l'animation tombait à 51 i/s : l'envoi de 10 000 lignes à l'isolate de la base et l'attente des lots occupaient encore l'isolate de l'interface. US01 vise 60 i/s avec la vraie barre de progression. La spec demande aussi des logos « mis en cache disque et chargés paresseusement », et ni la stack ni `Image.network` ne fournissent ce cache.

**Décision**

- **Import** (`DriftPlaylistImporter`) : sous 1 000 lignes, l'import reste sur l'isolate principal. Au-delà, il passe tout entier dans un isolate relié à la base par `computeWithDatabase` (drift) : décodage UTF-8, parsing, classement RG7, dédoublonnage RG2 et insertion par lots de 500. Les octets partent dans un `TransferableTypedData`, qui les copie une seule fois puis les transfère sans recopie. L'avancement revient par un `SendPort` (`[0, total]`, `[1, insérées, total]`, puis un message de fin attendu avant de rendre la main).
- La création de la source et l'insertion des chaînes forment **une transaction** : un échec, ou un nom pris entre-temps, ne laisse rien en base.
- L'isolate rend un **résultat scellé** (`ImportSucceeded` ou `ImportFailed` avec un type d'échec et un détail déjà masqué). Il ne lève jamais d'exception : une `SqliteException` recopie la requête, URL comprises. La journalisation (`AppLog`) se fait sur l'isolate principal. L'interface reçoit une `PlaylistImportException` typée et affiche un message traduit, jamais `error.toString()`.
- **Logos** (`LogoCache`, `core/network/logo_cache.dart`) : un fichier par URL dans `<cache de l'app>/logos`. Le nom du fichier est un hachage FNV-1a 64 bits, si bien que l'URL n'apparaît pas sur le disque. Le téléchargement passe par le `NetworkClient` de l'app, au plus 6 à la fois. Le fichier est écrit en `.part` puis renommé. Une URL en échec n'est pas redemandée avant le prochain lancement. `CachedLogoImage` est un `ImageProvider`, chargé seulement quand la ligne s'affiche et redimensionné par `ResizeImage`.

**Conséquences**

- L'isolate d'import est un second client du même serveur drift (la base est ouverte en arrière-plan) : une seule connexion SQLite. Les flux `watch()` de l'isolate principal se mettent à jour quand la transaction est validée.
- `computeWithDatabase` est injectable (`DatabaseCompute`) : les tests vérifient le passage par l'isolate sans dépendre du temps.
- Le cache des logos grandit sans limite. US15 (« Vider le cache ») doit vider `logos/`. Une purge automatique viendra si le besoin se présente.
- La mesure à 60 i/s sur Galaxy S8+ reste à faire à la main (`docs/PROGRESS.md`).
