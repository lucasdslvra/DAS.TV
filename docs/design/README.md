# Design system « Verre »

- `CHARTE.md` : principes, couleurs, typo, formats d'image, adaptation mobile / PC / TV. À lire en premier.
- `tokens.json` : seule source des valeurs. `tool/gen_tokens.dart` en génère `lib/core/design/tokens/verre_tokens.g.dart`.
- `components/<Comp>/README.md` : usage, variantes, tailles et états. `preview.html` : balisage de référence (il s'appuie sur `components/bundle.css`).
- `screens/pc|mobile|tv/*.dc.html` : sources des maquettes. Ce sont des fichiers HTML lisibles (structure, textes, styles en ligne) mais ils ne s'ouvrent pas seuls dans un navigateur : pour les voir, ouvrir le canvas du projet.

## Composant → widget Flutter

Les widgets vivent dans `lib/core/design/widgets/`, un fichier par composant (`v_button.dart` pour `VButton`).

| Fiche | Widget | Première US qui en a besoin |
| --- | --- | --- |
| Button | `VButton` | T02 |
| IconButton | `VIconButton` | T02 |
| NavPill | `VNavPill` (navigation PC et TV) | T02 |
| TabBar | `VTabBar` (navigation mobile) | T02 |
| Icons | `VIcon` + SVG dans `assets/icons/` | T02 |
| EmptyState | `VEmptyState` | US01 (premier lancement) |
| Field | `VField` | US01 |
| SourceCard | `VSourceCard` | US01 |
| Progress | `VProgress` | US01 (import) |
| Toast | `VToast` | US01 |
| Dialog | `VDialog` (dialogue et feuille) | US01 |
| MobileHeader | `VMobileHeader` | US01 |
| ChannelLogo | `VChannelLogo` | US02 |
| ChannelRow | `VChannelRow` | US02 |
| ChannelTile | `VChannelTile` | US02 |
| PlayerControls | `VPlayerControls` | US02 |
| OptionsPanel | `VOptionsPanel` (audio, sous-titres) | US02 |
| Chips | `VChips`, `VSegmented` | US03 |
| Search | `VSearchField` | US03 |
| Badge | `VBadge` | US03 |
| Rail | `VRail` (rangée horizontale) | US03 / accueil |
| MediaCard | `VMediaCard` (16:9) | accueil |
| Hero | `VHero` | accueil |
| FeatureCard | `VFeatureCard` (vedette mobile) | accueil |
| Toggle | `VToggle` | réglages |
| SettingsGroup | `VSettingsGroup` | réglages |
| EpgGrid | `VEpgGrid` | US04 |
| Poster | `VPoster` (2:3) | US06 |
| Episode | `VEpisode` | US07 |
| UpNext | `VUpNext` | US07 |
| TvFocus | `VFocusable` (focus-scale, shadow-focus) | T02 pour le socle, US09–US10 pour la TV |
| TvKeyboard | `VTvKeyboard` | US09 |
| TvPairing | `VTvPairing` (QR code) | US09 |
