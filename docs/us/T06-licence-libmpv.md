# T06 — Vérifier la licence de libmpv et choisir celle du projet

**Jalon** : J0 · **Version** : — · **Priorité** : P0 · **Statut** : À faire

> **Tâche ajoutée (validée le 30/11/2026).** Le jalon 0 de la spec contient « Vérification de la licence des binaires libmpv », absente de T01–T04. Critères proposés à partir de la spec.

## Récit

Tâche technique : établir sous quelle licence sont compilés les binaires libmpv fournis par `media_kit_libs_video` sur chaque plateforme, et en déduire la licence du projet.

## Critères d'acceptation

- [ ] La licence (LGPL ou GPL) des binaires libmpv embarqués est établie pour Android, iOS, Windows et Linux, avec les sources consultées.
- [ ] Un ADR `docs/adr/NNNN-licence-du-projet.md` fixe la licence du projet (GPL-3.0 ou MIT) et les conséquences (bibliothèque remplaçable en LGPL).
- [ ] Le fichier `LICENSE` est ajouté au dépôt.

## Règles de gestion

Aucune RG. Spec § Licences et question ouverte « Quelle licence pour le projet : GPL-3.0 ou MIT ? ».

## Écrans et composants

Aucun (l'écran Licences de l'app relève de US15).

## Données

Aucune.

## Notes techniques

Recherche documentaire, pas de code.

## Hors périmètre

—

## Tests prévus

Sans objet.
