# US10 — Retrouver ma chaîne en allumant la TV

**Jalon** : J4 · **Version** : v2.1 (reportée le 14/12/2026) · **Priorité** : P2 · **Statut** : À faire

## Récit

En tant qu'utilisateur TV, je veux que l'app reprenne directement la dernière chaîne.

## Critères d'acceptation

- [ ] Réglage activé : l'app ouvre la dernière chaîne live en plein écran dès le démarrage.
- [ ] Le bouton Retour depuis ce lecteur mène à la liste des chaînes, pas à la sortie de l'app.
- [ ] Réglage désactivé : l'app ouvre l'accueil.
- [ ] Chaîne indisponible : comportement de RG16.

## Règles de gestion

- **RG15** — Le réglage « Lancer la dernière chaîne au démarrage », dans Réglages TV, rouvre en plein écran la dernière chaîne live regardée. Il est désactivé par défaut ; les films et séries ne sont pas concernés.
- **RG16** — Si cette chaîne est introuvable (source supprimée ou désactivée) ou ne démarre pas en 10 s, l'app ouvre l'accueil avec un message, sans boucle de reconnexion.

## Écrans et composants

| Plateforme | Maquette | Composants (fiches) |
| --- | --- | --- |
| PC | — | — |
| Mobile | — | — |
| TV | `docs/design/screens/tv/TV-14-Reglages.dc.html` (« Lancer la dernière chaîne au démarrage »), `TV-11-Lecteur-direct.dc.html`, `TV-05-Direct.dc.html` (cible du Retour), `TV-04-Accueil.dc.html` (message RG16) | VSettingsGroup, VToggle, VPlayerControls, VToast, VFocusable |

## Données

- `history` : dernière chaîne live (channel_key, vu_le), alimentée par US02.
- Réglage `launch_last_channel` (booléen, faux par défaut) dans la table `settings` ([ADR 0003](../adr/0003-reglages-dans-drift.md)).

## Notes techniques

- Au démarrage, la lecture ne doit pas relancer la reconnexion automatique de US02 (RG16 : « sans boucle de reconnexion ») ; délai maximal de 10 s.
- Pile de navigation `go_router` construite pour que Retour mène à Direct.

## Hors périmètre

- Jumelage par QR code : US09.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Réglage activé : dernière chaîne en plein écran | widget (routeur, historique simulé) | `test/features/settings/presentation/launch_last_channel_test.dart` |
| Retour mène à la liste des chaînes | widget (pile de navigation) | `test/features/settings/presentation/launch_last_channel_test.dart` |
| Réglage désactivé : accueil | widget | `test/features/settings/presentation/launch_last_channel_test.dart` |
| Chaîne indisponible : RG16 | widget (source désactivée ; `PlayerService` factice muet 10 s) | `test/features/settings/presentation/launch_last_channel_fallback_test.dart` |
