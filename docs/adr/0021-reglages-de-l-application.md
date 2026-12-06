# 0021 — Réglages : lecture avant le lancement, mémoire tampon mpv, cache et rapports locaux

**Statut** : accepté (06/12/2026)

**Contexte** : US15 ajoute l'écran Réglages (PC-14, MO-14). Le thème et la langue doivent s'appliquer sans redémarrage et persister. La mémoire tampon (1, 3, 5 ou 10 s) s'applique « à la lecture suivante ». « Vider le cache » efface les images sans toucher aux données. Les rapports de plantage restent locaux (ADR 0005). La table `settings` existe depuis T04 (ADR 0003).

**Décision**

- **Réglages en mémoire, lus avant `runApp`** : `bootstrap()` crée le `ProviderContainer` de l'app et charge les réglages (`SettingsController.load`) avant la première image, puis lance l'app par `UncontrolledProviderScope`. Thème et langue sont justes dès la première image, sans passage du sombre au clair. Le contrôleur change l'état aussitôt, puis écrit en base. Les écritures passent une à une, dans l'ordre, et un échec est journalisé sans annuler le changement. Une valeur égale au défaut n'est pas écrite : un User-Agent laissé par défaut suit la version de l'app (`dastv/<version>`). Un champ vidé reprend le défaut.
- **En-têtes par défaut** : `defaultHeadersProvider` (cœur réseau) est remplacé dans l'app par une version qui suit les réglages. Le client dio le relit à chaque requête et le lecteur à chaque ouverture. L'ordre de priorité ne change pas : chaîne, puis source, puis réglages.
- **Mémoire tampon** : `PlayableMedia.buffer` porte la valeur lue à chaque ouverture. Avant `open`, `MediaKitEngine` règle mpv avec `cache=yes`, `demuxer-readahead-secs=N` (lecture anticipée) et `cache-pause-wait=N` (reprise après une coupure dès que N secondes sont en mémoire). `cache-pause-initial` reste à `no` : le premier démarrage n'attend pas, et l'objectif de moins de 3 s tient. La propriété est passée à `NativePlayer.setProperty`, seul endroit où elle apparaît (media_kit reste confiné à `player/data/`).
- **Vider le cache** : `DirectoryImageCache` vide les dossiers d'images du cache de l'app (`<cache>/logos`, les affiches en v1.2). Il supprime les fichiers mais garde les dossiers, que `LogoCache` garde ouverts, puis oublie les images en mémoire (`imageCache`) et les logos en échec. La base n'est pas touchée. La place libérée s'affiche dans un toast.
- **Rapports de plantage** : `installCrashReporting` branche `FlutterError.onError` et `PlatformDispatcher.onError`. L'erreur va toujours au journal masqué, et dans un rapport seulement si le réglage est actif. `FileCrashReportStore` écrit `crash-<µs>.txt` dans `<support de l'app>/crash_reports/` : version, date UTC, système, erreur et pile passées par `maskSecrets`, 20 000 caractères au plus. Il garde les 5 plus récents. Désactiver le réglage efface les rapports. « Signaler sur GitHub » ouvre par `url_launcher` un nouveau ticket pré-rempli, dont le rapport est tronqué pour que l'URL tienne en 8 000 caractères. L'utilisateur le relit et l'envoie lui-même.
- **Licences natives** : les textes de mpv, FFmpeg et de leurs dépendances (relevé de l'ADR 0010) sont embarqués dans `assets/licenses/`, copiés des paquets Fedora. `registerNativeLicenses` les ajoute à `LicenseRegistry`, chacun précédé de son identifiant SPDX et des liens vers les sources exactes des binaires.
- **Navigation** : le bouton icône Réglages ouvre `/settings`, hors de la `ShellRoute`, y compris depuis l'écran Bienvenue (PC-01). Sources s'ouvre depuis Réglages › Contenu. Tout retour passe par un bouton icône rond plein, chevron gauche, libellé d'accessibilité « Retour », à gauche du titre sur PC et dans l'en-tête sur mobile. Il remplace le fil d'Ariane de PC-03 et les liens texte « Réglages » (MO-03), « Accueil » (MO-14) et « Retour » (décision du 06/12/2026, valable pour les écrans à venir). Les formulaires mobiles gardent « Annuler ». Sans source, le groupe Contenu est masqué. L'accès provisoire de l'ADR 0020 prend fin.

**Conséquences**

- Un réglage lu par l'app doit l'être dans le contrôleur (`settingsControllerProvider`), jamais directement en base.
- Le test d'intégration de lecture (`play_channel_test.dart`) garde ses propres overrides. Il prend les réglages par défaut.
- Sur TV, les Réglages reprennent la mise en page PC sans le thème. Les deux volets de la charte arrivent au jalon 4.
- US06 ajoutera la limite du cache et la jauge « 312 Mo sur 500 Mo » de PC-14.
