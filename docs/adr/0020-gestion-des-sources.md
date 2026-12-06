# 0020 — Gestion des sources : file de rafraîchissement unique, état en mémoire, accès provisoire

**Statut** : accepté (06/12/2026)

**Contexte** : US11 ajoute l'écran Sources (PC-03, MO-03) : activer ou désactiver une source, la rafraîchir, la modifier, la supprimer. Elle demande aussi le rafraîchissement au lancement des sources de plus de 24 h (RG4), en arrière-plan. La maquette place l'écran sous Réglages, qui n'existe pas avant US15. Le modèle de données n'a ni colonne d'état ni colonne d'erreur, et l'US ne prévoit pas de nouvelle table.

**Décision**

- **Rafraîchissement** : `PlaylistImporter.refreshSource` reprend le chemin de l'import (US01, ADR 0011). Le parsing a lieu hors de l'isolate principal au-delà de 1 000 lignes, et l'insertion se fait par lots de 500. Une seule transaction supprime les chaînes de la source, insère les nouvelles et met à jour `maj_le`. Favoris et historique ne sont pas touchés : ils tiennent par la clé source + URL. Un échec laisse les chaînes existantes et `maj_le` intacts. L'URL du guide enregistrée est gardée ; si elle est vide, on prend celle de l'en-tête `#EXTM3U`. Pour un fichier local, « Rafraîchir » redemande le fichier, et l'URL `file:///<nom>` suit le nouveau fichier.
- **File unique** : `SourceRefreshController` (Riverpod, vit autant que l'app) traite les demandes une à la fois. Cela vaut pour « Rafraîchir », « Réessayer », l'enregistrement d'une URL modifiée et le lancement. Une source déjà en file n'est pas ajoutée deux fois. Supprimer une source annule son téléchargement et retire sa demande de la file.
- **État en mémoire** : « mise à jour en cours » (avec progression) et « erreur » ne vivent que dans le contrôleur, sans colonne ni migration. Au lancement suivant, une source en échec de plus de 24 h est de toute façon réessayée. L'erreur affichée reprend le type d'échec de l'import (`PlaylistImportFailure`) en libellé court, jamais le texte d'une exception.
- **Lancement** : `StartupSourceRefresh`, posé par `MaterialApp.builder`, appelle `refreshStale` après la première image. Il prend les sources actives, hors fichiers locaux, dont `maj_le` est vide ou date de plus de 24 h, dans l'ordre de la liste. Un échec n'affiche rien hors de l'écran Sources.
- **Suppression** : la cascade de drift efface chaînes, favoris et historique. Le coffre n'est sollicité que pour une source Xtream. S'il est inaccessible, la suppression aboutit quand même et le journal le note sans secret.
- **Modifier** : nom unique sans tenir compte de la casse, hors de la source elle-même. Si l'URL ou les en-têtes changent, la source est rafraîchie aussitôt. Sinon elle garderait, sous l'état « À jour », les chaînes de l'ancienne adresse.
- **Accès** : en attendant US15, le bouton icône Réglages (icône `settings`) de la barre PC et des en-têtes mobiles s'appelle « Sources » et ouvre `/sources`, hors de la `ShellRoute`. Sur PC, `MainTopBar.sources()` le passe en blanc inversé. Il n'apparaît pas sur l'écran Bienvenue. Modifier se trouve sous `/sources/:id/edit`.
- **Actions d'une ligne** : sur PC, le bouton « Plus » ouvre `VOptionsPanel.menu` (Modifier, Supprimer) dans un `MenuAnchor`. Sur mobile, balayer la ligne montre Rafraîchir, Modifier et Supprimer. Ces actions sont aussi déclarées en actions d'accessibilité.

**Conséquences**

- US15 intercalera l'écran Réglages entre ce bouton et Sources (fil d'Ariane « Réglages » de PC-03, retour « Réglages » de MO-03).
- US05 branchera le rafraîchissement Xtream sur la même file : aujourd'hui, le téléchargement passe par le chargeur de playlists M3U.
- Une chaîne en lecture dont la source est désactivée ou supprimée continue de jouer. La file de zapping est figée à l'ouverture du lecteur (US02).
