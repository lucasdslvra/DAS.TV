# 0017 — Navigation principale : `ShellRoute` simple, barre du haut posée par les écrans

**Statut** : accepté (06/12/2026)

**Contexte** : US14 pose la navigation principale (Accueil, Direct). Sur mobile, la barre d'onglets flotte en bas de tous les écrans de la navigation et disparaît dans le lecteur. Sur PC, la barre du haut (logo, pilule, boutons icône) se pose sur le hero de l'Accueil (PC-04), mais au-dessus du contenu dans Direct (PC-05). L'aperçu PC de Direct lit une chaîne tant que l'écran est monté, et s'arrête quand l'écran est démonté.

**Décision**

- Une `ShellRoute` de go_router regroupe `/home` et `/live`, et son cadre (`MainShell`) pose la barre d'onglets mobile. Le lecteur (`/live/play`) et l'ajout de source restent en dehors : la barre n'y apparaît pas.
- Pas de `StatefulShellRoute` : elle garderait Direct monté sous l'Accueil, et l'aperçu PC continuerait de jouer. Changer de section reconstruit l'écran, ce qui coûte peu ici.
- Sur PC, le routeur passe la barre du haut (`MainTopBar`) aux écrans par un paramètre `topBar`. Chaque écran la pose où sa maquette la met. Les features ne dépendent donc pas de `app/`.
- Sur mobile, le shell ajoute la hauteur de la barre d'onglets à `MediaQuery.padding.bottom`, et les listes en tiennent compte dans leur marge du bas.
- Les sections affichées sont celles de l'enum `MainSection`, en un seul endroit. Guide, Films et Séries s'y ajouteront avec leurs US. Les boutons Rechercher et Réglages passent par `mainActions`, et restent masqués tant que leur écran n'existe pas (US16, US15).
- Retour Android depuis Direct : retour à l'Accueil. Depuis l'Accueil, l'app se ferme.
- Au démarrage, `/` ouvre l'Accueil dès qu'une source existe, sinon l'écran provisoire (remplacé par US13). Les outils de développement passent par `/dev` et un bouton « Outils de développement », compilé seulement avec les routes de développement.

**Conséquences**

- Une nouvelle section demande une valeur de `MainSection`, une route dans la `ShellRoute` et, sur PC, une `MainTopBar` passée à l'écran.
- La position de défilement de Direct n'est pas gardée quand on passe par l'Accueil.
- Sur TV (jalon 4), la pilule ne doit apparaître qu'en haut de l'Accueil : `MainTopBar` reste posée par l'écran, ce qui le permet.
