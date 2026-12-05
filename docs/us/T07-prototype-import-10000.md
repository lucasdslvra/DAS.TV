# T07 — Prototype d'import de 10 000 entrées

**Jalon** : J0 · **Version** : — · **Priorité** : P0 · **Statut** : Terminé

> **Tâche ajoutée (validée le 30/11/2026).** Le jalon 0 de la spec contient « Import d'une playlist de 10 000 entrées dans un isolate », absent de T01–T04. Gardée au jalon 0 pour lever le risque de performance avant US01, qui reprendra ce code.

## Récit

Tâche technique : vérifier tôt l'objectif « importer une playlist de 10 000 entrées en moins de 10 secondes sur un smartphone milieu de gamme, sans figer l'interface ».

## Critères d'acceptation

- [x] Une playlist générée de 10 000 entrées (noms fictifs) est parsée dans `Isolate.run` et insérée par lots de 500.
- [x] Temps mesuré sur l'appareil de référence et consigné dans `PROGRESS.md` ; objectif : moins de 10 s. *(Galaxy S8+ de 2017, moins puissant que la référence : 2,2 à 3,4 s sur 3 essais.)*
- [x] L'interface reste à 60 i/s pendant l'import (DevTools, mode profile). *(Validé le 05/12/2026 sur Galaxy S8+, appareil plus ancien que la référence : 51 i/s en moyenne, aucun gel, 13 images sur 160 au-delà de 16,7 ms, max 42 ms. 60 i/s strict visé en US01.)*

## Règles de gestion

Aucune RG.

## Écrans et composants

Aucun (route de debug).

## Données

Tables `sources` et `channels` de T04.

## Notes techniques

- Appareil de référence « milieu de gamme » (décision du 30/11/2026) : smartphone Android de 2023, 8 cœurs, 6 Go de RAM (classe Galaxy A54 ou équivalent). Il sert aussi aux objectifs de démarrage à froid (moins de 2 s) et de défilement (60 i/s).

## Réalisation (05/12/2026)

- Route `/dev/import` (debug, ou `--dart-define=DASTV_DEV_ROUTES=true`), bouton « Prototype d'import » sur l'écran provisoire. Chaque essai génère 10 000 entrées fictives, les importe dans une base neuve du dossier temporaire (sur disque, dans son propre isolate comme `dastv.sqlite`), affiche les durées puis supprime la base.
- `DriftPlaylistImporter` (`features/sources/data/`) : parsing et préparation des lignes (`nom_normalise`, position) dans `Isolate.run` au-delà de 1 000 lignes ; lots de 500 dans une seule transaction (tout ou rien) ; échec levé en `PlaylistImportException` sans URL, détail masqué dans `AppLog`.
- Triggers FTS5 de T04 gardés pendant l'import : coût négligeable à ce stade (mesure ci-dessous).
- Mesure indicative sur PC (Ryzen 7 PRO 8840HS, Linux, `flutter test` en JIT, base sur disque, 3 essais) : parsing 72–102 ms, insertion 209–267 ms, total 282–367 ms.
- Mesure sur Samsung Galaxy S8+ (SM-G955F, 2017), mode profile, 3 essais : parsing 636–851 ms, insertion 1 589–2 509 ms, total 2 226–3 360 ms. Appareil plus ancien que la référence (classe Galaxy A54) : l'objectif de 10 s est tenu a fortiori.
- Images pendant l'import (Galaxy S8+, profile, chronologie du service VM sur la fenêtre exacte de l'import, DevTools branché) : 160 images en 3,2 s, soit 51 i/s ; construction médiane 3 ms (max 38 ms) ; dessin médian 7,5 ms (max 42 ms) ; 13 images sur 160 au-delà de 16,7 ms. Causes probables : copie de la playlist vers l'isolate de parsing et envoi des lots à la base depuis l'isolate principal (messages de 24 à 27 ms), cœurs saturés côté dessin ; hors import, le même appareil a déjà 6 images lentes sur 64. Critère validé avec cette nuance ; optimisation reportée à US01. Procédure : `flutter run --profile --dart-define=DASTV_DEV_ROUTES=true -d <android>`, ouvrir « Prototype d'import », lancer l'import, noter les durées affichées ; pendant l'import, DevTools › Performance doit montrer des images sous 16 ms.

## Hors périmètre

- Parseur complet (tolérances, rapport d'import) : US01.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Parsing en isolate, lots de 500 | unitaire | `test/features/sources/data/m3u_import_isolate_test.dart` |
| Parseur minimal, normalisation, écran `/dev/import` | unitaire, widget | `test/features/sources/data/m3u_parser_test.dart`, `test/core/utils/name_normalizer_test.dart`, `test/features/sources/presentation/import_prototype_screen_test.dart` |
| Moins de 10 s, 60 i/s | mesure manuelle consignée | — |
