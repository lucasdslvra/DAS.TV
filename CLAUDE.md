# PhoneTv — instructions pour Claude Code

Lecteur IPTV « apporte ta playlist » en Flutter : Android, iOS, Windows, Linux, puis Android TV / Fire TV (jalon 4). Aucun backend, aucun contenu fourni. Distribution uniquement par GitHub Releases.

## Sources de vérité

| Quoi | Où |
| --- | --- |
| Spec technico-fonctionnelle complète | `docs/spec/spec-technico-fonctionnelle.md` |
| User stories, une par fichier, critères cochables | `docs/us/` |
| Avancement, ordre de réalisation | `docs/PROGRESS.md` |
| Charte graphique « Verre » | `docs/design/CHARTE.md` |
| Tokens (couleurs, typo, espacements, rayons, ombres, effets) | `docs/design/tokens.json` |
| Fiches composants (usage + balisage HTML/CSS de référence) | `docs/design/components/<Comp>/README.md` et `preview.html` |
| Maquettes d'écrans | `docs/design/screens/{pc,mobile,tv}/` |
| Correspondance composant → widget | `docs/design/README.md` |

Les fichiers HTML/CSS de `docs/design/` sont une référence visuelle, pas du code à embarquer. Si le code et la spec divergent, la spec gagne. Si la spec paraît fausse ou incomplète, t'arrêter et demander. Ne jamais modifier `docs/spec/` ni `docs/design/` sans demande explicite.

## Stack (fixée par la spec)

Flutter / Dart · `media_kit` + `media_kit_video` + `media_kit_libs_video` · `flutter_riverpod` · `drift` (SQLite embarquée par `sqlite3`) · `dio` · `go_router` · `flutter_secure_storage` · `xml` · `wakelock_plus` · `flutter_localizations` + `intl` (fr, en) · `flutter_svg` pour les icônes.
Dépendances validées en plus : `material_ui`, `file_selector`, `url_launcher`, `shelf`, `network_info_plus`, `qr_flutter` (`docs/adr/0004-dependances-hors-stack.md`), `path_provider` (`docs/adr/0009-socle-donnees.md`), `connectivity_plus` (`docs/adr/0026-guide-par-defaut.md`).
Toute autre dépendance se justifie dans le plan et attend ma validation.

## Arborescence

```
lib/
├── main.dart
├── app/                     # MaterialApp, go_router, bootstrap des providers
├── core/
│   ├── design/              # thème Verre
│   │   ├── tokens/          # verre_tokens.g.dart, GÉNÉRÉ depuis docs/design/tokens.json
│   │   ├── theme/           # ThemeData, ThemeExtension VerreTheme, accès context.verre
│   │   ├── layout/          # FormFactor (mobile, desktop, tv), marges, tailles de cartes
│   │   ├── widgets/         # un widget par fiche composant : v_button.dart, v_media_card.dart…
│   │   └── gallery/         # écran /dev/gallery (debug uniquement)
│   ├── database/            # AppDatabase drift, tables, migrations
│   ├── network/             # client dio, intercepteurs User-Agent / Referer, masquage des secrets
│   ├── security/            # coffre flutter_secure_storage
│   ├── l10n/                # .arb fr et en
│   └── utils/               # normalisation des noms, helpers d'isolate, dates UTC
└── features/
    └── <feature>/
        ├── domain/          # entités, interfaces de dépôts, sans import Flutter
        ├── data/            # parseurs, clients, DAO, implémentations
        └── presentation/    # écrans, widgets propres à la feature, contrôleurs Riverpod
```

Features : `onboarding`, `sources`, `channels`, `player`, `epg`, `home`, `search`, `vod` (films et séries, v1.2), `settings`, `tv_pairing` (jalon 4).
À côté de `lib/` : `assets/fonts/` (Inter), `assets/icons/` (SVG), `tool/gen_tokens.dart`, `test/` (miroir de `lib/`, données dans `test/fixtures/`), `integration_test/`, `.github/workflows/` (`ci.yml`, `release.yml`), `docs/adr/`.

## Règles d'architecture

- Dépendances : `presentation → domain ← data`. Le domaine n'importe ni Flutter, ni drift, ni dio.
- Parsing lourd (M3U de plus de 1 000 lignes, XMLTV) dans `Isolate.run`, insertion en base par lots de 500.
- Le lecteur passe par l'interface `PlayerService` du domaine. media_kit n'apparaît que dans `features/player/data/`.
- Listes longues en `ListView.builder` / slivers. Logos et affiches en cache disque, chargés à l'affichage.
- Favoris, historique et progression pointent vers la clé stable source + URL, jamais vers l'id interne.

## Règles design (thème Verre)

- Aucune valeur en dur : couleurs, tailles de texte, espacements, rayons, ombres, flous et durées viennent de `context.verre`, alimenté par `verre_tokens.g.dart`. Après toute modification de `tokens.json` : `dart run tool/gen_tokens.dart`.
- Un widget par fiche, préfixe `V` (Button → `VButton`, MediaCard → `VMediaCard`). Lire la fiche avant d'écrire le widget et respecter ses variantes, tailles et états.
- Les widgets de `core/design/widgets/` ne connaissent ni le domaine ni Riverpod : ils prennent des paramètres simples (textes, callbacks, `ImageProvider`). Les features les assemblent.
- Créer un composant quand une US en a besoin, pas avant, et l'ajouter à la galerie.
- Un écran = un fichier, avec des variantes de mise en page selon `FormFactor`, jamais trois écrans dupliqués. Reproduire les maquettes PC et mobile. Pour la TV, suivre la section « Adapter aux écrans » de la charte.
- Police Inter embarquée dans `assets/fonts/`. Pas de `google_fonts` : il télécharge au lancement, ce qui contredit la règle « aucun appel tiers ».
- Thème sombre par défaut, thème clair disponible, sombre seul sur TV.
- Chaque zone interactive dans un `FocusTraversalGroup`, avec focus visible (`focus-scale`, `shadow-focus`), dès le MVP.
- Accessibilité : `Semantics` / `tooltip` sur les boutons icône, contraste AA, texte agrandi à 200 % sans débordement.

## Règles non négociables

- Identifiants Xtream dans `flutter_secure_storage` uniquement. Jamais dans SQLite, un log, une exception ou un message d'erreur. Les URL Xtream et M3U contiennent l'identifiant et le mot de passe : aucune URL complète dans un log, une exception ou un message d'erreur. Les URL M3U sont stockées telles quelles en base locale, les URL Xtream sans identifiants (`docs/adr/0002-urls-de-flux-et-identifiants.md`).
- Les décisions qui s'écartent de la spec sont listées dans la section « Écarts validés avec la spec » de `docs/PROGRESS.md` ; elles priment sur la spec.
- Aucune télémétrie. Aucun appel réseau en dehors du fournisseur de l'utilisateur et de GitHub (Pages, Releases). Seule exception : le guide par défaut, téléchargé seulement après l'accord de l'utilisateur, depuis l'URL qu'il a acceptée ; l'URL epgshare01 proposée par défaut peut figurer dans le code (`docs/adr/0026-guide-par-defaut.md`).
- Aucune playlist, URL de fournisseur, nom ou logo de chaîne réel dans le code, les fixtures, les tests ou les captures. Utiliser les noms fictifs de la charte (Canal Nord, Atlas Info…) et des flux de test libres de droits.

## Workflow : une US à la fois

Lancé par `/us USxx` (ou `/us Txx` pour une tâche technique).

1. **Lire** le fichier de l'US, les règles de gestion (RG) et sections de spec qu'il cite, les maquettes et fiches composants concernées, et `docs/PROGRESS.md`.
2. **Planifier** : fichiers créés ou modifiés, composants à créer, tables et migrations, un test prévu par critère d'acceptation, questions ouvertes. **Attendre ma validation avant d'écrire du code.**
3. **Brancher** : `feat/usxx-slug` depuis `main` à jour.
4. **Implémenter** en petits commits Conventional Commits qui citent l'US : `feat(channels): recherche insensible aux accents (US3)`.
5. **Tester** : au moins un test par critère d'acceptation (unitaire, widget ou intégration).
6. **Vérifier** : `dart format --set-exit-if-changed .`, `flutter analyze`, `flutter test`. Tout doit être vert.
7. **Documenter** : cocher les critères dans le fichier US, mettre à jour `docs/PROGRESS.md` (statut, branche, écarts) et me résumer ce qui est fait, comment le tester à la main, et ce qui reste en suspens.
8. **S'arrêter.** Ne jamais enchaîner sur l'US suivante sans que je le demande.

Ce qui sort du périmètre de l'US va dans la section « À traiter » de `PROGRESS.md`, sans être fait. Une décision technique notable donne un ADR court dans `docs/adr/NNNN-titre.md`.

## Commandes

```bash
flutter pub get
dart run tool/gen_tokens.dart                               # tokens.json → verre_tokens.g.dart
dart run build_runner build --delete-conflicting-outputs    # code drift
dart format . && flutter analyze && flutter test
flutter run -d linux        # ou windows, ou un appareil Android
```

Linux : les bibliothèques de développement libmpv et libsecret sont nécessaires pour compiler (`libmpv-dev libsecret-1-dev` sur Ubuntu, `mpv-devel libsecret-devel` sur Fedora).
