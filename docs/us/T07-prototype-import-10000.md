# T07 — Prototype d'import de 10 000 entrées

**Jalon** : J0 · **Version** : — · **Priorité** : P0 · **Statut** : À faire

> **Tâche ajoutée (validée le 30/11/2026).** Le jalon 0 de la spec contient « Import d'une playlist de 10 000 entrées dans un isolate », absent de T01–T04. Gardée au jalon 0 pour lever le risque de performance avant US01, qui reprendra ce code.

## Récit

Tâche technique : vérifier tôt l'objectif « importer une playlist de 10 000 entrées en moins de 10 secondes sur un smartphone milieu de gamme, sans figer l'interface ».

## Critères d'acceptation

- [ ] Une playlist générée de 10 000 entrées (noms fictifs) est parsée dans `Isolate.run` et insérée par lots de 500.
- [ ] Temps mesuré sur l'appareil de référence et consigné dans `PROGRESS.md` ; objectif : moins de 10 s.
- [ ] L'interface reste à 60 i/s pendant l'import (DevTools, mode profile).

## Règles de gestion

Aucune RG.

## Écrans et composants

Aucun (route de debug).

## Données

Tables `sources` et `channels` de T04.

## Notes techniques

- Appareil de référence « milieu de gamme » (décision du 30/11/2026) : smartphone Android de 2023, 8 cœurs, 6 Go de RAM (classe Galaxy A54 ou équivalent). Il sert aussi aux objectifs de démarrage à froid (moins de 2 s) et de défilement (60 i/s).

## Hors périmètre

- Parseur complet (tolérances, rapport d'import) : US01.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Parsing en isolate, lots de 500 | unitaire | `test/features/sources/data/m3u_import_isolate_test.dart` |
| Moins de 10 s, 60 i/s | mesure manuelle consignée | — |
