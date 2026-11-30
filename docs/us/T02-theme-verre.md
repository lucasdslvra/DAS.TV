# T02 — Thème Verre

**Jalon** : J0 · **Version** : — · **Priorité** : P0 · **Statut** : En revue

## Récit

Tâche technique : traduire le design system « Verre » en Flutter (génération des tokens, `VerreTheme`, police Inter embarquée, `FormFactor`, galerie `/dev/gallery`, premiers widgets) pour que les US assemblent des widgets sans valeur en dur.

## Critères d'acceptation

- [x] `dart run tool/gen_tokens.dart` génère `lib/core/design/tokens/verre_tokens.g.dart` depuis `docs/design/tokens.json` ; relancé sans modification des tokens, il ne produit aucun diff.
- [x] `VerreTheme` (ThemeExtension) expose couleurs, typographie, espacements, rayons, ombres, flous et durées, en thèmes sombre et clair, accessibles par `context.verre`.
- [x] Inter est embarquée dans `assets/fonts/` ; `google_fonts` n'est pas utilisé.
- [x] `FormFactor` (mobile, desktop, tv) fournit marges et tailles de cartes de la charte (« Adapter aux écrans »).
- [x] La route `/dev/gallery` n'existe qu'en debug et montre chaque widget dans ses variantes, tailles et états, en sombre et en clair.
- [x] `VButton`, `VIconButton`, `VNavPill`, `VTabBar`, `VIcon` et le socle `VFocusable` respectent leurs fiches.
- [x] Les boutons icône ont `Semantics` ou `tooltip` ; la galerie à 200 % de taille de texte ne déborde pas.

## Règles de gestion

Aucune RG de la spec. Règles design de CLAUDE.md : aucune valeur en dur, un widget par fiche avec préfixe `V`, widgets sans domaine ni Riverpod, focus visible (`focus-scale`, `shadow-focus`), thème sombre par défaut.

## Écrans et composants

| Plateforme | Maquette | Composants (fiches) |
| --- | --- | --- |
| PC | Galerie de développement, pas de maquette | Button, IconButton, NavPill, Icons, TvFocus (socle) |
| Mobile | Galerie de développement | TabBar, Button, IconButton, Icons |
| TV (jalon 4) | — | TvFocus (socle seulement) |

## Données

Aucune.

## Notes techniques

- Référence : `docs/design/CHARTE.md`, `tokens.json`, `components/<Comp>/README.md` et `preview.html`, correspondance dans `docs/design/README.md` (qui place aussi le socle TvFocus en T02).
- Icônes SVG dans `assets/icons/`, rendues par `flutter_svg`, trait `currentColor`.
- Flou du verre (`blur-glass`, `blur-bar`) : `BackdropFilter` ; surveiller le coût sur Android milieu de gamme.
- Chiffres tabulaires pour les horaires (lecteur, guide).

## Hors périmètre

- Les autres widgets sont créés par l'US qui en a besoin (CLAUDE.md : « Créer un composant quand une US en a besoin, pas avant »).

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Génération des tokens stable | unitaire (générateur sur un `tokens.json` réduit) | `test/tool/gen_tokens_test.dart` |
| `VerreTheme` sombre et clair | unitaire | `test/core/design/theme/verre_theme_test.dart` |
| Inter embarquée | widget (famille de police résolue) | `test/core/design/theme/verre_theme_test.dart` |
| `FormFactor` | unitaire (largeurs limites) | `test/core/design/layout/form_factor_test.dart` |
| Galerie en debug seulement | widget (routeur) | `test/core/design/gallery/gallery_route_test.dart` |
| Widgets conformes aux fiches | widget, un fichier par widget (variantes, états, focus) | `test/core/design/widgets/v_*_test.dart` |
| Sémantique et texte à 200 % | widget (`textScaler` 2.0, `Semantics`) | `test/core/design/widgets/accessibility_test.dart` |
