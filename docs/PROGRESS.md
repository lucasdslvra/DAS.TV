# Avancement

Une ligne par US ou tâche. Un jalon ne démarre que quand le précédent est terminé (portes de la spec).
Statuts : À faire · En cours · En revue · Terminé · À valider (US candidate).

## Jalon 0 — Lever les risques techniques

| ID | Titre | Statut | Branche / PR | Notes |
| --- | --- | --- | --- | --- |
| T01 | Initialiser le projet : flutter create (android, ios, windows, linux), lints, arborescence, l10n fr/en, workflow `ci.yml` | À faire | | |
| T02 | Thème Verre : `tool/gen_tokens.dart`, `VerreTheme` (ThemeExtension), Inter embarquée, `FormFactor`, galerie `/dev/gallery`, premiers widgets (VButton, VIconButton, VNavPill, VTabBar) | À faire | | |
| T03 | Prototype lecture : `PlayerService` + media_kit, flux HLS de test, HTTP en clair (Android `network_security_config`, iOS ATS), reconnexion | À faire | | Lève le risque « HTTP bloqué sur iOS » |
| T04 | Socle données : `AppDatabase` drift et migrations, coffre sécurisé, client dio avec en-têtes par source, masquage des secrets dans les logs | À faire | | |

## Jalon 1 — MVP

| ID | Titre | Statut | Branche / PR | Notes |
| --- | --- | --- | --- | --- |
| US01 | Ajouter une playlist M3U | À faire | | |
| US02 | Regarder une chaîne | À faire | | |
| US03 | Retrouver mes chaînes (recherche, favoris) | À faire | | |

## Jalon 2 — v1.1 : EPG et Xtream

| ID | Titre | Statut | Branche / PR | Notes |
| --- | --- | --- | --- | --- |
| US04 | Voir le programme | À faire | | Dépend du repo `epg-pipeline` |
| US05 | Se connecter en Xtream | À faire | | |

## Jalon 3 — v1.2 : films et séries

| ID | Titre | Statut | Branche / PR | Notes |
| --- | --- | --- | --- | --- |
| US06 | Parcourir et lancer un film | À faire | | |
| US07 | Regarder une série épisode par épisode | À faire | | |
| US08 | Reprendre là où je me suis arrêté | À faire | | |

## Jalon 4 — Version TV

| ID | Titre | Statut | Branche / PR | Notes |
| --- | --- | --- | --- | --- |
| US09 | Ajouter une source depuis mon téléphone (QR code) | À faire | | |
| US10 | Retrouver ma chaîne en allumant la TV | À faire | | |

## À traiter

Ce qui a été repéré pendant une US mais sort de son périmètre.

- 
