# US04 — Voir le programme

**Jalon** : J2 · **Version** : v1.1 · **Priorité** : P1 · **Statut** : À faire

## Récit

En tant qu'utilisateur, je veux savoir ce qui passe maintenant et ensuite.

## Critères d'acceptation

- [ ] La liste des chaînes affiche le programme en cours avec une barre de progression.
- [ ] Une chaîne sans correspondance EPG n'affiche rien, sans erreur.
- [ ] Le guide affiche la journée en moins de 1 s quand les données sont en cache.

## Règles de gestion

- **RG3** — Le rapprochement EPG se fait sur `tvg-id`, puis sur le nom normalisé (minuscules, sans accents ni suffixe HD/FHD) si `tvg-id` est absent.
- **RG5** — L'EPG conserve la veille, le jour et les 2 jours suivants ; le reste est purgé.

## Écrans et composants

| Plateforme | Maquette | Composants (fiches) |
| --- | --- | --- |
| PC | `docs/design/screens/pc/PC-06-Guide.dc.html`, `PC-05-Direct.dc.html` (programme en cours, « Ensuite sur… »), `PC-11-Lecteur-direct.dc.html` (infos programme) | VEpgGrid, VChannelRow, VChannelLogo, VProgress, VChips (jours), VSegmented, VBadge |
| Mobile | `docs/design/screens/mobile/MO-06-Guide.dc.html`, `MO-05-Direct.dc.html` | VEpgGrid, VChannelRow, VProgress, VChips, VMobileHeader |
| TV (jalon 4) | `docs/design/screens/tv/TV-06-Guide.dc.html` (aperçu du programme focalisé, 2 h × 6 chaînes), `TV-05-Direct.dc.html` | VEpgGrid, VChips, VChannelLogo, VFocusable |

## Données

- `epg_channels` : id (tvg-id), nom, logo, origine (pages, fournisseur).
- `programmes` : epg_channel_id, debut_utc, fin_utc, titre, description, categorie, image. Index (epg_channel_id, debut_utc).
- `sources.epg_url`.
- Migration drift : ajout des deux tables.

## Notes techniques

- Source publique : `index.json` du pipeline sur GitHub Pages, puis seulement les fichiers jour des chaînes affichées, avec `If-None-Match` (ETag). Refuser poliment un `schema` plus récent ; afficher `generatedAt`. Les `tvg-id` sont encodés (`encodeURIComponent`) dans les chemins.
- Source fournisseur : XMLTV (souvent `.xml.gz`) téléchargé en flux, décompressé, parsé dans un isolate avec l'API événementielle de `xml`, inséré par lots ; horaires `20261127203000 +0100` convertis en UTC ; filtrer sur les chaînes de la playlist.
- Hors ligne : l'EPG en cache reste consultable.
- Dépend du repo `epg-pipeline` (hors de cette app).

### Décisions (30/11/2026)

- Priorité par chaîne : l'EPG de la source (URL EPG saisie, `url-tvg` de la playlist ou `xmltv.php` Xtream) passe avant l'EPG public, qui sert de repli.
- URL GitHub Pages du pipeline : constante de build (`--dart-define=EPG_BASE_URL=…`) avec une valeur par défaut. Pas de réglage dans l'app.
- Purge RG5 au lancement et après chaque import d'EPG.
- Normalisation RG3 : en plus de HD et FHD, retirer SD, UHD, 4K, 1080p, 720p et HEVC, ainsi que la ponctuation et les espaces multiples. « +1 » est conservé (chaîne décalée distincte).

## Hors périmètre

- Pipeline EPG GitHub Actions (repo séparé) : voir « À traiter » de `PROGRESS.md`.
- `get_short_epg` et `xmltv.php` Xtream : US05.
- Catch-up / replay : v1.2, sans US à ce jour.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Programme en cours avec barre de progression | unitaire (rapprochement RG3, conversion UTC) + widget (ligne de chaîne) | `test/features/epg/data/epg_matcher_test.dart`, `test/features/channels/presentation/channel_row_programme_test.dart` |
| Chaîne sans correspondance : rien, sans erreur | unitaire + widget | `test/features/epg/data/epg_matcher_test.dart` |
| Guide de la journée en moins de 1 s en cache | base en mémoire (requête journée) + mesure manuelle en mode profile | `test/features/epg/data/programmes_dao_test.dart` |

Fixtures `test/fixtures/xmltv/` : XMLTV valide, `.xml.gz`, XMLTV tronqué (aucun plantage), JSON Pages avec `schema` inconnu.
