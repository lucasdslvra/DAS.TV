# Jumelage TV
Bloc qui permet d'ajouter une source sur la TV sans taper d'URL à la télécommande : QR code, adresse locale et code à 6 chiffres.

- `.v-pair` > `.v-pair__qr` (QR généré par l'app, fond blanc obligatoire) + titre `v-tv-title`, texte `v-tv-body`, `.v-pair__code`.
- Fonctionnement prévu : l'app TV ouvre un petit serveur HTTP local le temps du jumelage ; le téléphone y envoie l'URL ou les identifiants Xtream. Rien ne passe par un serveur tiers (exigence de la spec).
- Toujours proposer l'alternative « Saisir avec la télécommande » (clavier à l'écran).
- Le QR de la maquette est illustratif.
