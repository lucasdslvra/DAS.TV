# 0007 — HTTP en clair sur iOS et Android

**Statut** : proposé (04/12/2026), conclusion iOS à compléter après le premier passage du job `ios-prototype`

**Contexte** : beaucoup de fournisseurs IPTV servent playlists et flux en HTTP en clair, sur des domaines qu'on ne connaît pas à l'avance. Android (depuis l'API 28) et iOS (ATS) bloquent le HTTP en clair par défaut. La spec demande de vérifier dès le prototype le comportement de l'ATS pour le client HTTP Dart et pour libmpv (risque « HTTP en clair bloqué sur iOS »). On n'a pas de Mac : la vérification iOS se fait sur un simulateur en CI, où l'ATS s'applique comme sur un appareil.

**Décision**

- **Android** : `res/xml/network_security_config.xml` avec `<base-config cleartextTrafficPermitted="true">`, certificats du système seulement, et la permission `INTERNET` dans le manifeste principal. Une liste de domaines est impossible : ils viennent de l'utilisateur.
- **iOS** : `NSAppTransportSecurity` › `NSAllowsArbitraryLoads` à `true` dans `Info.plist`, pour la même raison. `NSAllowsArbitraryLoadsForMedia` ne suffirait pas : il ne couvre qu'AVFoundation, que l'app n'utilise pas.
- **Ce qu'on attend** : l'ATS ne concerne que les API réseau d'Apple (`URLSession`, CFNetwork). libmpv ouvre ses connexions avec ses propres sockets (ffmpeg) et `dart:io` avec des sockets BSD : ni l'un ni l'autre ne devrait dépendre de l'exception. On la garde quand même : elle ne coûte rien sans publication sur l'App Store, et elle couvre un futur code natif ou un plugin qui passerait par `URLSession`.
- **Vérification** : `integration_test/player_prototype_test.dart` lit le même flux HLS en HTTPS et en HTTP en clair par libmpv, et charge la playlist HTTP avec `HttpClient` de `dart:io` (le client sous-jacent de dio). Le workflow `.github/workflows/ios-prototype.yml` (lancé à la main, `macos-latest`) l'exécute sur un simulateur iPhone, et, si on coche `sans_ats`, une seconde fois après suppression de l'exception.
- **IPA de test** : le même job produit une IPA non signée compilée avec `--dart-define=DASTV_DEV_ROUTES=true`, qui garde `/dev/player` en release pour un essai en sideload. Sans ce drapeau, les routes de développement ne sont compilées qu'en debug.

**Résultats**

| Plateforme | Exception | libmpv HTTPS | libmpv HTTP | `dart:io` HTTP | Date |
| --- | --- | --- | --- | --- | --- |
| Simulateur iOS | avec | échec, faux positif du lecteur (ADR 0008), à relancer | idem | réussi | 04/12/2026 |
| Simulateur iOS | sans | à exécuter | à exécuter | à exécuter | |

**Conséquences** : l'app accepte le HTTP en clair partout. C'est le choix de l'utilisateur, qui apporte sa source. Les identifiants contenus dans une URL HTTP circulent en clair sur le réseau : l'app ne peut rien y faire, et ne les journalise jamais (ADR 0002). Si le job « sans » échoue, l'exception devient nécessaire et non plus une simple précaution : le noter ici.
