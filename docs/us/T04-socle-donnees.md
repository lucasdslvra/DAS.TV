# T04 — Socle données

**Jalon** : J0 · **Version** : — · **Priorité** : P0 · **Statut** : En revue

## Récit

Tâche technique : poser la base drift et ses migrations, le coffre sécurisé, le client dio avec en-têtes par source et le masquage des secrets, pour que US01 à US05 n'aient qu'à brancher leurs dépôts.

## Critères d'acceptation

- [x] `AppDatabase` (drift) dans `core/database/` crée les tables MVP `sources`, `channels` (avec FTS5 sur nom), `favorites`, `history` et `settings`, avec leurs index et contraintes d'unicité ; la stratégie de migration est en place et testée.
- [ ] Le coffre de `core/security/` lit, écrit et supprime les identifiants d'une source via `flutter_secure_storage`, sur les 4 plateformes (Keychain, Keystore, Credential Manager, libsecret). *Code et tests unitaires faits ; reste l'aller-retour réel `integration_test/secure_vault_test.dart` sur chaque plateforme (tableau dans `PROGRESS.md`).*
- [x] Le client dio de `core/network/` applique timeouts et annulation, et un intercepteur ajoute User-Agent et Referer de la source, avec repli sur les valeurs par défaut.
- [x] Toute URL ou erreur journalisée passe par un masqueur qui réduit l'URL à `schema://hôte:port/…`, qu'elle vienne d'une source M3U ou Xtream ; les exceptions dio remontées ne contiennent pas l'URL complète ([ADR 0002](../adr/0002-urls-de-flux-et-identifiants.md)).

## Règles de gestion

- **RG1** — Une source a un nom unique, un type (M3U ou Xtream) et une URL EPG facultative.
- **RG2** — Une chaîne est identifiée par la paire source + URL de flux ; deux sources peuvent contenir la même chaîne.
- **RG6** — Les identifiants Xtream sont stockés dans le coffre sécurisé du système, jamais en clair dans SQLite.

## Écrans et composants

| Plateforme | Maquette | Composants (fiches) |
| --- | --- | --- |
| PC | — | — |
| Mobile | — | — |
| TV (jalon 4) | — | — |

## Données

| Table | Colonnes principales | Index |
| --- | --- | --- |
| `sources` | id, nom, type (m3u, xtream), url, epg_url, user_agent, referer, maj_le, active | nom unique |
| `channels` | id, source_id, stream_url, nom, nom_normalise, tvg_id, logo, groupe, position, catchup_jours, user_agent, referer | (source_id, stream_url) unique ; tvg_id ; FTS5 sur nom |
| `favorites` | channel_key (source + stream_url), ajoute_le | channel_key unique |
| `history` | channel_key, vu_le | vu_le |
| `settings` | cle, valeur (JSON), maj_le | cle unique |

Écarts avec le modèle de la spec : `channels.user_agent` et `channels.referer` (en-têtes `#EXTVLCOPT`, US01), table `settings` ([ADR 0003](../adr/0003-reglages-dans-drift.md)). `stream_url` : telle quelle pour M3U, sans identifiants pour Xtream (ADR 0002).

Tables EPG (US04), colonnes de compte Xtream (US05) et tables films/séries (US06–US08) ajoutées par migration dans leurs US.

## Notes techniques

- Génération drift : `dart run build_runner build --delete-conflicting-outputs` (`build_runner` et `drift_dev` en dev_dependencies, implicites dans la stack drift).
- FTS5 fourni par `sqlite3_flutter_libs`.
- Les identifiants du coffre ne doivent jamais apparaître dans un `toString()`, une exception ou un log.

- Le prototype « import de 10 000 entrées dans un isolate » du jalon 0 fait l'objet de T07.

## Hors périmètre

- Parseur M3U et import : US01. Normalisation des noms : US03 / US04.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Tables, index, unicité, migrations | base en mémoire, `SchemaVerifier` de drift sur le schéma exporté | `test/core/database/app_database_test.dart`, `test/core/database/migrations_test.dart` |
| Coffre | unitaire (stockage simulé) + intégration sur chaque plateforme | `test/core/security/secure_vault_test.dart`, `integration_test/secure_vault_test.dart` |
| Intercepteur d'en-têtes, repli par défaut | serveur HTTP local (en-têtes réellement reçus) | `test/core/network/headers_interceptor_test.dart` |
| Timeouts, annulation, erreurs sans URL | serveur HTTP local | `test/core/network/network_client_test.dart` |
| Masquage des secrets | unitaire (URL M3U avec identifiants en chemin et en paramètres, URL Xtream live, movie, series, timeshift, `player_api.php`, `xmltv.php`) ; journal (`AppLog`, y compris `SqliteException`) ; architecture (aucun `print`, `debugPrint`, `dart:developer` ni `LogInterceptor` hors `AppLog`, dio seulement dans `core/network/`) | `test/core/network/secret_masker_test.dart`, `test/core/utils/app_log_test.dart`, `test/architecture/logging_test.dart` |

Décisions : [ADR 0009](../adr/0009-socle-donnees.md).
