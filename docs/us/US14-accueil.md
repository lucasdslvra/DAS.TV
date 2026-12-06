# US14 — Accueil et navigation principale

**Jalon** : J1 · **Version** : MVP · **Priorité** : P0 · **Statut** : En revue

> **US ajoutée (validée le 30/11/2026, ajoutée au MVP).** Les maquettes ont un écran Accueil peuplé et une navigation à 5 entrées ; la spec ne liste au MVP que l'« Accueil vide (onboarding) ». Écart validé : l'Accueil fait partie du MVP.

### Ce que dit la spec

- « L'application compte 6 écrans au MVP, plus 3 pour les films et séries en v1.2 » : aucun Accueil peuplé dans la liste.
- Charte, « Adapter aux écrans » : barre d'onglets en bas (mobile), pilule en haut (PC), pilule révélée en remontant (TV) ; hero plein écran sur PC et TV, carte vedette sur mobile.

## Récit

En tant qu'utilisateur, je veux qu'un écran d'accueil me montre d'un coup d'œil ce que je regarde le plus, pour lancer une chaîne sans parcourir la liste.

## Critères d'acceptation

- [x] La navigation principale n'affiche que les sections disponibles : au MVP, Accueil et Direct, plus Rechercher et Réglages en boutons icône. Guide arrive en v1.1 ; Films, Séries (PC) et Vidéothèque (mobile) en v1.2.
- [x] Le hero « En direct » présente la dernière chaîne regardée, à défaut le premier favori ; sans l'un ni l'autre, il est masqué. « Regarder » lance la chaîne.
- [x] L'Accueil montre une rangée « Chaînes favorites » ; « Tout voir » ouvre Direct sur l'onglet Favoris.
- [x] Une rangée vide est masquée.
- [x] Les chaînes des sources désactivées n'apparaissent pas.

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

### Décisions (06/12/2026, plan US14)

- Rechercher et Réglages sont masqués jusqu'à leur US (US16, US15) : aucun écran ne les porte encore. Ils ont leur place dans `mainActions`.
- Hero et carte vedette sans image : fond `surface-1` et couleurs du thème, au lieu du blanc `on-media`, illisible sur `surface-1` en thème clair. Le logo de la chaîne, s'il existe, se place à droite du texte (PC) ou en haut à droite (mobile). Le blanc `on-media` reviendra avec l'image (US04).
- Liste de zapping depuis l'Accueil : une tuile favorite zappe dans les favoris. Le hero zappe aussi dans les favoris si sa chaîne en fait partie, sinon dans toutes les chaînes. La lecture s'arrête à la fermeture du lecteur.
- Accueil sans hero ni favori : état vide « Votre accueil est encore vide », avec un bouton « Voir les chaînes » vers Direct.
- Navigation : `ShellRoute` simple, barre du haut posée par chaque écran ([ADR 0017](../adr/0017-navigation-principale.md)). Au démarrage, l'app ouvre l'Accueil dès qu'une source existe.
- La dernière chaîne regardée est lue par `HistoryRepository.watchLastWatched()` (servira à US10 et US12), pas par un dépôt `home` à part.

## Hors périmètre

- Rangée « Reprendre » : US08. Programme en cours : US04.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Navigation limitée aux sections disponibles | widget, app complète (PC et mobile, retour Android, lecteur sans barre) | `test/app/navigation_shell_test.dart` |
| Hero : dernière chaîne, sinon premier favori, sinon masqué ; « Regarder » | widget (dépôts simulés, PC et mobile) | `test/features/home/presentation/home_hero_test.dart` |
| Rangée favoris et « Tout voir » | widget, et app complète (Direct ouvert sur Favoris) | `test/features/home/presentation/home_screen_test.dart`, `test/app/navigation_shell_test.dart` |
| Rangée vide masquée | widget (et état vide de l'Accueil) | `test/features/home/presentation/home_screen_test.dart` |
| Sources désactivées exclues | base en mémoire (dernière chaîne ; les favoris passent par `FavoriteChannels`, déjà testé pour US03) | `test/features/channels/data/history_dao_test.dart` |
| Composants : tailles, focus, 200 % | widget | `test/core/design/widgets/v_hero_test.dart`, `v_rail_test.dart`, `v_channel_tile_test.dart`, `v_feature_card_test.dart` |
| Démarrage sur l'Accueil, outils de développement | widget, app complète | `test/app/boot_routes_test.dart` |
