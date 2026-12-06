# 0019 — Recherche globale : écran hors du cadre de navigation, `LIKE` partagé avec Direct, table FTS5 retirée

**Statut** : accepté (06/12/2026)

**Contexte** : US16 ajoute un écran Recherche (PC-13, MO-13) qui cherche, au MVP, les chaînes de toutes les sources actives, avec les règles de US03. L'US cite « FTS5 sur `channels.nom` », mais US03 a choisi `LIKE` sur `nom_normalise` (ADR 0016) et laissé à US16 le sort de la table `channels_fts`, que rien ne lit. Les maquettes indiquent la source à droite de chaque chaîne et mettent en évidence la partie trouvée du nom.

**Décision**

- **Recherche** : même dépôt et même requête que Direct (`SearchChannels`, ADR 0016). La recherche trouve aussi le texte au milieu d'un mot, ce que FTS5 ne fait pas.
- **FTS5 retirée** : la migration 2 → 3 supprime `channels_fts` et ses trois triggers. L'import n'alimente plus d'index plein texte. Les programmes (US04) et les films et séries (v1.2) auront leur propre index s'il le faut : `channels_fts` ne leur servirait pas.
- **Navigation** : route `/search`, ouverte par `push` depuis le bouton Rechercher de `mainActions`, hors de la `ShellRoute`. Sur mobile, pas de barre d'onglets (MO-13), et Annuler ou le retour Android referment l'écran. Sur PC, `MainTopBar.search()` : la pilule n'a aucune section choisie, et le bouton Rechercher passe en blanc inversé.
- Le bouton Rechercher apparaît dans la barre PC et dans l'en-tête mobile de l'Accueil. Il n'est ni dans l'en-tête mobile de Direct, qui a son propre champ (MO-05), ni sur l'écran Bienvenue, où il n'y a rien à chercher.
- **Source affichée** dès que deux sources au moins sont actives (`SourceRepository.watchActiveCount`). Avec une seule source, elle n'apporte rien. `Channel.sourceName` est rempli par le dépôt drift.
- **Mise en évidence** : `findNormalizedMatch` (`core/utils/name_normalizer.dart`) retrouve dans le nom affiché la plage qui correspond à la saisie normalisée, même quand la normalisation change la longueur (« ß », « œ », accents décomposés, espaces). `VChannelRow.highlight` la colore en `accent`, dans la Recherche comme dans Direct.
- **Onglets** : au MVP l'écran n'a que la section « Chaînes », sans chips. Les chips Tout, Chaînes, Programmes, Films et Séries arriveront avec US04 et la v1.2.

**Conséquences**

- Les tests de migration valident chaque version intermédiaire avec une base arrêtée à cette version, qui déclare l'ancienne table virtuelle tant qu'elle existe (`test/core/database/app_database/migration_test.dart`).
- La mesure d'import de T07 a été faite avec les triggers FTS5 : l'import réel est un peu plus rapide.
- Une recherche de programmes (US04) ajoutera une section, puis les chips, à `SearchScreen`.
