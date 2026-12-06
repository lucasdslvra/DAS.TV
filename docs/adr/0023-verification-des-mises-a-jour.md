# 0023 — Vérification des mises à jour : requête anonyme à GitHub, une fois par jour

**Statut** : accepté (06/12/2026)

**Contexte** : US17 entre dans la v1.0. Au démarrage, au plus une fois par jour, et depuis Réglages › Rechercher une mise à jour, l'app interroge l'API GitHub Releases et propose d'ouvrir la page de la release, sur toutes les plateformes (iOS compris, jusqu'à la source AltStore du jalon 3). La règle « aucun appel tiers » couvre `api.github.com` en requête anonyme (écart validé le 06/12/2026). Le client réseau ajoute à chaque requête le User-Agent et le Referer des réglages (ADR 0021).

**Décision**

- **Requête anonyme** : `GET https://api.github.com/repos/lucasdslvra/DAS.TV/releases/latest`, sans jeton ni cookie, avec `User-Agent: dastv/<version>` (GitHub refuse une requête sans User-Agent). `NetworkClient.getText(useDefaultHeaders: false)` n'envoie que les en-têtes passés : un User-Agent ou un Referer réglé pour un fournisseur ne part jamais chez GitHub.
- **Réponse** : seul `tag_name` est lu. Un tag qui n'est pas `vX.Y.Z[-suffixe]` compte comme un échec. La page ouverte est construite par l'app (`<dépôt>/releases/tag/<tag>`), jamais reprise de `html_url`. Comparaison semver : `1.0.0-rc3` < `1.0.0` < `1.0.1`.
- **Une fois par jour** : la date (UTC) est enregistrée dans `settings` (clé `update_checked_at`, hors `AppSettings`) avant la requête. Hors ligne, la suivante attend donc aussi 24 h. Une date dans le futur (horloge reculée) ne bloque pas. La vérification des Réglages n'a pas de limite et enregistre aussi sa date.
- **Affichage** : une version plus récente ouvre un `VDialog` (feuille sur mobile) : « Voir la nouvelle version » ou « Plus tard », qui la repropose le lendemain. Au démarrage, ni échec ni « à jour » ne s'affichent. Depuis les Réglages, un toast dit « à jour » ou l'échec. Le dialogue du démarrage attend que l'écran de démarrage (`/`) ait été redirigé et que le lecteur plein écran soit fermé. Il s'ouvre sur la route du haut du navigateur racine, une frame après le changement d'écran.
- **Essai contre une prerelease** : `/releases/latest` ignore les prereleases, et `1.0.0` passe après `1.0.0-rc3`. Les outils de développement (`/dev`, absents des builds de release) ont un bouton « Essai de mise à jour (prereleases) » : liste `/releases`, brouillons exclus, comparée à une version 0.0.0.

**Conséquences**

- Chaque lancement de l'app, tests d'intégration compris (`appProviderOverrides`), peut faire une requête vers `api.github.com`, au plus une par jour.
- Limite de l'API anonyme : 60 requêtes par heure et par adresse IP. Une réponse 403 compte comme un échec silencieux.
- Jalon 3 : la source AltStore pourra remplacer le renvoi vers la page de la release sur iOS.
