# 0012 — Lecteur direct partagé, plein écran natif, historique à la première image

**Statut** : accepté (05/12/2026)

**Contexte** : US02 lance une chaîne dans l'aperçu de l'écran Direct sur PC (PC-05), puis en plein écran (PC-11), et directement en plein écran sur mobile (MO-11), en paysage forcé. Le passage de l'aperçu au plein écran ne doit pas couper la lecture. Le plein écran du système (fenêtre PC, orientation et barres système sur mobile) n'a pas de paquet dans la stack. L'historique est limité à 50 chaînes.

**Décision**

- **Un seul `PlayerService`** pour l'app (`playerServiceProvider`). Il est créé à la première lecture et partagé par l'aperçu et le lecteur plein écran, via `LivePlayerController` (Riverpod). Le contrôleur garde la file de zapping (`LiveQueue`, la liste affichée au lancement, figée), applique la langue audio préférée, écrit l'historique et relaie l'état du lecteur. La reconnexion reste dans `EnginePlayerService` (ADR 0008).
- **Fermer le plein écran** ramène à l'aperçu sans couper la lecture sur PC. Sans aperçu (mobile, fenêtre PC étroite), la lecture s'arrête. C'est l'écran Direct qui décide, au retour de la route `/live/play`.
- **Plein écran du système** : interface `ScreenMode` dans le domaine. Elle est implémentée dans `player/data/` par `defaultEnterNativeFullscreen` et `defaultExitNativeFullscreen` de media_kit_video, déjà dans la stack : plein écran de la fenêtre sous Windows, Linux et macOS ; paysage et mode immersif sous Android et iOS. Le lecteur y entre à l'ouverture et en sort à la fermeture.
- **Historique** : une ligne écrite à la première image de chaque lancement (`PlaybackStatus.playing`), et non à l'ouverture. Un zapping rapide ou une chaîne morte n'occupent pas les 50 places. Une mise à jour remplace la date (une ligne par chaîne), puis une purge garde les 50 plus récentes, dans une seule transaction.
- **En-têtes HTTP** : le dépôt des chaînes fusionne chaîne puis source ; le contrôleur complète avec le réglage par défaut (`defaultHeadersProvider`).

**Conséquences**

- Un seul flux décodé à la fois, ce qui tient le budget mémoire. Le prototype `/dev/player` garde son propre lecteur.
- Un double-clic sur une ligne retarde le clic simple du délai de double tap (300 ms) sur PC, pour l'aperçu seulement.
- `ScreenMode` absorbe les erreurs de plateforme (media_kit_video les journalise). Un échec du plein écran laisse la lecture en fenêtre.
