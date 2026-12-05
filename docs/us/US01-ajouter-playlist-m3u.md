# US01 — Ajouter une playlist M3U

**Jalon** : J1 · **Version** : MVP · **Priorité** : P0 · **Statut** : En revue

## Récit

En tant qu'utilisateur, je veux coller l'URL de ma playlist pour retrouver mes chaînes.

## Critères d'acceptation

- [x] Une URL valide affiche les chaînes groupées par `group-title`.
- [x] Un fichier local .m3u ou .m3u8 est accepté.
- [x] Une URL injoignable ou un contenu non M3U affiche une erreur claire, sans plantage.
- [x] L'interface reste fluide pendant l'import (barre de progression).

## Règles de gestion

La spec ne cite pas de RG dans cette US. Règles rattachées :

- **RG1** — Une source a un nom unique, un type (M3U ou Xtream) et une URL EPG facultative.
- **RG2** — Une chaîne est identifiée par la paire source + URL de flux ; deux sources peuvent contenir la même chaîne.
- **RG7** — Dans une playlist M3U, une entrée est un film ou un épisode si son URL contient `/movie/` ou `/series/`, se termine par `.mp4`, `.mkv` ou `.avi`, ou si son `group-title` commence par un préfixe configurable (« VOD », « Films », « Séries »). Le reste est classé en live. *(appliquée dès le MVP pour masquer films et séries, préfixes par défaut ; le réglage des préfixes arrive en v1.2)*

## Écrans et composants

| Plateforme | Maquette | Composants (fiches) |
| --- | --- | --- |
| PC | `docs/design/screens/pc/PC-02-Ajout-source.dc.html` (formulaire), `PC-05-Direct.dc.html` (liste groupée), `PC-03-Sources.dc.html` (progression, toast de fin d'import) | VSegmented (Chips), VField, VButton, VProgress, VToast, VChips, VChannelRow, VChannelLogo, VNavPill |
| Mobile | `docs/design/screens/mobile/MO-02-Ajout-source.dc.html`, `MO-05-Direct.dc.html`, `MO-03-Sources.dc.html` | VMobileHeader, VSegmented, VField, VButton, VProgress, VToast, VChips, VChannelRow, VChannelLogo, VTabBar |
| TV (jalon 4) | `docs/design/screens/tv/TV-02-Ajout-source.dc.html` (saisie à la télécommande, repli de US09), `TV-05-Direct.dc.html` | VTvKeyboard, VField, VFocusable, VMediaCard, VRail |

L'écran Bienvenue (`PC-01`, `MO-01`) relève de US13.

## Données

- `sources` : id, nom (unique), type = `m3u`, url, epg_url (pré-rempli depuis `url-tvg` ou `x-tvg-url`), user_agent, referer, maj_le, active.
- `channels` : id, source_id, stream_url, nom, nom_normalise, tvg_id, logo, groupe, position, catchup_jours, **user_agent, referer** (écart : en-têtes `#EXTVLCOPT` propres au flux). Index : (source_id, stream_url) unique ; tvg_id ; FTS5 sur nom (préparé pour US03).
- URL de playlist et URL de flux stockées telles quelles en local, identifiants compris ([ADR 0002](../adr/0002-urls-de-flux-et-identifiants.md)).
- Schéma posé par T04 ; cette US n'ajoute pas de migration si T04 crée déjà ces tables.

## Notes techniques

- Format (spec § Playlist M3U) : en-tête `#EXTM3U` qui peut porter `url-tvg` ou `x-tvg-url`. Attributs lus : `tvg-id`, `tvg-name`, `tvg-logo`, `group-title`, `catchup`, `catchup-days`, `catchup-source`. Lignes optionnelles : `#EXTGRP`, `#EXTVLCOPT:http-user-agent=` et `http-referrer=`.
- Tolérances : BOM UTF-8, fins de ligne CRLF, guillemets manquants, entrée sans URL ignorée et comptée dans le rapport d'import (maquette PC-03 : « 1 284 chaînes importées · 3 entrées ignorées »).
- Parsing dans `Isolate.run` au-delà de 1 000 lignes, insertion par lots de 500.
- Objectifs : 10 000 entrées importées en moins de 10 s sur un smartphone milieu de gamme ; liste de 10 000 chaînes défilée à 60 i/s (`ListView.builder`) ; logos en cache disque, chargés à l'affichage.
- Téléchargement par le client dio de T04 (timeouts, annulation, User-Agent / Referer).
- Messages d'erreur selon la charte : ce qui s'est passé, puis quoi faire (« Impossible de joindre le serveur. Vérifiez l'URL ou réessayez. »).
- Sélecteur de fichier : `file_selector` ([ADR 0004](../adr/0004-dependances-hors-stack.md)).
- Aucune URL complète dans les journaux ni les messages d'erreur (ADR 0002).

### Décisions (30/11/2026)

- Entrée sans `group-title` ni `#EXTGRP` : groupe « Sans groupe » (« Ungrouped » en anglais), affiché en dernier.
- Films et séries d'une playlist M3U : classés selon RG7 dès l'import et **masqués** jusqu'à la v1.2. Ils ne sont pas importés au MVP et sont comptés à part dans le rapport (« 1 284 chaînes importées · 212 films et séries masqués · 3 entrées ignorées »). Ils apparaîtront au premier rafraîchissement en v1.2.
- Source « fichier local » : contenu importé en base ; RG4 ne s'applique pas ; « Rafraîchir » redemande le fichier.
- En-têtes `#EXTVLCOPT` stockés sur la chaîne ; priorité : chaîne, puis source, puis réglage par défaut (US15).
- Nom proposé par défaut : l'hôte de l'URL (sans identifiants) ou le nom du fichier, suffixé « (2) », « (3) »… s'il est déjà pris.

### Décisions (05/12/2026)

- Entrée sans titre ni `tvg-name` : nommée d'après son `tvg-id`, sinon « Chaîne N » (N = position dans la playlist). Jamais l'URL.
- Source « fichier local » : `url = file:///<nom du fichier>`, sans migration.
- Playlist qui ne contient que des films et séries : refusée (« Cette playlist ne contient que des films et séries, disponibles dans une prochaine version. »). Playlist sans aucune entrée : refusée aussi.
- Contenu non M3U : refusé, sauf s'il commence par `#EXTM3U` ou contient un `#EXTINF` dans ses 20 premières lignes non vides.
- PC, écran Direct : colonne de liste (460 px au plus), rien à droite avant US02.
- Annulation possible pendant le téléchargement seulement.
- Import hors de l'isolate principal et cache disque des logos : [ADR 0011](../adr/0011-import-m3u-hors-isolate-principal.md).

## Hors périmètre

- Plusieurs sources, activation, rafraîchissement, suppression : US11.
- Écran Bienvenue du premier lancement : US13.
- Compte Xtream : US05. Exploitation de l'URL EPG : US04 (ici seulement enregistrée).
- Recherche et favoris : US03. Lecture : US02.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Une URL valide affiche les chaînes groupées par `group-title` | unitaire (parseur) + widget (liste groupée) | `test/features/sources/data/m3u_parser_test.dart`, `test/features/channels/presentation/channels_screen_test.dart` |
| Un fichier local .m3u ou .m3u8 est accepté | unitaire (import depuis fichier) | `test/features/sources/data/m3u_import_test.dart` |
| URL injoignable ou contenu non M3U : erreur claire, sans plantage | unitaire (dio simulé : timeout, 404, page HTML) + widget (message) | `test/features/sources/data/m3u_import_test.dart`, `test/features/sources/presentation/add_source_screen_test.dart` |
| Interface fluide pendant l'import | unitaire (isolate, lots de 500, fixture de 10 000 entrées générée) + widget (progression) | `test/features/sources/data/m3u_import_isolate_test.dart` |
| (Décision) Films et séries masqués selon RG7 | unitaire (classifieur, playlist mixte) | `test/features/sources/data/m3u_classifier_test.dart` |
| (Décision) En-têtes `#EXTVLCOPT` par chaîne | unitaire (parseur) | `test/features/sources/data/m3u_parser_test.dart` |

Fixtures dans `test/fixtures/m3u/` : playlist valide, BOM + CRLF, guillemets manquants, entrée sans URL, page HTML, playlist mixte live / films / séries. Noms fictifs de la charte uniquement.
