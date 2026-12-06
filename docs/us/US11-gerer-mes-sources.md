# US11 — Gérer mes sources

**Jalon** : J1 · **Version** : MVP · **Priorité** : P0 · **Statut** : En revue

> **US ajoutée (validée le 30/11/2026).** La spec n'a pas d'US pour cette fonctionnalité, mais la met au MVP. Récit et critères rédigés à partir des passages ci-dessous.

### Ce que dit la spec

- Périmètre : « P0 | Plusieurs sources, activation/désactivation | MVP ».
- Écran Sources : « Liste des sources, ajout M3U / Xtream, rafraîchissement, suppression, URL EPG associée ».
- RG4 (rafraîchissement automatique) n'est portée par aucune US de la spec.

## Récit

En tant qu'utilisateur, je veux gérer plusieurs sources et activer ou désactiver chacune pour ne voir que les chaînes qui m'intéressent.

## Critères d'acceptation

- [x] L'écran Sources liste chaque source avec son type, son nombre de chaînes, sa dernière mise à jour et son état (à jour, mise à jour en cours, erreur, désactivée).
- [x] Désactiver une source masque ses chaînes dans la liste, la recherche, les favoris, l'accueil et le zapping sans supprimer ses données ; la réactiver les rétablit.
- [x] « Rafraîchir maintenant » relance l'import ; favoris et historique sont conservés.
- [x] Au lancement, une source active mise à jour il y a plus de 24 h se rafraîchit en arrière-plan, sans bloquer l'interface.
- [x] Une source en erreur affiche ce qui s'est passé et un bouton « Réessayer ».
- [x] Supprimer une source demande confirmation, puis efface ses chaînes, ses favoris, son historique et ses identifiants du coffre.
- [x] « Modifier » permet de changer le nom (refusé s'il est déjà pris), l'URL, l'URL EPG et les en-têtes User-Agent / Referer.
- [x] Hors ligne, les chaînes déjà importées restent consultables.

## Règles de gestion

- **RG1** — Une source a un nom unique, un type (M3U ou Xtream) et une URL EPG facultative.
- **RG2** — Une chaîne est identifiée par la paire source + URL de flux ; deux sources peuvent contenir la même chaîne.
- **RG4** — Une source se rafraîchit au lancement si sa dernière mise à jour date de plus de 24 h ; les favoris survivent au rafraîchissement.

## Écrans et composants

| Plateforme | Maquette | Composants (fiches) |
| --- | --- | --- |
| PC | `docs/design/screens/pc/PC-03-Sources.dc.html` | VNavPill, VSourceCard, VToggle, VBadge, VProgress, VButton, VIconButton, VToast, VDialog (confirmation) |
| Mobile | `docs/design/screens/mobile/MO-03-Sources.dc.html` (« Balayez une source vers la gauche pour la modifier ou la supprimer ») | VMobileHeader, VSourceCard, VToggle, VBadge, VProgress, VToast, VDialog |
| TV (jalon 4) | `docs/design/screens/tv/TV-03-Sources.dc.html` (liste + détail : « Rafraîchir maintenant », « Source active », « Supprimer la source ») | VSourceCard, VToggle, VSettingsGroup, VFocusable |

## Données

`sources` (active, maj_le), `channels`, `favorites`, `history`. Pas de nouvelle table.

## Notes techniques

- Le rafraîchissement remplace les chaînes de la source dans une transaction ; favoris et historique tiennent par la clé stable source + URL.
- Rafraîchissements au lancement exécutés l'un après l'autre, en arrière-plan, pour limiter la charge réseau et base.
- Source « fichier local » : pas de rafraîchissement automatique ; « Rafraîchir » redemande le fichier (US01).
- L'URL EPG est modifiable dès le MVP, mais n'est exploitée qu'en v1.1 (US04).
- Hors ligne : un rafraîchissement qui échoue garde les chaînes existantes et passe la source en état « erreur ».

## Hors périmètre

- Ajout d'une source : US01 (M3U), US05 (Xtream), US09 (TV).

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Liste avec type, nombre, mise à jour, état | widget | `test/features/sources/presentation/sources_screen_test.dart` |
| Désactivation masque partout, réactivation rétablit | base en mémoire (requêtes filtrées par `active`) | `test/features/sources/data/source_activation_test.dart` |
| Rafraîchir conserve favoris et historique | base en mémoire | `test/features/sources/data/source_refresh_test.dart` |
| Rafraîchissement au lancement si plus de 24 h | unitaire (horloge simulée) | `test/features/sources/data/startup_refresh_test.dart` |
| Erreur et « Réessayer » | widget | `test/features/sources/presentation/sources_screen_test.dart` |
| Suppression avec confirmation, données et coffre effacés | base en mémoire + coffre simulé + widget | `test/features/sources/data/source_delete_test.dart` |
| Modification, nom unique | unitaire + widget | `test/features/sources/presentation/edit_source_test.dart` |
| Hors ligne | unitaire (dio en erreur réseau) | `test/features/sources/data/source_refresh_test.dart` |
| Accès depuis la navigation, suppression de la dernière source | widget | `test/app/navigation_shell_test.dart` |
| Rafraîchissement au lancement sans bloquer l'Accueil | widget | `test/app/boot_routes_test.dart` |
| VToggle, VDialog, VSourceCard.row, VOptionsPanel.menu | widget | `test/core/design/widgets/` |
