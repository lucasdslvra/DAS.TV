# 0008 — Reconnexion et wakelock du lecteur

**Statut** : accepté (04/12/2026)

**Contexte** : la spec demande, après une coupure réseau, 3 tentatives de reconnexion à délai croissant puis un message, et un écran allumé pendant la lecture seulement. media_kit ne signale pas une « coupure » : il remonte des lignes d'erreur du journal mpv (dont des erreurs de décodage sans gravité), une fin de flux, et un état de mise en mémoire tampon.

**Décision**

- La logique vit dans `EnginePlayerService` (`features/player/data/`), au-dessus d'une interface `PlayerEngine` que media_kit implémente. Elle ne dépend pas du moteur : un passage à libVLC la garde.
- **Comptent comme une coupure** : la fin d'un direct en cours de lecture ; un flux qui ne montre aucune image pendant 15 s (ouverture ou mise en mémoire tampon) ; une erreur pendant l'ouverture, la mise en mémoire tampon ou une reconnexion, ou une fin de flux avant la première image, **suivie de 5 s sans image qui avance**. Une erreur pendant une lecture fluide est ignorée.
- **Erreurs retenues** : seules les lignes d'erreur mpv qui concernent l'accès au flux (`stream`, `ffmpeg` réseau, `cplayer`, démultiplexeur). Celles des décodeurs et des sorties audio et vidéo (`vd`, `ad`, `vo`, `ao`, périphérique audio absent, décodage matériel) sont ignorées.
- **Pourquoi le délai de grâce** : au premier passage du job `ios-prototype` (04/12/2026), les deux flux de test ont échoué en 4 erreurs immédiates, alors que la playlist se chargeait en HTTP par `dart:io`. Hypothèse, à confirmer par le journal mpv que le test affiche désormais : libmpv signale des erreurs sans gravité pendant l'ouverture (sortie audio absente sur le simulateur, tentative IPv6 avant IPv4…), et les compter tout de suite comme coupures épuisait les 3 tentatives avant la première image.
- **Délais** : 1 s, 2 s puis 4 s avant chaque tentative ; un direct est rouvert tel quel, un contenu à la demande reprend à la dernière position. Une image qui avance remet le compteur à zéro. Après le 3ᵉ échec, l'état passe à `failed` (`PlayerFailureKind.network`). Un format non reconnu échoue tout de suite (`unsupported`), sans reconnexion.
- **Erreurs** : `PlayerFailure` ne porte qu'un type, jamais le message de mpv, qui peut contenir l'URL et ses identifiants (ADR 0002).
- **Wakelock** : `wakelock_plus` actif pendant l'ouverture, la lecture, la mise en mémoire tampon et la reconnexion ; coupé à la pause, à la fin, à l'échec, à l'arrêt et à la libération. Le wakelock propre au widget `Video` de media_kit est désactivé.
- **Tests** : moteur, wakelock et horloge simulés (`test/features/player/data/`). Pas de `fake_async` (paquet hors stack) : le délai est injecté.

**Conséquences** : les seuils (15 s, 5 s, 1/2/4 s) sont des constantes de `EnginePlayerService`, à ajuster après les essais réels. RG16 (jalon 4, démarrage en 10 s sans boucle de reconnexion) demandera un réglage propre à ce cas.
