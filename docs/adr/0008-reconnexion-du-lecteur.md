# 0008 — Reconnexion et wakelock du lecteur

**Statut** : accepté (04/12/2026)

**Contexte** : la spec demande, après une coupure réseau, 3 tentatives de reconnexion à délai croissant puis un message, et un écran allumé pendant la lecture seulement. media_kit ne signale pas une « coupure » : il remonte des lignes d'erreur du journal mpv (dont des erreurs de décodage sans gravité), une fin de flux, et un état de mise en mémoire tampon.

**Décision**

- La logique vit dans `EnginePlayerService` (`features/player/data/`), au-dessus d'une interface `PlayerEngine` que media_kit implémente. Elle ne dépend pas du moteur : un passage à libVLC la garde.
- **Comptent comme une coupure** : une erreur pendant l'ouverture, la mise en mémoire tampon ou une reconnexion ; la fin d'un direct ; un flux qui ne montre aucune image pendant 15 s (ouverture ou mise en mémoire tampon). Une erreur isolée pendant une lecture fluide est ignorée.
- **Délais** : 1 s, 2 s puis 4 s avant chaque tentative ; un direct est rouvert tel quel, un contenu à la demande reprend à la dernière position. Une image qui avance remet le compteur à zéro. Après le 3ᵉ échec, l'état passe à `failed` (`PlayerFailureKind.network`). Un format non reconnu échoue tout de suite (`unsupported`), sans reconnexion.
- **Erreurs** : `PlayerFailure` ne porte qu'un type, jamais le message de mpv, qui peut contenir l'URL et ses identifiants (ADR 0002).
- **Wakelock** : `wakelock_plus` actif pendant l'ouverture, la lecture, la mise en mémoire tampon et la reconnexion ; coupé à la pause, à la fin, à l'échec, à l'arrêt et à la libération. Le wakelock propre au widget `Video` de media_kit est désactivé.
- **Tests** : moteur, wakelock et horloge simulés (`test/features/player/data/`). Pas de `fake_async` (paquet hors stack) : le délai est injecté.

**Conséquences** : les seuils (15 s, 1/2/4 s) sont des constantes de `EnginePlayerService`, à ajuster après les essais réels. RG16 (jalon 4, démarrage en 10 s sans boucle de reconnexion) demandera un réglage propre à ce cas.
