# US09 — Ajouter une source depuis mon téléphone

**Jalon** : J4 · **Version** : v2 · **Priorité** : P2 · **Statut** : En revue

## Récit

En tant qu'utilisateur TV, je veux scanner un QR code pour éviter de taper une URL ou un mot de passe à la télécommande.

## Critères d'acceptation

- [x] L'écran « Ajouter une source » de la TV affiche un QR code et l'adresse en clair, pour une saisie manuelle de secours.
- [x] Le scan ouvre dans le navigateur du téléphone un formulaire M3U ou Xtream servi par la TV, sans installer d'app.
- [x] Après envoi, la TV affiche la nouvelle source et le téléphone une confirmation.
- [x] Un deuxième envoi avec le même jeton est refusé.
- [x] Si le téléphone n'est pas sur le même réseau, l'écran TV explique le problème après 60 s sans connexion.
- [x] *(Ajouté, écart validé le 30/11/2026)* L'écran Bienvenue de la TV propose aussi le jumelage (QR code, adresse, code), comme la maquette TV-01.
- [x] *(Ajouté, écart validé le 30/11/2026)* Saisie de secours : l'adresse en clair ouvre une page qui demande le code à 6 chiffres affiché sur la TV ; un code faux compte comme requête invalide.

## Règles de gestion

- **RG12** — Le jumelage n'existe que sur l'écran « Ajouter une source » de l'app TV. Le serveur local démarre à l'ouverture de cet écran et s'arrête après une source reçue, une sortie de l'écran ou 5 minutes d'inactivité.
- **RG13** — Le QR code contient l'adresse locale de la TV, le port et un jeton à usage unique. Une requête sans jeton valide est refusée ; le jeton expire avec le serveur.
- **RG14** — Une source reçue par jumelage suit les mêmes contrôles qu'une saisie manuelle (US1, US5) avant d'être enregistrée.

**Écart validé (30/11/2026)** : RG12 s'applique aussi à l'écran Bienvenue de la TV. Le serveur y démarre et s'y arrête selon les mêmes conditions.

## Écrans et composants

| Plateforme | Maquette | Composants (fiches) |
| --- | --- | --- |
| PC | — | — |
| Mobile | Aucune maquette pour la page servie au navigateur du téléphone | — (page HTML statique embarquée, hors widgets Flutter) |
| TV | `docs/design/screens/tv/TV-01-Bienvenue.dc.html` (QR code, adresse, code « 482 913 »), `TV-02-Ajout-source.dc.html` (« Utiliser le téléphone à la place », clavier de repli) | VTvPairing, VTvKeyboard, VField, VButton, VToast, VFocusable |

## Données

Aucune table nouvelle : la source reçue passe par les mêmes dépôts que US01 (M3U) et US05 (Xtream, coffre).

## Notes techniques

- Séquence (spec § Jumelage) : serveur `shelf` sur un port libre, lié à l'IP Wi-Fi (`network_info_plus`) ; jeton aléatoire de 128 bits ; QR code (`qr_flutter`) de `http://<ip-locale>:<port>/pair?t=<jeton>` ; page HTML embarquée (choix M3U ou Xtream) ; `POST /pair` avec le jeton ; arrêt du serveur.
- Sécurité : la page signale que les identifiants circulent en clair sur le réseau local et déconseille le Wi-Fi public ; au plus 5 requêtes invalides puis fermeture ; corps des requêtes jamais journalisé ; pas de WebCrypto.
- `shelf`, `network_info_plus` et `qr_flutter` validés ([ADR 0004](../adr/0004-dependances-hors-stack.md)).
- À valider au prototype : isolation des clients Wi-Fi, réseaux invités, box qui bloquent les connexions entrantes.

### Décisions (30/11/2026)

- Deux façons de s'authentifier auprès du serveur de la TV : le QR code porte l'URL avec le jeton de 128 bits ; l'adresse en clair (`http://<ip>:<port>`) ouvre une page qui demande le code à 6 chiffres affiché sur la TV.
- Le code à 6 chiffres est à usage unique et expire avec le serveur, comme le jeton. La limite de 5 requêtes invalides avant fermeture (spec) borne les essais au hasard.

### Décisions (13/12/2026, plan validé)

- Formulaire du téléphone : URL M3U, ou serveur, identifiant et mot de passe Xtream, plus un nom facultatif ; guide et en-têtes se règlent ensuite dans « Modifier ».
- Ajout refusé (identifiants, serveur injoignable) : le téléphone reçoit le formulaire avec un nouveau jeton et corrige sans rescanner ; le mot de passe n'est jamais réaffiché.
- TV-02 sans assistant en 3 étapes ni onglet Fichier : un seul formulaire (type, URL ou compte Xtream) et le clavier à l'écran.
- Page du téléphone dans la langue de l'app sur la TV ; port 8080 d'abord, un port libre s'il est pris.
- Le serveur tourne tant que le QR code est affiché : passer à la saisie à la télécommande l'arrête, revenir au téléphone en relance un (nouveau jeton). Détail dans l'[ADR 0031](../adr/0031-jumelage-tv.md).

## Hors périmètre

- Navigation télécommande générale des écrans TV : à découper au début du jalon 4.
- Lancement sur la dernière chaîne : US10.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| QR code et adresse en clair | widget (VTvPairing) | `test/features/tv_pairing/presentation/pairing_screen_test.dart` |
| Formulaire servi au navigateur | unitaire (serveur `shelf` en mémoire, `GET /pair?t=`) | `test/features/tv_pairing/data/pairing_server_test.dart` |
| Source affichée sur la TV, confirmation au téléphone | unitaire (`POST /pair` valide) + widget | `test/features/tv_pairing/data/pairing_server_test.dart` |
| Deuxième envoi avec le même jeton refusé | unitaire | `test/features/tv_pairing/data/pairing_server_test.dart` |
| Message après 60 s sans connexion | widget (horloge simulée) | `test/features/tv_pairing/presentation/pairing_timeout_test.dart` |
| Jumelage depuis l'écran Bienvenue | widget | `test/features/onboarding/presentation/welcome_tv_test.dart` |
| Saisie de secours avec code à 6 chiffres | unitaire (code valide, code faux, 5 échecs) | `test/features/tv_pairing/data/pairing_server_test.dart` |
