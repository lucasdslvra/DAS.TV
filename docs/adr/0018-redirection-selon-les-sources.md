# 0018 — Écran Bienvenue : redirection go_router selon la présence de sources

**Statut** : accepté (06/12/2026)

**Contexte** : US13 demande l'écran Bienvenue tant qu'aucune source n'existe, l'Accueil dès la première, et le retour à l'écran Bienvenue si toutes les sources sont supprimées (US11). Jusqu'ici, un écran provisoire posé sur `/` lisait `hasSourcesProvider` et ouvrait l'Accueil (ADR 0017). Il ne savait pas renvoyer l'utilisateur ailleurs quand la dernière source disparaît.

**Décision**

- Une redirection globale de go_router, `redirectForSources` (fonction pure de `lib/app/router.dart`) :
  - tant que la base n'a pas répondu : pas de redirection, `/` reste un écran vide ;
  - sans source : `/welcome` pour toute route, sauf `/welcome/…`, `/sources/add` et `/dev/…` ;
  - avec au moins une source : `/` et `/welcome` ouvrent `/home`.
- Le routeur lit `hasSourcesProvider` dans le `ProviderScope` (`readHasSources`). `DastvApp` l'écoute, ce qui le garde en vie, et appelle `GoRouter.refresh()` à chaque changement. Une erreur de lecture compte comme « aucune source ».
- L'ajout de la première source se fait sous `/welcome/add` (`?mode=file` pour le fichier) : le retour revient à l'écran Bienvenue, et la fin de l'import ouvre l'Accueil. La source apparaît en base avant la fin de l'import, mais `/welcome/add` n'est pas redirigé : le formulaire reste affiché jusqu'au résumé.
- L'écran provisoire disparaît. `/dev` devient `DevToolsScreen` (galerie, prototypes), compilé seulement avec les routes de développement.

**Conséquences**

- US11 n'a rien à faire pour le retour à l'écran Bienvenue : supprimer la dernière source suffit.
- Un routeur construit par `buildRouter` hors d'un `ProviderScope` ne doit pas naviguer (les tests qui n'inspectent que la configuration restent possibles).
- Une nouvelle route ouverte sans source (jumelage TV, US09) doit être ajoutée à la liste de `redirectForSources`.
