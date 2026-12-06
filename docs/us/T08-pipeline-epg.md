# T08 — Pipeline EPG public (dossier `epg_pipeline/`)

**Jalon** : J2 · **Version** : v1.1 · **Priorité** : P1 · **Statut** : À faire (mise de côté)

> **Mise de côté le 06/12/2026**, à reprendre plus tard : recherche des sources et décisions ci-dessous conservées, plan non validé (points ouverts : même repo que l'app et exception à la règle « aucun nom de chaîne réel » de CLAUDE.md). Rien n'est implémenté.
>
> **Tâche ajoutée (06/12/2026).** La spec prévoit le pipeline (§ Pipeline EPG, jalon 2, P1) mais aucune US ni tâche ne le porte. Prérequis de l'EPG public d'US04. Elle répond d'abord aux questions ouvertes « Quelles sources EPG publiques retenir, et autorisent-elles la redistribution ? » et « Quelles chaînes mettre dans `channelFilter` ? ».

## Récit

Tâche technique : publier sur le site GitHub Pages du repo de l'app, toutes les 6 heures, un EPG public découpé en JSON par chaîne et par jour, que l'app lit en repli quand la source de l'utilisateur n'a pas de guide.

## Critères d'acceptation

- [ ] Les sources EPG retenues et leur droit de redistribution sont établis, avec les pages consultées (ADR 0025).
- [ ] La liste `channelFilter` de la première version est fixée.
- [ ] Le dossier `epg_pipeline/` suit la structure de la spec (`sources.json`, `scripts/build-epg.ts`, `scripts/validate.ts`), workflow `.github/workflows/epg.yml`.
- [ ] Le script produit `index.json` (`schema: 1`, `generatedAt`, `days`, `channels` avec `id` et `name`) et `{tvg-id encodé}/{YYYY-MM-DD}.json` (`start`, `end`, `title` seulement). Fenêtre de la veille à J+2 en jours UTC, horaires UTC ISO 8601, sans doublon (même chaîne, même début).
- [ ] Téléchargement en flux avec 3 tentatives, décompression et parsing en flux, sans charger le fichier entier.
- [ ] La validation arrête la publication si un JSON est mal formé, si moins de 80 % des chaînes de la publication précédente sont présentes ou si le site dépasse 500 Mo ; la version précédente reste en ligne.
- [ ] Le workflow tourne toutes les 6 heures (minute 17) et à la demande, et reste actif au-delà de 60 jours sans commit.
- [ ] Tests Vitest sur des XMLTV réduits et fictifs : découpage, fenêtre de dates, conversion UTC, doublons, fusion, validation.

## Règles de gestion

- **RG5** — L'EPG conserve la veille, le jour et les 2 jours suivants ; le reste est purgé.
- Spec § Pipeline EPG, § Limites à respecter, risques « Workflow EPG désactivé après 60 jours » et « Source EPG publique qui disparaît ».

## Écrans et composants

Aucun (repo séparé, sans interface).

## Données

Fichiers statiques sur GitHub Pages, format de la spec (§ Format de sortie). Rien dans l'app (lecture : US04).

## Notes techniques

### Sources candidates (vérifié le 06/12/2026)

| Source | Ce qu'elle fournit | Origine des données | Licence des données |
| --- | --- | --- | --- |
| iptv-org/epg (grabber) | Rien de publié : on lance le grabber soi-même (`npm run grab --- --sites=… --channels=… --days=… --gzip`), dépôt à cloner. Sites français actifs : `canalplus.com`, `chaines-tv.orange.fr`, `tv.sfr.fr`, `programme-tv.net`, `france.tv`, `guidetnt.com`, `tvcesoir.fr`, `tv-programme.telecablesat.fr` | Pages des diffuseurs et des guides TV | Code sous Unlicense ; rien sur les données, qui appartiennent aux sites extraits |
| xmltvfr.fr (racacax/XML-TV-Fr) | XMLTV France (environ 400 chaînes), TNT, complet ; 5 jours ; quotidien | Non indiquée (fournisseurs Télérama, Orange… cités en exemple) | Aucune licence (ni code ni données), aucune mention légale |
| epgshare01.online | `epg_ripper_FR1.xml.gz` et autres pays | WebGrab+Plus et code maison, sites non nommés | Aucune ; « LEGAL use only » |
| epg.pw | `epg_FR.xml.gz`, semaine en cours | « from the Internet and processed by AI » | CGU : usage personnel non commercial, interdiction de « publish … or retransmit » |

Aucune source n'accorde le droit de redistribuer. Aucun diffuseur ni organisme public français ne publie d'EPG sous licence ouverte. Le jeu « Grilles des programmes de la TNT » de data.gouv.fr (Licence Ouverte 2.0) est publié par un particulier à partir de xmltvfr.fr : il ne peut pas accorder des droits qu'il n'a pas.

### Cadre juridique (recherche du 06/12/2026, pas un avis d'avocat)

- **Horaires et titres bruts** (chaîne, titre, début, fin) : risque faible. La CJUE (BHB c/ William Hill, C-203/02, et Fixtures Marketing, 9 nov. 2004) ne protège par le droit sui generis que l'investissement pour obtenir, vérifier ou présenter des données, pas pour les créer : la grille d'un diffuseur est peu protégée (appliqué aux grilles TV aux Pays-Bas : NOS c/ De Telegraaf, Hoge Raad, 6 juin 2003).
- **Base d'un agrégateur** (Télérama, programme-tv.net, Orange…) : elle collecte, vérifie et enrichit, donc elle est bien plus probablement protégée. La Cour de cassation protège fermement les bases contre le scraping (1re civ., 15 oct. 2025, La Centrale c/ ADS4ALL, n° 23-23.167).
- **Résumés et images** : œuvres protégeables par le droit d'auteur (originalité, Infopaq C-5/08, Painer C-145/10). Les recopier est le risque le plus fort.
- **CGU** : Télérama « Toute mise en réseau, toute rediffusion […] même partielle, est donc interdite » ; Prisma Media (programme-tv.net) s'oppose à « toute extraction (notamment moissonnage…) » au titre de l'article L.122-5-3 du CPI ; Orange s'oppose à « toute opération de moissonnage » et parle de contrefaçon.
- **Magill** (C-241/91 P) relève du droit de la concurrence, dans des « circonstances exceptionnelles » : il n'ouvre aucun droit général à réutiliser des grilles.
- **Conséquence pratique** : un site Pages public qui republie ces données est exposé à une demande de retrait (DMCA) visant le compte GitHub, celui qui publie aussi les releases de l'app.

### Décision (06/12/2026)

- **Titres et horaires seulement** : chaque programme se réduit à `start`, `end`, `title`. Ni résumé, ni catégorie, ni image, ni logo de chaîne.
- **Toutes les chaînes françaises possibles** : France Télévisions depuis `france.tv` (le diffuseur), toutes les autres depuis `canalplus.com` (zone France, environ 370 entrées, dont toute la TNT). Pas de `chaines-tv.orange.fr` : Orange s'oppose au moissonnage dans ses mentions légales. Exclus : chaînes adultes, chaînes de test ou d'événement (`TEST…`, `CHAINE: …`, `CANAL+LIVE n`, `EUROSPORT 360 n`, `MULTISPORTS n`…), variantes suisses `(CH)`, chaînes étrangères. Liste figée dans `epg_pipeline/channels.xml`.
- **Même repo que l'app** (`lucasdslvra/DAS.TV`, public) : dossier `epg_pipeline/`, workflow `.github/workflows/epg.yml`, site Pages du repo, EPG sous `/epg/`. `EPG_BASE_URL` par défaut : `https://lucasdslvra.github.io/DAS.TV/epg/`.
- **Risque accepté** : `canalplus.com` est un distributeur, pas le diffuseur, pour la plupart de ces chaînes. Une demande de retrait viserait le repo de l'app, releases comprises. Conditions d'utilisation de `france.tv` et `canalplus.com` non vérifiées (lecture automatique refusée) : à relire dans un navigateur avant la première publication.

### Plan

- `epg_pipeline/` : Node 22, TypeScript, `tsx`, `saxes`, Vitest ; `sources.json`, `channels.xml`, `scripts/build-epg.ts`, `scripts/validate.ts`, `test/` ; `node_modules/` et `dist/` ignorés par git. Le code Flutter n'est pas touché (`dart format` et `flutter analyze` ne voient pas ce dossier).
- Workflow : clone du grabber iptv-org **à un commit figé**, `npm run grab --- --channels=… --days=3 --maxConnections=2 --gzip`, puis build, validation, `upload-pages-artifact` et `deploy-pages`. Cron `17 */6 * * *` et `workflow_dispatch`, sur `main` seulement.
- `build-epg.ts` : lecture en flux (gzip, `saxes`), filtre `channelFilter`, champs `start`, `end`, `title`, UTC, doublons retirés, fusion par `tvg-id` (`france.tv` prioritaire), découpage par chaîne et par jour UTC, `index.json` en dernier. `id` de chaîne : identifiant iptv-org sans suffixe de flux (`@SD`, `@HD`) ; `name` en casse normale.
- **Veille** : le build relit la publication précédente sur Pages et garde la journée d'hier. Cette lecture sert aussi au contrôle des 80 %.
- `validate.ts` : JSON bien formés, `schema: 1`, au moins 80 % des chaînes de la publication précédente, moins de 500 Mo. Échec = pas de déploiement.
- **60 jours** : étape mensuelle qui réactive le workflow par l'API (`PUT …/actions/workflows/epg.yml/enable`, `actions: write`), sans commit ; effet sur le compteur à confirmer à l'usage, la date `generatedAt` affichée dans l'app (US04) servant d'alerte.
- **Pages partagé** : `deploy-pages` remplace tout le site. Le jour où la source AltStore (jalon 3) y sera publiée, elle passera par le même job.

### Écarts proposés avec la spec et CLAUDE.md

| Référence | Proposé |
| --- | --- |
| Spec : repo séparé `epg-pipeline` | Dossier `epg_pipeline/` du repo de l'app |
| Spec : programme `title`, `desc`, `category`, `icon` ; chaîne `name`, `logo` | `title` seul ; chaîne `id`, `name` |
| Spec : fichiers XMLTV publiés et grabber | Grabber seul (`france.tv`, `canalplus.com`) |
| Spec : commit périodique contre la désactivation à 60 jours | Réactivation par l'API |
| CLAUDE.md : aucun nom de chaîne réel dans le code | Exception pour `epg_pipeline/channels.xml` et `sources.json` (sans eux, pas de pipeline) ; tests et app toujours sur des noms fictifs |

## Hors périmètre

- Lecture du JSON par l'app (`index.json`, ETag, `schema` refusé, `generatedAt`) : US04.
- EPG des fournisseurs (`xmltv.php`, `url-tvg`, champ Guide) : US05 et US04.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Format de sortie, fenêtre, UTC, doublons, fusion | Vitest (XMLTV fictifs) | `epg_pipeline/test/build-epg.test.ts` |
| Validation (JSON, 80 %, 500 Mo) | Vitest | `epg_pipeline/test/validate.test.ts` |
| Workflow | essai `workflow_dispatch` puis lecture de `index.json` sur Pages | à la main |
