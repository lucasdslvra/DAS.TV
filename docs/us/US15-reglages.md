# US15 — Régler l'application

**Jalon** : J1 · **Version** : MVP · **Priorité** : P0 · **Statut** : En revue

> **US ajoutée (validée le 30/11/2026).** L'écran Réglages fait partie des 6 écrans du MVP, sans US. Écart validé : ajout de trois réglages présents dans les maquettes mais absents de la spec (thème « Système », langue audio préférée, rapports de plantage).

### Ce que dit la spec

- Écran Réglages : « En-têtes HTTP par défaut, taille du buffer, thème, langue, vider le cache ».
- Traductions : « Français et anglais dès le MVP ».
- Licences : « Un écran « Licences » liste les dépendances (`showLicensePage` de Flutter). »
- Vie privée : « un éventuel rapport de crash reste facultatif et désactivé par défaut ».

## Récit

En tant qu'utilisateur, je veux adapter l'app à mon fournisseur et à mes préférences (en-têtes, mémoire tampon, thème, langue) et libérer de la place.

## Critères d'acceptation

- [x] User-Agent (« PhoneTv/<version> » par défaut) et Referer (vide par défaut) s'appliquent à toute source et chaîne qui n'en définit pas.
- [x] La mémoire tampon se règle à 1, 3 (défaut), 5 ou 10 s et s'applique à la lecture suivante.
- [x] Le thème Sombre (défaut), Clair ou Système s'applique immédiatement et persiste ; sur TV, seul le thème sombre existe et le réglage est masqué.
- [x] La langue Système (défaut, repli en français), Français ou English s'applique immédiatement et persiste.
- [x] La langue audio préférée (Langue de l'app par défaut, ou une langue de la liste) sélectionne la piste correspondante au démarrage de la lecture si le flux la propose.
- [x] « Vider le cache » supprime les logos et affiches en cache disque sans toucher aux sources, favoris et historique, et affiche la place libérée.
- [x] « Rapports de plantage » est désactivé par défaut. Activé, il garde localement les 5 derniers rapports (secrets masqués) que l'on peut voir, copier, ou signaler sur GitHub dans un ticket pré-rempli envoyé par l'utilisateur. L'app n'envoie rien d'elle-même.
- [x] « À propos » affiche la version, « PhoneTv ne fournit aucun contenu. » et ouvre l'écran des licences open source.
- [x] L'écran des licences liste aussi les bibliothèques natives, que `showLicensePage` ne voit pas : mpv (LGPL-2.1), FFmpeg (LGPL-3.0) et leurs dépendances (libass, freetype, fribidi, harfbuzz, libpng, uchardet, mbedtls, dav1d, libxml2), enregistrées dans `LicenseRegistry` ([ADR 0010](../adr/0010-licence-du-projet.md)).

## Règles de gestion

Aucune RG de la spec.

## Écrans et composants

| Plateforme | Maquette | Composants (fiches) |
| --- | --- | --- |
| PC | `docs/design/screens/pc/PC-14-Reglages.dc.html` | VNavPill, VSettingsGroup, VToggle, VSegmented, VProgress (cache), VButton, VDialog |
| Mobile | `docs/design/screens/mobile/MO-14-Reglages.dc.html` | VMobileHeader, VSettingsGroup, VToggle, VButton, VDialog |
| TV (jalon 4) | `docs/design/screens/tv/TV-14-Reglages.dc.html` (deux volets) | VSettingsGroup, VToggle, VFocusable |

## Données

Table `settings` ([ADR 0003](../adr/0003-reglages-dans-drift.md)) : `user_agent`, `referer`, `buffer_s`, `theme`, `locale`, `audio_language`, `crash_reports`. Rapports de plantage dans des fichiers du dossier privé de l'app, pas en base.

## Notes techniques

- Rapports de plantage : [ADR 0005](../adr/0005-rapports-de-plantage-locaux.md). Lien GitHub ouvert par `url_launcher` ([ADR 0004](../adr/0004-dependances-hors-stack.md)) ; contenu tronqué pour tenir dans l'URL du ticket.
- Licences natives : textes embarqués en assets et ajoutés par `LicenseRegistry.addLicense` au démarrage ([ADR 0010](../adr/0010-licence-du-projet.md)).
- Langue audio : comparaison sur le code de langue de la piste (ISO 639) ; sans code, aucune sélection forcée.
- Réglages des maquettes qui relèvent d'autres US : « Préfixes films et séries » et « Limite du cache » (US06, v1.2), « Épisode suivant automatique » (US07), « Lancer la dernière chaîne au démarrage » (US10), « Rechercher une mise à jour » (US17), « Sources » (US11), « Guide des programmes » (US04).

## Hors périmètre

- Gestion des sources : US11.

## Tests prévus

| Critère | Type de test | Fichier |
| --- | --- | --- |
| En-têtes par défaut et priorité | unitaire (intercepteur dio) | `test/core/network/headers_interceptor_test.dart` |
| Mémoire tampon | unitaire (`PlayerService` factice reçoit la valeur) | `test/features/settings/data/settings_repository_test.dart` |
| Thème, persistance, masqué sur TV | widget | `test/features/settings/presentation/theme_setting_test.dart` |
| Langue | widget (fr, en, système) | `test/features/settings/presentation/locale_setting_test.dart` |
| Langue audio préférée | unitaire (sélection de piste) | `test/features/player/presentation/audio_language_test.dart` |
| Vider le cache | unitaire (dossier temporaire) | `test/features/settings/data/cache_cleaner_test.dart` |
| Rapports de plantage locaux, masqués | unitaire (écriture, rotation à 5, masquage) | `test/features/settings/data/crash_report_store_test.dart` |
| À propos et licences | widget | `test/features/settings/presentation/about_test.dart` |
| Licences natives (mpv, FFmpeg et dépendances) | unitaire (`LicenseRegistry.licenses` contient les paquets attendus) | `test/features/settings/presentation/native_licenses_test.dart` |
