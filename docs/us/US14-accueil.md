# US14 — Accueil et navigation principale

**Jalon** : J1 · **Version** : MVP · **Priorité** : P0 · **Statut** : À faire

> **US ajoutée (validée le 30/11/2026, ajoutée au MVP).** Les maquettes ont un écran Accueil peuplé et une navigation à 5 entrées ; la spec ne liste au MVP que l'« Accueil vide (onboarding) ». Écart validé : l'Accueil fait partie du MVP.

### Ce que dit la spec

- « L'application compte 6 écrans au MVP, plus 3 pour les films et séries en v1.2 » : aucun Accueil peuplé dans la liste.
- Charte, « Adapter aux écrans » : barre d'onglets en bas (mobile), pilule en haut (PC), pilule révélée en remontant (TV) ; hero plein écran sur PC et TV, carte vedette sur mobile.

## Récit

En tant qu'utilisateur, je veux qu'un écran d'accueil me montre d'un coup d'œil ce que je regarde le plus, pour lancer une chaîne sans parcourir la liste.

## Critères d'acceptation

- [ ] La navigation principale n'affiche que les sections disponibles : au MVP, Accueil et Direct, plus Rechercher et Réglages en boutons icône. Guide arrive en v1.1 ; Films, Séries (PC) et Vidéothèque (mobile) en v1.2.
- [ ] Le hero « En direct » présente la dernière chaîne regardée, à défaut le premier favori ; sans l'un ni l'autre, il est masqué. « Regarder » lance la chaîne.
- [ ] L'Accueil montre une rangée « Chaînes favorites » ; « Tout voir » ouvre Direct sur l'onglet Favoris.
- [ ] Une rangée vide est masquée.
- [ ] Les chaînes des sources désactivées n'apparaissent pas.

## Règles de gestion

Aucune RG de la spec.

## Écrans et composants

| Plateforme | Maquette | Composants (fiches) |
| --- | --- | --- |
| PC | `docs/design/screens/pc/PC-04-Accueil.dc.html` | VNavPill, VHero, VRail, VChannelTile, VBadge, VButton, VIconButton |
| Mobile | `docs/design/screens/mobile/MO-04-Accueil.dc.html` | VMobileHeader, VFeatureCard, VRail, VChannelTile, VBadge, VTabBar |
| TV (jalon 4) | `docs/design/screens/tv/TV-04-Accueil.dc.html` | VNavPill, VHero, VRail, VMediaCard, VFocusable |

## Données

`history` (dernière chaîne), `favorites`, `channels`.

## Notes techniques

- Feature `home`. La navigation (shell `go_router`, `VNavPill` / `VTabBar`) est posée ici et servira aux US suivantes.
- Sans EPG (avant v1.1), le hero n'a ni programme ni image : logo de la chaîne sur fond `surface-1` et nom de la chaîne. Programme en cours, temps restant et image arrivent avec US04.
- Rangées v1.2 (« Reprendre », « Films ajoutés récemment », « Séries ») : US06 à US08. Rangée « Récents » : selon la décision de US12.

## Hors périmètre

- Rangée « Reprendre » : US08. Programme en cours : US04.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Navigation limitée aux sections disponibles | widget (PC et mobile) | `test/app/navigation_shell_test.dart` |
| Hero : dernière chaîne, sinon premier favori, sinon masqué | widget (dépôts simulés) | `test/features/home/presentation/home_hero_test.dart` |
| Rangée favoris et « Tout voir » | widget | `test/features/home/presentation/home_screen_test.dart` |
| Rangée vide masquée | widget | `test/features/home/presentation/home_screen_test.dart` |
| Sources désactivées exclues | base en mémoire | `test/features/home/data/home_repository_test.dart` |
