# US02 — Regarder une chaîne

**Jalon** : J1 · **Version** : MVP · **Priorité** : P0 · **Statut** : Terminé

## Récit

En tant qu'utilisateur, je veux lancer une chaîne d'un tap.

## Critères d'acceptation

- [x] La lecture démarre en moins de 3 s sur une connexion correcte.
- [x] Une coupure réseau déclenche une reconnexion automatique (3 essais, délai croissant), puis un message.
- [x] Les pistes audio et sous-titres du flux sont sélectionnables.
- [x] Le zapping chaîne précédente/suivante fonctionne dans le groupe courant.

## Règles de gestion

La spec ne cite pas de RG dans cette US. Règle rattachée :

- **RG2** — Une chaîne est identifiée par la paire source + URL de flux ; deux sources peuvent contenir la même chaîne.

## Écrans et composants

| Plateforme | Maquette | Composants (fiches) |
| --- | --- | --- |
| PC | `docs/design/screens/pc/PC-11-Lecteur-direct.dc.html`, `PC-05-Direct.dc.html` (aperçu et bouton « Plein écran ») | VPlayerControls (transport, zapping), VOptionsPanel (audio, sous-titres), VChannelLogo, VBadge (EN DIRECT), VIconButton, VToast |
| Mobile | `docs/design/screens/mobile/MO-11-Lecteur-direct.dc.html`, `MO-05-Direct.dc.html` | VPlayerControls, VOptionsPanel, VChannelLogo, VBadge, VIconButton, VToast |
| TV (jalon 4) | `docs/design/screens/tv/TV-11-Lecteur-direct.dc.html` (liste des chaînes en surimpression) | VPlayerControls, VChannelRow, VChannelLogo, VFocusable |

## Données

- Lecture de `sources` (user_agent, referer) et `channels` (stream_url, groupe, position, user_agent, referer).
- Chaque lecture d'une chaîne live écrit dans `history` (channel_key, vu_le), sans doublon, 50 entrées au plus. L'Accueil (US14) et la TV (US10) s'en servent ; l'affichage d'une liste « Récents » relève de US12.
- Lecture du réglage « Langue audio préférée » (`settings`, US15).

## Notes techniques

- Les écrans passent par l'interface `PlayerService` du domaine (T03) ; media_kit reste dans `features/player/data/`.
- `wakelock_plus` pendant la lecture uniquement.
- Contrôles selon la charte : mobile en paysage forcé, glisser haut/bas = zapping ; PC au clavier ↑/↓ zapping, espace pause ; TV ↑/↓ zapping, OK = infos, Retour = fermer.
- Objectifs : démarrage en moins de 3 s sur 20 Mbit/s ou plus ; mémoire sous 300 Mo pendant un flux 1080p.
- Formats exotiques (RTMP, DRM) : message clair, pas de plantage (spec § Risques).
- Informations de programme dans le lecteur : v1.1 (US04).

### Décisions (30/11/2026)

- Reconnexion : nouvelles tentatives à 1 s, 2 s puis 4 s. Après le 3e échec : « Connexion perdue. Vérifiez votre réseau ou réessayez. » avec un bouton « Réessayer ».
- « Groupe courant » = la liste d'où la chaîne a été lancée, dans l'ordre affiché (groupe, Favoris, résultats de recherche). Le zapping boucle d'une extrémité à l'autre.
- PC : un clic lance la chaîne dans l'aperçu de `PC-05` ; double-clic, Entrée ou « Plein écran » passe en plein écran. Mobile : un tap ouvre le lecteur plein écran. TV : OK ouvre le plein écran.
- En-têtes HTTP du flux : chaîne, puis source, puis réglage par défaut.
- Langue audio préférée : piste sélectionnée au démarrage si elle existe, sinon la piste par défaut du flux.

### Décisions (05/12/2026, plan US02)

- Pas de numéro de chaîne au MVP : rien ne le porte en base ; `tvg-chno` est noté dans « À traiter ».
- Bouton Volume de PC-11 : couper ou rétablir le son, sur PC seulement (`PlayerService.setMuted`).
- Historique écrit à la première image, pas à l'ouverture ([ADR 0012](../adr/0012-lecteur-direct-partage.md)).
- Mobile : glisser vers le haut = chaîne suivante. **Retiré le 06/12/2026** : pas de glisser, zapping par les boutons des commandes.
- PC : le plein écran couvre la fenêtre et la passe en plein écran natif ; le bouton du lecteur ne bascule que la fenêtre ; Échap ou Fermer revient à l'aperçu sans couper la lecture.

## Hors périmètre

- Affichage de l'historique (liste « Récents ») : US12.
- Programme en cours et suivant : US04.
- Mode VOD (barre de progression, ±10 s) : US06.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| Lecture en moins de 3 s | intégration (flux HLS de test libre de droits, émulateur Android) + mesure manuelle consignée | `integration_test/play_channel_test.dart` |
| Reconnexion automatique, 3 essais, délai croissant, puis message | unitaire (`PlayerService` factice qui échoue, horloge simulée) | `test/features/player/presentation/player_controller_reconnect_test.dart` |
| Pistes audio et sous-titres sélectionnables | widget (`PlayerService` factice exposant 2 pistes audio et 2 sous-titres) | `test/features/player/presentation/options_panel_test.dart` |
| Zapping dans le groupe courant | unitaire (contrôleur de zapping, bouclage) | `test/features/player/presentation/zapping_controller_test.dart` |
| (Décision) Écriture dans l'historique | base en mémoire (sans doublon, 50 max) | `test/features/channels/data/history_dao_test.dart` |

Le test d'intégration couvre aussi le parcours de la spec « Import → liste → lecture d'un flux HLS de test ».
