# US13 — Découvrir l'app au premier lancement

**Jalon** : J1 · **Version** : MVP · **Priorité** : P0 · **Statut** : En revue

> **US ajoutée (validée le 30/11/2026).** La spec liste l'écran « Accueil vide (onboarding) » parmi les écrans du MVP, sans US.

### Ce que dit la spec

- Écran « Accueil vide (onboarding) » : « Premier lancement sans source | Explication courte, bouton « Ajouter une source », rappel que l'app ne fournit aucun contenu ».
- « Un utilisateur qui possède déjà une URL de playlist doit regarder sa première chaîne en moins de 1 minute. »
- Positionnement : « Mention visible dans l'app et le README du repo : « Cette application ne fournit aucun contenu. » »

## Récit

En tant que nouvel utilisateur, je veux comprendre l'app et ajouter ma première source sans chercher, pour regarder une chaîne en moins d'une minute.

## Critères d'acceptation

- [x] Sans aucune source, l'app ouvre l'écran Bienvenue.
- [x] L'écran explique le principe en une phrase, propose « Playlist M3U » et « Fichier local », et affiche « PhoneTv ne fournit aucun contenu. »
- [x] Le choix « Compte Xtream Codes » est masqué jusqu'à la v1.1 (US05).
- [x] Dès qu'une source est importée, l'app ouvre l'Accueil (US14) ; l'écran Bienvenue ne revient plus tant qu'il reste une source.
- [x] Si toutes les sources sont supprimées, l'app revient à l'écran Bienvenue.

## Règles de gestion

Aucune RG de la spec.

## Écrans et composants

| Plateforme | Maquette | Composants (fiches) |
| --- | --- | --- |
| PC | `docs/design/screens/pc/PC-01-Bienvenue.dc.html` (choix Playlist M3U, Compte Xtream Codes, Fichier local) | VNavPill (barre réduite), VEmptyState, VSourceCard (cartes de choix), VIconButton |
| Mobile | `docs/design/screens/mobile/MO-01-Bienvenue.dc.html` | VEmptyState, VButton |
| TV (jalon 4) | `docs/design/screens/tv/TV-01-Bienvenue.dc.html` (jumelage, voir US09) | VTvPairing, VButton, VFocusable |

## Données

Nombre de sources (`sources`).

## Notes techniques

- Redirection `go_router` selon la présence d'au moins une source.
- Feature `onboarding`.

### Décisions (06/12/2026, plan US13)

- Le nom affiché reste « dastv » : « Bienvenue sur dastv », « dastv ne fournit aucun contenu. »
- Texte de PC et mobile : « Ajoutez la playlist fournie par votre opérateur pour retrouver vos chaînes. » Ni compte, ni guide, ni films avant les v1.1 et v1.2.
- La note est « dastv ne fournit aucun contenu. » sur PC aussi (PC-01 a une phrase plus longue).
- Réglages, dans la barre de PC-01, est masqué jusqu'à US15, comme dans US14.
- Cartes de choix : `VSourceCard.choice`. La ligne de l'écran Sources (fiche Carte source) arrive avec US11.
- « Fichier local » et « Importer un fichier .m3u » ouvrent le formulaire d'ajout sur l'onglet Fichier (nom et options avancées restent disponibles), à `/welcome/add?mode=file`. Annuler revient à l'écran Bienvenue.
- Le premier import ouvre l'Accueil ; un import lancé depuis Direct ouvre toujours Direct (US01).
- Redirection go_router selon `hasSourcesProvider` ([ADR 0018](../adr/0018-redirection-selon-les-sources.md)). L'ancien écran provisoire ne garde que les outils de développement (`/dev`).
- TV : mise en page PC en attendant l'écran de jumelage (US09).

## Hors périmètre

- Formulaire d'ajout : US01. Jumelage TV : US09.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Sans source : écran Bienvenue | widget, app complète (PC et mobile, routes de la navigation redirigées) ; unitaire `redirectForSources` | `test/features/onboarding/presentation/welcome_redirect_test.dart` |
| Texte, choix, mention « aucun contenu » | widget (fr et en, PC et mobile, 200 %), et chaque choix ouvre le formulaire dans son mode | `test/features/onboarding/presentation/welcome_screen_test.dart`, `welcome_redirect_test.dart` |
| Xtream masqué au MVP | widget (fr et en, PC et mobile) | `test/features/onboarding/presentation/welcome_screen_test.dart` |
| Après import : Accueil | widget, app complète (import par URL, puis `/welcome` et `/` renvoient à l'Accueil) | `test/features/onboarding/presentation/welcome_redirect_test.dart` |
| Toutes les sources supprimées : retour à Bienvenue | widget, app complète (depuis l'Accueil et depuis Direct) | `test/features/onboarding/presentation/welcome_redirect_test.dart` |
| Composant carte de choix : tailles, focus, 200 % | widget | `test/core/design/widgets/v_source_card_test.dart` |
| Outils de développement accessibles avec ou sans source | widget, app complète | `test/app/boot_routes_test.dart` |
