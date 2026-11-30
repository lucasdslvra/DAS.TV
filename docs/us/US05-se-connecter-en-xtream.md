# US05 — Se connecter en Xtream

**Jalon** : J2 · **Version** : v1.1 · **Priorité** : P1 · **Statut** : À faire

## Récit

En tant qu'utilisateur, je veux saisir serveur, identifiant et mot de passe.

## Critères d'acceptation

- [ ] Des identifiants invalides affichent l'erreur renvoyée par le serveur.
- [ ] La date d'expiration du compte est affichée sur la fiche de la source.
- [ ] L'EPG du fournisseur est récupéré via `xmltv.php` et parsé localement.

## Règles de gestion

La spec ne cite pas de RG dans cette US. Règles rattachées :

- **RG1** — Une source a un nom unique, un type (M3U ou Xtream) et une URL EPG facultative.
- **RG6** — Les identifiants Xtream sont stockés dans le coffre sécurisé du système, jamais en clair dans SQLite.

## Écrans et composants

| Plateforme | Maquette | Composants (fiches) |
| --- | --- | --- |
| PC | `docs/design/screens/pc/PC-02-Ajout-source.dc.html` (onglet Xtream Codes), `PC-03-Sources.dc.html` (« Expire le 2 déc. », « 2 connexions max ») | VSegmented, VField (mot de passe), VButton, VSourceCard, VBadge (`warning` à moins de 7 jours), VToast |
| Mobile | `docs/design/screens/mobile/MO-02-Ajout-source.dc.html`, `MO-03-Sources.dc.html` | VMobileHeader, VSegmented, VField, VButton, VSourceCard, VBadge |
| TV (jalon 4) | `docs/design/screens/tv/TV-02-Ajout-source.dc.html` (étape Xtream au clavier), `TV-03-Sources.dc.html` (détail : expiration, « Modifier les identifiants ») | VTvKeyboard, VField, VSourceCard, VFocusable |

## Données

- `sources` : type = `xtream`, url = serveur (sans identifiants).
- Coffre (`core/security/`) : identifiant et mot de passe, indexés par l'id de la source.
- `channels` alimentée par `get_live_categories` et `get_live_streams`. `stream_url` stockée **sans identifiants** (`/live/{stream_id}.{ext}`) et reconstruite à la lecture ([ADR 0002](../adr/0002-urls-de-flux-et-identifiants.md)).
- Migration : colonnes `statut_compte`, `expire_le`, `connexions_max` sur `sources`, mises à jour à chaque rafraîchissement.

## Notes techniques

- Appels : `player_api.php?username=…&password=…` (sans `action` pour le compte), `get_live_categories`, `get_live_streams`, `get_short_epg&stream_id=…`, `xmltv.php`.
- URL de lecture `/live/{user}/{pass}/{stream_id}.ts` ou `.m3u8` : contiennent les identifiants, jamais dans les journaux, exceptions ou messages d'erreur (masqueur de T04).
- `xmltv.php` : même chaîne de parsing XMLTV que US04 (flux, isolate, lots).
- Maquette PC-02 : « Les identifiants restent sur cet appareil, dans le coffre sécurisé du système. »

### Décisions (30/11/2026)

- Clé stable Xtream = source + URL sans identifiants (ADR 0002) : un changement de mot de passe ne perd ni favoris ni historique.
- Réponse `auth: 0` sans message : « Identifiant ou mot de passe refusé par le serveur. » ; sinon, le message du serveur est affiché tel quel, après masquage.

## Hors périmètre

- Films et séries Xtream : US06, US07.
- Catch-up `/timeshift/` : v1.2, sans US.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Identifiants invalides : erreur du serveur affichée | unitaire (dio simulé) + widget | `test/features/sources/data/xtream_client_test.dart`, `test/features/sources/presentation/add_source_xtream_test.dart` |
| Date d'expiration sur la fiche de la source | widget (VSourceCard, seuil 7 jours) | `test/features/sources/presentation/source_card_expiry_test.dart` |
| EPG via `xmltv.php` parsé localement | unitaire (fixture XMLTV fictive, isolate) | `test/features/epg/data/xmltv_parser_test.dart` |
| (RG6) Aucun identifiant en base ni dans les journaux | unitaire (scan de la base en mémoire et des logs capturés) | `test/core/security/no_secret_leak_test.dart` |
