# 0006 — Thème Verre en Flutter

**Statut** : accepté (30/11/2026)

**Contexte** : T02 traduit le design system « Verre » (`docs/design/`) en Flutter, avec la règle « aucune valeur en dur ». Quatre points ne sont pas tranchés par la spec ni par la charte.

**Décision**

1. **Tokens générés.** `tool/gen_tokens.dart` lit `docs/design/tokens.json` et écrit `lib/core/design/tokens/verre_tokens.g.dart` (classes `VerreColors`, `VerreTextStyles`, `VerreSpacing`, `VerreRadii`, `VerreShadows`, `VerreEffects`), formaté par `dart format`. `--check` échoue si le fichier n'est plus à jour ; la CI le lance. `VerreTheme` (ThemeExtension) les regroupe, accessibles par `context.verre`. Conversions : `em` × taille de police, `line-height` en hauteur relative, ombres CSS en `BoxShadow` (anneau = `spreadRadius`), flou CSS repris comme `blurRadius` ; `blur()` de `backdrop-filter` repris comme écart type.
2. **Dimensions des composants.** Les tailles propres aux composants (bouton 52/40 px, bouton icône 46/40/52 px, barre d'onglets 64 px, focus du bouton icône à 1.1, marge TV de 54 px…) ne sont pas dans `tokens.json`. Elles sont regroupées dans `lib/core/design/theme/verre_metrics.dart`, reprises de `components/bundle.css` ; `tokens.json` n'est pas modifié.
3. **FormFactor.** Mobile si le petit côté de la fenêtre est sous 600 px, PC sinon. La TV n'est pas déduite de la taille : elle est injectée (`VerreLayout`) en attendant la détection Android TV du jalon 4.
4. **Texte agrandi.** Hauteurs des boutons et de la barre d'onglets en minimum, pas en valeur fixe. Les libellés de la barre d'onglets sont réduits (`FittedBox`) plutôt que de déborder ; la pilule de navigation défile horizontalement si la place manque.

Le verre utilise `BackdropFilter` (flou + saturation). Ses ombres ne sont dessinées qu'à l'extérieur de la forme, comme `box-shadow`, pour ne pas assombrir le verre.

**Conséquences** : un garde-fou (`test/architecture/design_tokens_test.dart`) interdit couleurs, tailles de texte, rayons et flous littéraux dans `lib/` hors `tokens/` et `theme/`. Le coût de `BackdropFilter` sur Android milieu de gamme reste à mesurer quand les écrans existeront.
