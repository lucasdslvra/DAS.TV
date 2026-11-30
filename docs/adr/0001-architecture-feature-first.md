# 0001 — Architecture feature-first en trois couches

**Statut** : accepté

**Contexte** : la spec impose Flutter, Riverpod, drift et un code organisé par fonctionnalité, découpé en présentation, domaine et données, avec un lecteur remplaçable (media_kit puis éventuellement libVLC).

**Décision** : un dossier par feature sous `lib/features/`, chacun avec `domain/`, `data/` et `presentation/` ; le transverse dans `lib/core/` ; le design system Verre dans `lib/core/design/`, généré à partir de `docs/design/tokens.json`.

**Conséquences** : le domaine reste testable sans Flutter ; changer de moteur de lecture ne touche que `features/player/data/` ; les widgets du design system sont réutilisés tels quels par la version TV.
