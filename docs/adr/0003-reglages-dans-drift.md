# 0003 — Réglages dans une table drift

**Statut** : accepté (30/11/2026)

**Contexte** : la spec prévoit des réglages (thème, langue, en-têtes par défaut, mémoire tampon, langue audio, rapports de plantage, dernière chaîne au démarrage…) sans dire où les stocker. `shared_preferences` n'est pas dans la stack.

**Décision** : une table `settings` (clé texte unique, valeur texte JSON, maj_le) dans `AppDatabase`. Un dépôt typé dans `features/settings/data/` expose chaque réglage avec sa valeur par défaut ; un provider Riverpod le diffuse aux écrans.

**Conséquences** : pas de dépendance supplémentaire ; les réglages suivent les migrations drift et sont testables en base en mémoire. Aucun secret dans cette table (coffre seulement).
