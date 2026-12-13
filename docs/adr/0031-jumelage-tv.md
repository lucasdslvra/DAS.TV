# 0031 — Jumelage TV par QR code

**Statut** : accepté (13/12/2026)

**Contexte** : US09 permet d'ajouter une source sur la TV depuis un téléphone, sans taper d'URL ni de mot de passe à la télécommande (spec § Jumelage, RG12 à RG14). L'écart du 30/11/2026 ajoute le jumelage à l'écran Bienvenue et une saisie de secours avec un code à 6 chiffres. Décisions de l'utilisateur du 13/12/2026, prises sur les recommandations du plan : formulaire du téléphone réduit à l'URL M3U ou au compte Xtream (plus un nom facultatif) ; après un refus, correction sur le téléphone avec un nouveau jeton ; pas d'assistant en 3 étapes sur TV et pas d'onglet Fichier ; page du téléphone dans la langue de l'app sur la TV ; port 8080 d'abord.

**Décision**

- **Serveur** (`features/tv_pairing/data/`) :
  - `shelf` (`shelf_io`), lié à l'adresse IPv4 locale de la TV, sur le port 8080 ou sur un port libre si 8080 est pris. Pas d'en-tête `x-powered-by`.
  - L'adresse vient de `network_info_plus` (Wi-Fi). Sinon, c'est la première adresse privée des interfaces réseau (Wi-Fi d'abord, puis Ethernet) : une TV en Ethernet n'a pas d'adresse Wi-Fi. Sans adresse privée, l'écran propose seulement la saisie à la télécommande.
  - Routes :
    - `GET /` : page du code ;
    - `POST /code` : un bon code renvoie vers `/pair?t=<jeton>` ;
    - `GET /pair?t=` : formulaire, M3U ou Xtream selon `type` ;
    - `POST /pair` : envoi (formulaire HTML classique, `application/x-www-form-urlencoded`).
- **Secrets** (`PairingSession`, domaine) :
  - Jeton de 128 bits (`Random.secure`, base64url) dans le QR code. Code à 6 chiffres pour l'adresse en clair. Les deux sont comparés en temps constant.
  - Le jeton est à usage unique : tout envoi accepté le consomme. Un bon code est échangé contre le jeton, puis remplacé.
  - Jeton et code meurent avec le serveur : chaque démarrage en tire de nouveaux.
- **Requêtes invalides** :
  - Jeton absent ou faux, code faux, méthode inattendue, corps d'un autre type, illisible ou de plus de 16 Kio, type de source inconnu.
  - Au bout de 5, la session se ferme (410 ensuite) et la TV affiche « Jumelage arrêté après trop d'essais invalides. » avec « Relancer ».
  - Les autres adresses (`/favicon.ico`) reçoivent 404 sans être comptées : le navigateur les demande tout seul.
- **Envoi** (RG14) :
  - La TV refait d'abord les contrôles de la saisie manuelle : `isValidPlaylistUrl`, `normalizeXtreamServer`, identifiant et mot de passe renseignés.
  - L'ajout passe ensuite par le même `AddSourceController` qu'à la saisie, donc avec la même progression, le même toast et le même coffre pour les identifiants Xtream.
  - Le téléphone attend la fin de l'import et reçoit l'une de ces réponses :
    - **ajout réussi** : confirmation, puis arrêt du serveur (RG12) ;
    - **saisie à corriger** (URL mal formée, champ vide, nom pris) : formulaire avec les erreurs ; le jeton reste valable ;
    - **refus du fournisseur ou serveur injoignable** : formulaire avec un nouveau jeton (le QR code de la TV change aussi) pour corriger sans rescanner ;
    - **ajout déjà en cours** : 409.
  - Le mot de passe n'est jamais réaffiché dans la page.
- **Arrêt** (RG12) :
  - Le serveur appartient au bloc de jumelage (`PairingPanel`) par un provider `autoDispose`. Il s'arrête quand le bloc quitte l'écran ou quand un autre écran passe devant. Bienvenue reste ainsi sous l'ajout de source, sa route enfant, sans serveur ouvert.
  - Il s'arrête aussi après 5 minutes sans requête. Ce minuteur est suspendu pendant un import.
  - Sur l'écran d'ajout, passer à la saisie à la télécommande masque le QR code et arrête donc le serveur. Revenir au téléphone en relance un, avec un nouveau jeton.
- **Délai de 60 s** : sans aucune requête après 60 s, la TV explique les causes probables (autre Wi-Fi, réseau invité, box qui isole les appareils) et rappelle la saisie à la télécommande. Dès qu'un appareil joint le serveur, elle affiche « Téléphone connecté. En attente de l'envoi… ».
- **Page du téléphone** (`PairingPages`) :
  - HTML statique généré dans l'app, sans ressource externe. Thème sombre Verre : les couleurs, rayons, espacements et typos des tokens sont injectés en variables CSS.
  - Le seul script, en ligne, désactive le bouton pendant l'envoi. Le choix M3U ou Xtream passe par deux liens, sans script.
  - En-têtes : `no-store`, `no-referrer`, `nosniff`, CSP `default-src 'none'`.
  - Un avertissement signale que les informations passent en clair sur le Wi-Fi et déconseille les réseaux publics.
- **Journal** : jamais le corps ni l'URL des requêtes, qui porte le jeton. Une erreur du handler ne journalise que son type.
- **Composants** : `VTvPairing` (fiche TvPairing, disposition en ligne et en colonne TV-01) et `VTvKeyboard` (fiche TvKeyboard, tailles de la fiche et de TV-02). Le QR code est dessiné par `qr_flutter`, en modules sombres sur fond blanc (`VerreMetrics.pairQr*`).

**Conséquences**

- Le jumelage n'est proposé que sur TV (Bienvenue TV-01 et Ajouter une source). PC et mobile ne changent pas.
- Sur TV, le formulaire de saisie (TV-02) se limite au type, à l'URL ou au compte Xtream. Le nom est proposé automatiquement, et le guide et les en-têtes se règlent ensuite dans « Modifier ».
- Le plugin `network_info_plus` ajoute les permissions Android normales `ACCESS_NETWORK_STATE` et `ACCESS_WIFI_STATE` au manifeste fusionné. La permission de localisation n'est pas demandée : le SSID n'est pas lu.
- À vérifier sur appareil : isolation des clients Wi-Fi, réseaux invités, box qui bloquent les connexions entrantes, pare-feu du PC pour l'aperçu Linux.
