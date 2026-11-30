# US13 — Découvrir l'app au premier lancement

**Jalon** : J1 · **Version** : MVP · **Priorité** : P0 · **Statut** : À faire

> **US ajoutée (validée le 30/11/2026).** La spec liste l'écran « Accueil vide (onboarding) » parmi les écrans du MVP, sans US.

### Ce que dit la spec

- Écran « Accueil vide (onboarding) » : « Premier lancement sans source | Explication courte, bouton « Ajouter une source », rappel que l'app ne fournit aucun contenu ».
- « Un utilisateur qui possède déjà une URL de playlist doit regarder sa première chaîne en moins de 1 minute. »
- Positionnement : « Mention visible dans l'app et le README du repo : « Cette application ne fournit aucun contenu. » »

## Récit

En tant que nouvel utilisateur, je veux comprendre l'app et ajouter ma première source sans chercher, pour regarder une chaîne en moins d'une minute.

## Critères d'acceptation

- [ ] Sans aucune source, l'app ouvre l'écran Bienvenue.
- [ ] L'écran explique le principe en une phrase, propose « Playlist M3U » et « Fichier local », et affiche « PhoneTv ne fournit aucun contenu. »
- [ ] Le choix « Compte Xtream Codes » est masqué jusqu'à la v1.1 (US05).
- [ ] Dès qu'une source est importée, l'app ouvre l'Accueil (US14) ; l'écran Bienvenue ne revient plus tant qu'il reste une source.
- [ ] Si toutes les sources sont supprimées, l'app revient à l'écran Bienvenue.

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

## Hors périmètre

- Formulaire d'ajout : US01. Jumelage TV : US09.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Sans source : écran Bienvenue | widget (routeur, base vide) | `test/features/onboarding/presentation/welcome_redirect_test.dart` |
| Texte, choix, mention « aucun contenu » | widget (fr et en) | `test/features/onboarding/presentation/welcome_screen_test.dart` |
| Xtream masqué au MVP | widget | `test/features/onboarding/presentation/welcome_screen_test.dart` |
| Après import : Accueil | widget (routeur) | `test/features/onboarding/presentation/welcome_redirect_test.dart` |
| Toutes les sources supprimées : retour à Bienvenue | widget (routeur) | `test/features/onboarding/presentation/welcome_redirect_test.dart` |
