import 'package:material_ui/material_ui.dart';

/// Dimensions propres aux composants, absentes de `tokens.json`.
///
/// Reprises telles quelles de `docs/design/components/bundle.css` (règle
/// citée sur chaque groupe). Décision T02 : elles vivent ici plutôt que dans
/// `tokens.json` (ADR 0006). Les couleurs, typos, rayons, ombres et durées
/// restent dans les tokens.
abstract final class VerreMetrics {
  // ---- Icônes (.v-icon, .v-icon--sm, .v-icon--lg)
  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double iconLg = 24;

  // ---- Bouton (.v-btn)
  static const double buttonHeight = 52;
  static const double buttonHeightSm = 40;
  static const double buttonPaddingX = 28;
  static const double buttonPaddingXSm = 18;
  static const double buttonGap = 10;
  static const double buttonGapSm = 8;
  static const double buttonLinkPaddingX = 4;

  /// `.v-btn--sm` : 15 px en 600 (le style `callout` est en 500).
  static const FontWeight buttonSmWeight = FontWeight.w600;

  /// `.v-btn:disabled`.
  static const double disabledOpacity = 0.4;

  // ---- Bouton icône (.v-icon-btn)
  static const double iconButtonSize = 46;
  static const double iconButtonSizeSm = 40;
  static const double iconButtonSizeLg = 52;

  /// `.v-icon-btn:focus-visible` : 1.1, au lieu de `focus-scale`.
  static const double iconButtonFocusScale = 1.1;

  // ---- Verre (backdrop-filter … saturate())
  static const double glassSaturation = 1.6;
  static const double barSaturation = 1.7;

  /// Liseré `glass-border`.
  static const double glassBorderWidth = 1;

  // ---- Navigation PC (.v-nav, .v-topbar, .v-brand)
  static const double navPadding = 5;
  static const double navGap = 4;
  static const double navItemPaddingX = 20;
  static const double navItemPaddingY = 10;
  static const FontWeight navSelectedWeight = FontWeight.w600;
  static const double topBarPaddingTop = 28;

  /// Marge sous la barre du haut (PC 16 px, TV 24 px) et sous l'en-tête
  /// mobile (8 px) : le contenu ne colle pas à la navigation (demande du
  /// 14/12/2026).
  static const double topBarPaddingBottom = 16;
  static const double topBarPaddingBottomTv = 24;
  static const double mobileHeaderPaddingBottom = 8;
  static const double topBarGap = 16;
  static const double topBarActionsGap = 10;
  static const double brandGap = 10;
  static const double brandFontSize = 20;
  static const FontWeight brandWeight = FontWeight.w700;

  /// -0.02em à 20 px.
  static const double brandLetterSpacing = -0.4;
  static const double brandMarkSize = 28;
  static const double brandMarkRadius = 8;

  // ---- Barre d'onglets mobile (.v-tabbar)
  static const double tabBarHeight = 64;
  static const double tabBarPaddingX = 6;
  static const double tabBarBottom = 26;
  static const double tabItemPaddingX = 12;
  static const double tabItemPaddingXSelected = 16;
  static const double tabItemPaddingY = 6;
  static const double tabItemGap = 3;
  static const double tabIconSize = 22;
  static const FontWeight tabSelectedWeight = FontWeight.w700;

  // ---- Chips (.v-chip)
  static const double chipHeight = 34;
  static const double chipPaddingX = 16;
  static const double chipFontSize = 14;
  static const FontWeight chipWeight = FontWeight.w500;
  static const FontWeight chipSelectedWeight = FontWeight.w600;

  // ---- Contrôle segmenté (.v-segmented)
  static const double segmentedPadding = 3;
  static const double segmentedGap = 2;
  static const double segmentedRadius = 12;
  static const double segmentedItemRadius = 9;
  static const double segmentedItemHeight = 34;
  static const double segmentedItemPaddingX = 16;
  static const double segmentedFontSize = 14;
  static const FontWeight segmentedWeight = FontWeight.w600;

  /// `box-shadow: 0 1px 3px rgba(0,0,0,0.25)` du segment choisi.
  static const List<BoxShadow> segmentedSelectedShadow = [
    BoxShadow(color: Color(0x40000000), offset: Offset(0, 1), blurRadius: 3),
  ];

  /// Survol d'un segment non choisi : `surface-2` à 50 %, pour rester
  /// distinct du segment choisi (`surface-2` plein). Décision US01 : la
  /// fiche ne décrit pas le survol.
  static const double segmentedHoverOpacity = 0.5;

  // ---- Focus en place (segment, en-tête de carte : décision US01)

  /// Épaisseur du liseré `accent` du focus clavier d'un élément qui ne
  /// grandit pas (`vInsetFocusBorder`).
  static const double insetFocusRingWidth = 2;

  // ---- Champ (.v-field)
  static const double fieldGap = 8;
  static const FontWeight fieldLabelWeight = FontWeight.w600;
  static const double fieldInputHeight = 50;
  static const double fieldInputPaddingX = 16;
  static const double fieldInputFontSize = 16;
  static const double fieldBorderWidth = 1;

  /// Halo de focus : `box-shadow: 0 0 0 3px` en `accent` à 25 %.
  static const double fieldFocusRingWidth = 3;
  static const double fieldFocusRingOpacity = 0.25;

  // ---- Recherche (.v-search, --lg)
  static const double searchHeight = 40;
  static const double searchHeightLg = 52;
  static const double searchPaddingX = 12;
  static const double searchPaddingXLg = 20;
  static const double searchGap = 8;
  static const double searchGapLg = 12;

  /// `.v-search` : 12 px (le grand champ est en `radius-full`).
  static const double searchRadius = 12;
  static const double searchFontSize = 16;
  static const double searchFontSizeLg = 18;

  // ---- État vide (.v-empty)
  static const double emptyMaxWidth = 460;
  static const double emptyGap = 16;
  static const double emptyIconBox = 88;
  static const double emptyIconRadius = 26;
  static const double emptyIconSize = 40;
  static const double emptyActionsMaxWidth = 320;
  static const double emptyActionsGap = 10;
  static const double emptyActionsTop = 8;

  /// Écran Bienvenue PC (PC-01) : état vide plus large.
  static const double emptyMaxWidthWide = 560;

  // ---- Progression (.v-progress, --md, --lg)
  static const double progressHeight = 3;
  static const double progressHeightMd = 4;
  static const double progressHeightLg = 5;

  // ---- Toast (.v-toast)
  static const double toastGap = 12;
  static const EdgeInsets toastPadding = EdgeInsets.fromLTRB(14, 12, 18, 12);
  static const double toastIconSize = 30;

  /// Distance du bas de l'écran (maquettes PC-03 et MO-03).
  static const double toastBottomDesktop = 32;
  static const double toastBottomMobile = 40;

  /// Largeur maximale, pour un long rapport d'import.
  static const double toastMaxWidth = 560;

  // ---- Logo de chaîne (.v-logo, --xs, --sm, --lg)
  static const double logoSize = 52;
  static const double logoSizeXs = 32;
  static const double logoSizeSm = 40;
  static const double logoSizeLg = 72;
  static const double logoRadiusXs = 8;
  static const double logoRadiusLg = 18;
  static const double logoFontSize = 13;
  static const double logoFontSizeXs = 10;
  static const double logoFontSizeSm = 11;
  static const double logoFontSizeLg = 18;
  static const FontWeight logoWeight = FontWeight.w800;

  /// -0.02em.
  static const double logoLetterSpacingEm = -0.02;

  /// Marge autour d'un logo image (charte : 15 %).
  static const double logoImageInset = 0.15;

  // ---- Ligne de chaîne (.v-channel-row)
  static const double channelRowGap = 14;
  static const double channelRowPaddingY = 11;
  static const EdgeInsets channelRowCardPadding = EdgeInsets.symmetric(
    horizontal: 14,
    vertical: 12,
  );
  static const double channelRowBodyGap = 4;
  static const double channelRowNameFontSize = 15;
  static const FontWeight channelRowNameWeight = FontWeight.w600;
  static const FontWeight channelRowMetaWeight = FontWeight.w500;
  static const double channelRowNumberWidth = 28;

  /// Part maximale de la ligne laissée au texte de droite (source d'un
  /// résultat de recherche, US16) ; au-delà, il est tronqué.
  static const double channelRowTrailingMaxFraction = 0.4;
  static const FontWeight channelRowNumberWeight = FontWeight.w600;
  static const double separatorWidth = 1;

  // ---- En-tête mobile (.v-mheader, .v-navbar)
  /// Sous la zone système (la maquette compte 62 px avec la barre d'état).
  static const double mobileHeaderPaddingTop = 16;
  static const double mobileHeaderGap = 14;
  static const double mobileHeaderActionsGap = 12;

  /// Sous la zone système (58 px avec la barre d'état dans la maquette).
  static const double navBarPaddingTop = 12;
  static const double navBarMinHeight = 44;

  // ---- Badge (.v-badge, --live)
  static const double badgeHeight = 22;
  static const double badgePaddingX = 8;
  static const double badgeFontSize = 11;

  /// 14 px de hauteur de ligne à 11 px.
  static const double badgeLineHeight = 14 / 11;
  static const FontWeight badgeWeight = FontWeight.w700;

  /// 0.04em.
  static const double badgeLetterSpacingEm = 0.04;
  static const double badgeGap = 6;

  /// Point blanc du badge EN DIRECT (`.v-badge--live::before`).
  static const double badgeLiveDotSize = 6;
  static const double badgeOutlineWidth = 1;

  // ---- Guide (.v-epg, fiche EpgGrid)

  /// Colonne des chaînes : 200 px (PC-06), 60 px sur mobile (MO-06, logos
  /// seuls) ; 12 px entre le logo et le nom, nom de 15 px.
  static const double epgChannelWidthDesktop = 200;
  static const double epgChannelWidthMobile = 60;
  static const double epgChannelGap = 12;
  static const double epgChannelPaddingEnd = 12;
  static const double epgChannelFontSize = 15;

  /// Ligne des heures : 40 px (32 px sur mobile), texte de 13 px (12 px),
  /// 10 px avant chaque heure.
  static const double epgTimesHeightDesktop = 40;
  static const double epgTimesHeightMobile = 32;
  static const double epgTimesFontSizeDesktop = 13;
  static const double epgTimesFontSizeMobile = 12;
  static const double epgTimesPaddingStart = 10;

  /// Lignes de 76 px (64 px sur mobile), 6 px de marge verticale, 4 px
  /// entre les cellules.
  static const double epgRowHeightDesktop = 76;
  static const double epgRowHeightMobile = 64;
  static const double epgRowPaddingY = 6;
  static const double epgCellGap = 4;

  /// Cellule : coins de 12 px, marge de 10 × 12 px (8 × 10 px sur mobile),
  /// titre de 14/18 px, horaires de 12/16 px.
  static const double epgCellRadius = 12;
  static const EdgeInsets epgCellPaddingDesktop = EdgeInsets.symmetric(
    horizontal: 12,
    vertical: 10,
  );
  static const EdgeInsets epgCellPaddingMobile = EdgeInsets.symmetric(
    horizontal: 10,
    vertical: 8,
  );
  static const double epgCellTitleFontSize = 14;
  static const double epgCellTitleLineHeight = 18 / 14;
  static const double epgCellTimeFontSize = 12;
  static const double epgCellTimeLineHeight = 16 / 12;
  static const double epgCellTextGap = 2;

  /// Cellule choisie : horaires en `inverse-text` à 70 %.
  static const double epgSelectedTimeOpacity = 0.7;

  /// Sous cette largeur, la cellule n'affiche que l'heure de début.
  static const double epgCellCompactWidth = 120;

  /// Fenêtre visible : 3 h (6 demi-heures) sur PC, 1 h 30 sur mobile.
  static const Duration epgVisibleSpanDesktop = Duration(hours: 3);
  static const Duration epgVisibleSpanMobile = Duration(minutes: 90);

  /// Part de la fenêtre laissée avant l'heure courante (« Maintenant »).
  static const double epgNowLead = 0.15;

  /// Panneau du programme choisi (PC-06) : 18 × 22 px de marge, 20 px
  /// entre le logo, les textes et le bouton.
  static const EdgeInsets epgDetailsPadding = EdgeInsets.symmetric(
    horizontal: 22,
    vertical: 18,
  );
  static const double epgDetailsGap = 20;

  /// Ligne « maintenant » de 2 px, pastille de 10 px.
  static const double epgNowLineWidth = 2;
  static const double epgNowDot = 10;

  // ---- Lecteur (.v-player, .v-transport, .v-zap, .v-scrubber)

  /// Voile du lecteur (`.v-player__shade`) : sombre en bas pour le
  /// transport, léger en haut pour les boutons.
  static const LinearGradient playerShade = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [
      Color(0x99000000),
      Color(0x00000000),
      Color(0x00000000),
      Color(0x59000000),
    ],
    stops: [0, 0.45, 0.75, 1],
  );

  /// Marges des commandes : maquette MO-11 (paysage, encoche comprise) et
  /// PC-11.
  static const EdgeInsets playerInsetsMobile = EdgeInsets.fromLTRB(
    56,
    20,
    56,
    22,
  );
  static const EdgeInsets playerInsetsDesktop = EdgeInsets.fromLTRB(
    48,
    28,
    48,
    36,
  );
  static const double playerTopGap = 10;
  static const double playerBottomGap = 12;

  /// Haut des panneaux d'options sous la barre du haut (PC-11).
  static const double playerPanelTop = 62;
  static const double playerPanelWidth = 250;

  /// Liste « Épisodes » du lecteur (US07) : 60 % de la hauteur au plus,
  /// elle défile au-delà.
  static const double playerEpisodesMaxHeightFraction = 0.6;

  static const EdgeInsets transportPaddingMobile = EdgeInsets.symmetric(
    horizontal: 18,
    vertical: 16,
  );
  static const EdgeInsets transportPaddingDesktop = EdgeInsets.symmetric(
    horizontal: 22,
    vertical: 20,
  );
  static const double transportGap = 12;
  static const double transportHeadGap = 12;
  static const double transportControlsGap = 8;
  static const double transportKickerFontSize = 12;
  static const FontWeight transportKickerWeight = FontWeight.w600;
  static const double transportTitleFontSize = 18;
  static const double transportTitleLineHeight = 24 / 18;
  static const double transportTitleFontSizeDesktop = 24;
  static const double transportTitleLineHeightDesktop = 30 / 24;
  static const FontWeight transportTitleWeight = FontWeight.w700;

  /// -0.02em.
  static const double transportTitleLetterSpacingEm = -0.02;

  /// `.v-scrubber` : 10 px entre les éléments, piste de 5 px sur
  /// `rgba(255,255,255,0.22)`, remplissage blanc.
  static const double scrubberGap = 10;
  static const double scrubberTrackHeight = 5;
  static const double scrubberTrackOpacity = 0.22;

  /// Textes secondaires sur l'image : `rgba(255,255,255,0.72)` et `0.66`.
  static const double onMediaSecondaryOpacity = 0.72;
  static const double onMediaTertiaryOpacity = 0.66;

  static const double zapWidthMobile = 200;
  static const double zapWidthDesktop = 240;
  static const double zapGap = 8;
  static const EdgeInsets zapButtonPadding = EdgeInsets.symmetric(
    horizontal: 12,
    vertical: 10,
  );
  static const double zapButtonGap = 10;
  static const double zapLabelFontSize = 11;
  static const double zapNameFontSize = 13;
  static const FontWeight zapNameWeight = FontWeight.w600;

  /// Bordure des panneaux sur l'image : `rgba(255,255,255,0.12)`.
  static const double onMediaBorderOpacity = 0.12;

  // ---- Panneau d'options (.v-panel, .v-option)
  static const double panelPadding = 16;
  static const double panelGap = 12;
  static const double panelTitleFontSize = 15;
  static const FontWeight panelTitleWeight = FontWeight.w700;
  static const EdgeInsets optionPadding = EdgeInsets.symmetric(
    horizontal: 12,
    vertical: 10,
  );
  static const double optionRadius = 12;
  static const double optionGap = 10;
  static const double optionFontSize = 15;
  static const FontWeight optionSelectedWeight = FontWeight.w600;

  /// Fond de l'option choisie : `rgba(255,255,255,0.12)` ; survol à moitié.
  static const double optionSelectedOpacity = 0.12;
  static const double optionHoverOpacity = 0.06;

  // ---- Commandes du lecteur : masquage (fiche Commandes du lecteur)

  /// Les commandes disparaissent après 4 s sans interaction.
  static const Duration playerControlsTimeout = Duration(seconds: 4);

  /// Durée du fondu d'apparition et de disparition des commandes.
  static const Duration playerControlsFade = Duration(milliseconds: 200);

  // ---- Hero (.v-hero)
  /// `.v-hero__content` : 96 px au-dessus du bas, 580 px de large au plus.
  static const double heroContentBottom = 96;
  static const double heroContentMaxWidth = 580;
  static const double heroContentGap = 18;

  /// Place gardée en haut pour la barre posée sur le hero (28 px de marge,
  /// pilule de 52 px, marge sous la pilule).
  static const double heroTopReserve = 120;

  /// `.v-hero__fade` : fondu vers `bg` sur les 260 px du bas.
  static const double heroFadeHeight = 260;
  static const double heroEyebrowGap = 10;
  static const double heroEyebrowFontSize = 13;
  static const FontWeight heroEyebrowWeight = FontWeight.w600;

  /// 0.04em.
  static const double heroEyebrowLetterSpacingEm = 0.04;
  static const double heroDescFontSize = 18;
  static const double heroDescLineHeight = 1.5;

  /// `.v-hero__progress` : barre de 220 px, 14 px avant le temps restant
  /// (14 px, `on-media` à 75 %).
  static const double heroProgressWidth = 220;
  static const double heroProgressGap = 14;
  static const double heroProgressFontSize = 14;
  static const double heroProgressOpacity = 0.75;

  /// `.v-hero__actions` : 12 px entre les boutons, 6 px de plus au-dessus.
  static const double heroActionsGap = 12;
  static const double heroActionsTop = 6;

  /// Textes secondaires sur l'image : `rgba(255,255,255,0.8)`.
  static const double heroOnMediaSecondaryOpacity = 0.8;

  /// Voile latéral `.v-hero__scrim`, de `rgba(10,10,12,0.9)` à transparent.
  static const LinearGradient heroScrim = LinearGradient(
    colors: [Color(0xE60A0A0C), Color(0x8C0A0A0C), Color(0x000A0A0C)],
    stops: [0, 0.42, 0.72],
  );

  /// Largeur minimale de la zone du logo, à droite du texte, quand le hero
  /// n'a pas d'image (décision US14) ; en dessous, pas de logo.
  static const double heroLogoMinWidth = 240;

  /// Taille du logo dans cette zone.
  static const Size heroLogoSize = Size(320, 180);

  /// Le hero remonte sous la première rangée (`margin-top: -48px`, PC-04).
  static const double heroRailOverlap = 48;

  // ---- Carte vedette (.v-feature)
  static const double featureHeight = 176;
  static const double featureBadgeInset = 12;
  static const double featureBodyInset = 14;
  static const double featureBodyGap = 6;

  /// Titre : 21 px en 800, -0.02em (MO-04).
  static const double featureTitleFontSize = 21;
  static const FontWeight featureTitleWeight = FontWeight.w800;
  static const double featureTitleLetterSpacingEm = -0.02;

  /// `rgba(0,0,0,0.78)` en bas, transparent à 62 %.
  static const LinearGradient featureScrim = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [Color(0xC7000000), Color(0x00000000)],
    stops: [0, 0.62],
  );

  /// Logo d'une carte sans image (décision US14), en haut à droite.
  static const Size featureLogoSize = Size(128, 72);

  /// Légende à 80 % d'opacité (MO-04).
  static const double featureCaptionOpacity = 0.8;

  // ---- Rangée (.v-section, .v-rail)
  static const double sectionGap = 6;
  static const double sectionHeadGap = 16;

  /// Titre de rangée sur mobile : `title-3` ramené à 20 px (MO-04).
  static const double sectionTitleFontSizeMobile = 20;

  /// `.v-section__more` : 15 px en 500, `text-secondary`.
  static const double sectionMoreFontSize = 15;
  static const EdgeInsets railPadding = EdgeInsets.only(top: 14, bottom: 10);
  static const EdgeInsets railPaddingMobile = EdgeInsets.only(
    top: 10,
    bottom: 6,
  );

  /// `.v-rail--tight` : 18 px entre les tuiles et les affiches.
  static const double railGapTight = 18;

  /// Part de la largeur visible parcourue par une flèche.
  static const double railArrowStep = 0.8;

  /// Écart entre deux rangées de l'Accueil : 36 px sur PC (PC-04), 14 px
  /// sur mobile (`margin-top`, MO-04).
  static const double homeRailGap = 36;
  static const double homeRailGapMobile = 14;

  /// Écart entre les rangées de l'accueil PC (PC-04).
  static const double homeSectionsGap = 36;

  // ---- Tuile de chaîne (.v-channel-tile)
  static const double channelTileWidth = 210;

  /// Largeur sur mobile (MO-04).
  static const double channelTileWidthMobile = 150;
  static const double channelTileGap = 10;

  /// `.v-channel-tile__row` : barre et heure de fin (12 px), 8 px entre
  /// elles, 6 px sous le titre.
  static const double channelTileRowGap = 8;
  static const double channelTileRowTop = 6;
  static const double channelTileRowFontSize = 12;
  static const double channelTileTitleFontSize = 14;
  static const double channelTileTitleLineHeight = 18 / 14;
  static const FontWeight channelTileTitleWeight = FontWeight.w600;

  /// Nom écrit dans la tuile quand la chaîne n'a pas de logo : 28 px en
  /// 800, -0.03em (21 px sur mobile, MO-04).
  static const double channelTileArtFontSize = 28;
  static const double channelTileArtFontSizeMobile = 21;
  static const FontWeight channelTileArtWeight = FontWeight.w800;
  static const double channelTileArtLetterSpacingEm = -0.03;

  /// Marge autour du logo dans la surface 16:9.
  static const double channelTileArtInset = 0.18;

  // ---- Carte source (.v-source__icon) et carte de choix (PC-01)
  static const double sourceIconSize = 48;

  /// 14 px entre l'icône, le titre et la description (PC-01).
  static const double sourceChoiceGap = 14;

  /// Largeur minimale d'une carte de choix (`minmax(260px, 1fr)`).
  static const double sourceChoiceMinWidth = 260;

  /// Ligne de l'écran Sources (.v-source) : 18 px de marge, 16 px entre les
  /// éléments ; mobile (MO-03) : 14 px et 12 px, icône de 40 px.
  static const double sourceRowPadding = 18;
  static const double sourceRowGap = 16;
  static const double sourceRowPaddingMobile = 14;
  static const double sourceRowGapMobile = 12;
  static const double sourceIconSizeMobile = 40;

  /// `.v-source__name` : 17 px en 600 (16 px sur mobile).
  static const double sourceNameFontSize = 17;
  static const double sourceNameFontSizeMobile = 16;
  static const FontWeight sourceNameWeight = FontWeight.w600;

  /// `.v-source__meta` : 13 px (12 px sur mobile), 6 px × 14 px entre les
  /// méta, 4 px sous le nom.
  static const double sourceMetaFontSizeMobile = 12;
  static const double sourceMetaGapX = 14;
  static const double sourceMetaGapY = 6;
  static const double sourceBodyGap = 4;

  /// À partir de cet agrandissement du texte, les commandes d'une ligne
  /// source passent sous le nom (décision US11, texte à 200 %).
  static const double sourceRowStackedTextScale = 1.5;

  /// `.v-source--off`.
  static const double sourceOffOpacity = 0.55;

  /// Progression sous la ligne : alignée sur le texte (icône + écart), 8 px
  /// au-dessus (6 px sur mobile).
  static const double sourceProgressGap = 8;
  static const double sourceProgressGapMobile = 6;

  // ---- Interrupteur (.v-toggle)
  static const double toggleWidth = 51;
  static const double toggleHeight = 31;
  static const double toggleThumbSize = 27;
  static const double toggleInset = 2;

  /// `box-shadow: 0 2px 6px rgba(0,0,0,0.3)` du curseur.
  static const List<BoxShadow> toggleThumbShadow = [
    BoxShadow(color: Color(0x4D000000), offset: Offset(0, 2), blurRadius: 6),
  ];

  // ---- Groupe de réglages (.v-group-title, .v-group, .v-group__row)
  /// `.v-group-title` : 13/18 px en 600, capitales, 0.04em ; 16 px sur les
  /// côtés, 8 px dessous.
  static const FontWeight settingsTitleWeight = FontWeight.w600;
  static const double settingsTitleLetterSpacingEm = 0.04;
  static const EdgeInsets settingsTitlePadding = EdgeInsets.fromLTRB(
    16,
    0,
    16,
    8,
  );

  /// `.v-group__row` : 54 px au moins, 10 × 16 px de marge, 14 px entre les
  /// éléments, texte de 16 px.
  static const double settingsRowMinHeight = 54;
  static const EdgeInsets settingsRowPadding = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 10,
  );
  static const double settingsRowGap = 14;
  static const double settingsRowFontSize = 16;

  /// `.v-group__label` : 2 px entre le libellé et le `small` (13 px).
  static const double settingsLabelGap = 2;

  /// « Ensuite sur … » (PC-05) : lignes `.v-group__row`, heure dans une
  /// colonne de 56 px.
  static const double upNextTimeWidth = 56;

  /// Aperçu de Direct (PC-05) : textes du programme sur 620 px au plus.
  static const double livePreviewTextMaxWidth = 620;

  /// `.v-group__value` : 15 px.
  static const double settingsValueFontSize = 15;

  /// Largeur maximale de la valeur, en part de la ligne : `.v-group__label`
  /// prend la place libre (`flex: 1`), la valeur sa largeur naturelle,
  /// réduite seulement si la ligne manque de place.
  static const double settingsValueMaxWidthFraction = 0.5;

  /// `.v-group__icon` : carré de 32 px, coins de 9 px, fond `surface-2`.
  static const double settingsIconBox = 32;
  static const double settingsIconRadius = 9;

  /// Survol d'une ligne cliquable (PC) : `surface-2` à 50 %.
  static const double settingsRowHoverOpacity = 0.5;

  /// À partir de cet agrandissement du texte, la valeur et le contrôle de
  /// droite passent sous le libellé (texte à 200 %, décision US15).
  static const double settingsStackedTextScale = 1.5;

  /// `.v-tv .v-group*` : lignes de 84 px, 16 × 26 px de marge, 20 px entre
  /// les éléments, texte de 26 px (20 px pour `small`, 24 px pour la
  /// valeur), titre de 20 px, groupe aux coins de 24 px.
  static const double settingsRowMinHeightTv = 84;
  static const EdgeInsets settingsRowPaddingTv = EdgeInsets.symmetric(
    horizontal: 26,
    vertical: 16,
  );
  static const double settingsRowGapTv = 20;
  static const double settingsRowFontSizeTv = 26;
  static const double settingsSubtitleFontSizeTv = 20;
  static const double settingsValueFontSizeTv = 24;
  static const double settingsTitleFontSizeTv = 20;
  static const EdgeInsets settingsTitlePaddingTv = EdgeInsets.fromLTRB(
    24,
    0,
    24,
    12,
  );
  static const double settingsGroupRadiusTv = 24;

  /// `.v-tv .v-group__row.is-focused` : blanc inversé, coins de 18 px,
  /// agrandi à 1.03 ; valeur et chevron à 72 %.
  static const double settingsRowRadiusTv = 18;
  static const double settingsRowFocusScaleTv = 1.03;
  static const double settingsRowFocusedSecondaryOpacity = 0.72;

  // ---- Écran Réglages (PC-14, MO-14)
  /// PC : colonne de 1080 px au plus, deux colonnes de 420 px au moins,
  /// 28 px entre les groupes, 32 px entre les colonnes.
  static const double settingsMaxWidth = 1080;
  static const double settingsColumnMinWidth = 420;
  static const double settingsSectionGap = 28;

  /// Mobile : 22 px entre les groupes.
  static const double settingsSectionGapMobile = 22;

  // ---- Dialogue et feuille (.v-dialog, .v-sheet, .v-backdrop)
  static const double dialogMaxWidth = 420;
  static const double dialogPadding = 28;
  static const double dialogGap = 18;
  static const double dialogActionsGap = 10;
  static const double dialogMargin = 24;

  /// `.v-dialog__title` : 22/28 px en 700, -0.015em.
  static const double dialogTitleFontSize = 22;
  static const double dialogTitleLineHeight = 28 / 22;
  static const FontWeight dialogTitleWeight = FontWeight.w700;
  static const double dialogTitleLetterSpacingEm = -0.015;

  /// `.v-dialog__text` : 15/22 px.
  static const double dialogTextFontSize = 15;
  static const double dialogTextLineHeight = 22 / 15;

  /// `.v-backdrop` : noir à 55 %.
  static const Color dialogBackdrop = Color(0x8C000000);

  /// `.v-sheet` : 10 px en haut, 20 px sur les côtés, 34 px en bas, 16 px
  /// entre les éléments, coins de 28 px en haut.
  static const EdgeInsets sheetPadding = EdgeInsets.fromLTRB(20, 10, 20, 34);
  static const double sheetGap = 16;
  static const double sheetRadius = 28;

  /// `.v-sheet__grabber` : 36 × 5 px, `text-tertiary` à 60 %.
  static const Size sheetGrabberSize = Size(36, 5);
  static const double sheetGrabberOpacity = 0.6;

  // ---- Écran Bienvenue (PC-01, MO-01)
  /// Colonne centrale PC : 860 px au plus, 40 px entre les blocs.
  static const double welcomeMaxWidth = 860;
  static const double welcomeGap = 40;

  /// Écart entre les boutons de l'écran Bienvenue mobile (MO-01 : `gap:
  /// 10px`).
  static const double welcomeButtonGap = 10;

  // ---- TV (« Adapter aux écrans », fiche Focus TV)
  /// Agrandissement au focus sur TV (`focus-scale` vaut 1.05 ailleurs).
  static const double tvFocusScale = 1.08;

  /// Marge de sécurité haute et basse (les côtés utilisent `space-tv`).
  static const double tvSafeVertical = 54;

  // Recherche (PC-13, MO-13, US04).

  /// Écart entre les colonnes Programmes et Chaînes sur PC.
  static const double searchColumnGap = 40;

  /// Écart entre les sections empilées sur mobile.
  static const double searchSectionGapMobile = 18;

  /// Écart entre le champ et les chips sur mobile.
  static const double searchChipsGapMobile = 14;

  // ---- Affiche (.v-poster, fiche Poster, US06)
  /// 160 px sur PC, 120 px en `--sm` (rangées mobiles), 2:3.
  static const double posterWidth = 160;
  static const double posterWidthSm = 120;
  static const double posterAspectRatio = 2 / 3;

  /// Coins de `--sm` : 12 px (`radius-md` sinon).
  static const double posterRadiusSm = 12;

  /// Tuile « Voir plus » au bout d'une rangée d'affiches (Accueil, demande
  /// du 14/12/2026) : rond de 48 px (36 en `--sm`, 72 sur TV), flèche à la
  /// moitié du rond.
  static const double posterMoreCircle = 48;
  static const double posterMoreCircleSm = 36;
  static const double posterMoreCircleTv = 72;
  static const double posterMoreIconRatio = 0.5;
  static const EdgeInsets posterPadding = EdgeInsets.all(16);
  static const EdgeInsets posterPaddingSm = EdgeInsets.all(12);

  /// Titre posé sur l'affiche tant que l'image n'est pas chargée.
  static const double posterTitleFontSize = 19;
  static const double posterTitleFontSizeSm = 15;
  static const double posterTitleLineHeight = 1.05;
  static const FontWeight posterTitleWeight = FontWeight.w800;
  static const double posterTitleLetterSpacingEm = -0.02;

  /// Barre de reprise (`__bar`) : 4 px en bas.
  static const double posterBarHeight = 4;

  // ---- Carte média (.v-media-card, fiche MediaCard, US08)
  /// Largeur : `FormFactor.mediaCardWidth` (320, 240 en `--sm`, 420 sur
  /// TV). 12 px entre l'image et la méta.
  static const double mediaCardGap = 12;

  /// Titre posé sur l'image : 22 px en 800, -0.02em, interligne 1.05, à
  /// 16 px des bords et 14 px du bas ; 18 px sur mobile (MO-04).
  static const double mediaCardTitleFontSize = 22;
  static const double mediaCardTitleFontSizeSm = 18;
  static const FontWeight mediaCardTitleWeight = FontWeight.w800;
  static const double mediaCardTitleLineHeight = 1.05;
  static const double mediaCardTitleLetterSpacingEm = -0.02;
  static const double mediaCardTitleInsetX = 16;
  static const double mediaCardTitleInsetBottom = 14;

  /// Barre de reprise (`__bar`) : 4 px en bas de l'image.
  static const double mediaCardBarHeight = 4;

  /// Méta : 14/18 px, 13 px sur mobile (MO-04), 12 px entre les deux
  /// textes ; le premier en 600.
  static const double mediaCardMetaFontSize = 14;
  static const double mediaCardMetaFontSizeSm = 13;
  static const double mediaCardMetaLineHeight = 18 / 14;
  static const double mediaCardMetaGap = 12;
  static const FontWeight mediaCardMetaWeight = FontWeight.w600;

  /// Badge en haut à gauche de l'image (DIRECT), et logo posé au-dessus du
  /// titre quand il n'y a pas d'image (Recherche TV, TV-13).
  static const double mediaCardBadgeInset = 12;
  static const double mediaCardBadgeInsetTv = 18;
  static const Alignment mediaCardPlaceholderAlignment = Alignment(0, -0.35);

  // ---- Épisode (.v-episode, US07)
  /// Vignette 16:9 de 176 px (128 px en `--compact`), barre de 3 px.
  static const double episodeThumbWidth = 176;
  static const double episodeThumbWidthCompact = 128;
  static const double episodeThumbAspectRatio = 16 / 9;
  static const double episodeBarHeight = 3;

  /// 14 px au-dessus et en dessous, 16 px entre vignette et texte, 4 px
  /// entre les lignes, 12 px entre titre et durée.
  static const double episodePaddingY = 14;
  static const double episodeGap = 16;
  static const double episodeLineGap = 4;
  static const double episodeTitleGap = 12;

  /// Titre 16 px (15 px en `--compact`), résumé 14/20 px (13/18 px),
  /// « Vu » 13 px.
  static const double episodeTitleFontSize = 16;
  static const double episodeTitleFontSizeCompact = 15;
  static const FontWeight episodeTitleWeight = FontWeight.w600;
  static const double episodeDescFontSize = 14;
  static const double episodeDescLineHeight = 20 / 14;
  static const double episodeDescFontSizeCompact = 13;
  static const double episodeDescLineHeightCompact = 18 / 13;
  static const double episodeSeenFontSize = 13;
  static const FontWeight episodeSeenWeight = FontWeight.w600;
  static const double episodeSeenGap = 4;

  /// Liste des épisodes de la fiche série (PC-10) : 980 px au plus.
  static const double episodeListMaxWidth = 980;

  // ---- Épisode suivant (.v-upnext, US07)
  /// Carte de 440 px (PC-12), 12 px de marge intérieure, 14 px entre
  /// vignette et texte ; vignette 16:9 de 132 px, coins de 12 px.
  static const double upNextWidth = 440;
  static const double upNextPadding = 12;
  static const double upNextGap = 14;
  static const double upNextThumbWidth = 132;
  static const double upNextThumbRadius = 12;
  static const double upNextLineGap = 4;
  static const double upNextActionsTop = 6;
  static const double upNextActionsGap = 8;

  /// « Épisode suivant dans 8 s » : texte `on-media` à 72 %.
  static const double upNextCaptionOpacity = 0.72;

  /// Au-dessus des commandes du lecteur (PC-12 : 196 px du bas).
  static const double upNextBottomDesktop = 196;
  static const double upNextBottomMobile = 120;

  /// Badge (`__badge`) : 10 px du haut et de la droite.
  static const double posterBadgeInset = 10;

  /// Légende (`.v-poster-caption`) : 10 px sous l'affiche, 2 px entre les
  /// lignes, 14 px puis 13 px.
  static const double posterCaptionTop = 10;
  static const double posterCaptionGap = 2;
  static const double posterCaptionFontSize = 14;
  static const double posterCaptionSubFontSize = 13;

  /// Grille d'affiches (`.v-grid`) : colonnes de 150 px au moins (PC-07),
  /// 28 px entre les rangées, 20 px entre les colonnes.
  static const double posterGridMinWidth = 150;
  static const double posterGridRowGap = 28;
  static const double posterGridColumnGap = 20;

  /// `.v-grid--mobile` : 3 colonnes, 16 px entre les rangées, 10 px entre
  /// les colonnes.
  static const int posterGridColumnsMobile = 3;
  static const double posterGridRowGapMobile = 16;
  static const double posterGridColumnGapMobile = 10;

  /// Rangée d'affiches (`.v-rail--tight`, PC-09) : 18 px entre les
  /// affiches.
  static const double posterRailGap = 18;

  // ---- Fiche film (PC-09, MO-09)
  /// `.v-detail-meta` : 15 px, 8 px entre les lignes, 14 px entre les
  /// éléments.
  static const double detailMetaFontSize = 15;
  static const double detailMetaRunGap = 8;
  static const double detailMetaGap = 14;

  /// Contenu du hero de la fiche PC : 620 px au plus.
  static const double detailHeroMaxWidth = 620;

  /// `.v-kv` : première colonne de 120 px, 10 px entre les lignes, 20 px
  /// entre les colonnes, 15 px.
  static const double detailKeyWidth = 120;
  static const double detailKvRowGap = 10;
  static const double detailKvColumnGap = 20;
  static const double detailKvFontSize = 15;

  /// Colonnes « À propos » (420 px au moins) et détails (360 px au moins),
  /// 48 px entre elles.
  static const double detailAboutMinWidth = 420;
  static const double detailKvMinWidth = 360;
  static const double detailColumnsGap = 48;

  /// Image de la fiche mobile : 340 px, fondu de 200 px, contenu remonté
  /// de 40 px.
  static const double detailArtHeightMobile = 340;
  static const double detailFadeHeightMobile = 200;
  static const double detailOverlapMobile = 40;

  /// Boutons posés sur l'image mobile : 16 px des bords.
  static const double detailButtonInsetMobile = 16;

  /// Synopsis mobile : 15 px, interligne 22 px.
  static const double detailBodyFontSizeMobile = 15;
  static const double detailBodyLineHeightMobile = 22 / 15;

  // ---- Lecteur VOD (PC-12, MO-12)
  /// Curseur de la barre (`__knob`) : 14 px, ombre `0 2px 6px` à 40 %.
  static const double scrubberKnobSize = 14;
  static const double scrubberKnobShadowBlur = 6;
  static const double scrubberKnobShadowOffset = 2;
  static const double scrubberKnobShadowOpacity = 0.4;

  /// Mémoire tampon (`__buffer`) : blanc à 32 %.
  static const double scrubberBufferOpacity = 0.32;

  /// Zone tactile de la barre, plus haute que la piste de 5 px.
  static const double scrubberHitHeight = 32;

  /// Commandes centrales du lecteur mobile : 36 px entre les boutons,
  /// Pause en 68 px.
  static const double vodCenterGap = 36;
  static const double vodCenterPrimarySize = 68;

  // ======================================================================
  // ---- TV : bloc `.v-tv` de bundle.css (T09)
  // Tailles en pixels de la surface 1920 × 1080 (VTvViewport). Les lignes
  // de réglages (`settings*Tv`) sont plus haut, avec leur composant.

  // ---- Focus TV (fiche Focus TV)
  /// Élément sélectionné mais non focalisé (onglet courant, chip actif) :
  /// voile blanc à 20 %, jamais le blanc plein.
  static const double tvSelectedVeilOpacity = 0.2;

  /// Liseré des cartes et affiches focalisées : 4 px, blanc à 90 %.
  static const double tvFocusRingWidth = 4;
  static const Color tvFocusRingColor = Color(0xE6FFFFFF);

  /// Textes secondaires d'une ligne en blanc inversé : 72 %.
  static const double tvInverseSecondaryOpacity = 0.72;

  // ---- Bouton (.v-tv .v-btn, --sm)
  static const double buttonHeightTv = 68;
  static const double buttonPaddingXTv = 40;
  static const double buttonFontSizeTv = 26;
  static const double buttonGapTv = 14;
  static const double buttonIconSizeTv = 28;
  static const double buttonHeightSmTv = 56;
  static const double buttonPaddingXSmTv = 28;
  static const double buttonFontSizeSmTv = 22;

  // ---- Bouton icône (.v-tv .v-icon-btn) : focus en blanc inversé, 1.1
  static const double iconButtonSizeTv = 68;
  static const double iconButtonIconSizeTv = 28;

  // ---- Barre du haut et pilule (.v-tv .v-topbar, .v-brand, .v-nav)
  static const double topBarPaddingTopTv = 48;
  static const double brandFontSizeTv = 30;
  static const double brandGapTv = 14;
  static const double brandMarkSizeTv = 40;
  static const double brandMarkRadiusTv = 11;
  static const double navPaddingTv = 6;
  static const double navGapTv = 6;
  static const double navItemFontSizeTv = 24;
  static const double navItemPaddingXTv = 32;
  static const double navItemPaddingYTv = 14;

  // ---- Chips (.v-tv .v-chip)
  static const double chipHeightTv = 54;
  static const double chipPaddingXTv = 28;
  static const double chipFontSizeTv = 22;

  // ---- Badge (.v-tv .v-badge)
  static const double badgeHeightTv = 32;
  static const double badgePaddingXTv = 12;
  static const double badgeFontSizeTv = 16;
  static const double badgeRadiusTv = 8;
  static const double badgeLiveDotSizeTv = 8;

  // ---- Progression (.v-tv .v-progress)
  static const double progressHeightTv = 5;

  // ---- Logo de chaîne (.v-tv .v-logo, --sm)
  static const double logoSizeTv = 72;
  static const double logoRadiusTv = 18;
  static const double logoFontSizeTv = 18;
  static const double logoSizeSmTv = 56;
  static const double logoRadiusSmTv = 14;
  static const double logoFontSizeSmTv = 15;

  // ---- Rangée (.v-tv .v-section, .v-rail)
  static const double sectionGapTv = 4;
  static const double sectionMoreFontSizeTv = 22;
  static const EdgeInsets railPaddingTv = EdgeInsets.only(top: 22, bottom: 18);
  static const double railGapTv = 36;

  // ---- Carte média (.v-tv .v-media-card) : largeur 420 px
  // (FormFactor.mediaCardWidth)
  static const double mediaCardGapTv = 16;
  static const double mediaCardRadiusTv = 20;
  static const double mediaCardOverlayTitleFontSizeTv = 30;
  static const double mediaCardOverlayTitleLeftTv = 22;
  static const double mediaCardOverlayTitleBottomTv = 20;
  static const double mediaCardBarHeightTv = 6;
  static const double mediaCardMetaFontSizeTv = 22;
  static const double mediaCardMetaLineHeightTv = 28 / 22;

  // ---- Affiche (.v-tv .v-poster) : largeur 220 px
  // (FormFactor.posterWidth)
  static const EdgeInsets posterPaddingTv = EdgeInsets.all(22);
  static const double posterTitleFontSizeTv = 26;
  static const double posterRadiusTv = 18;
  static const double posterCaptionFontSizeTv = 22;
  static const double posterCaptionSecondaryFontSizeTv = 20;

  // ---- Hero (.v-tv .v-hero, .v-detail-meta)
  static const double heroContentMaxWidthTv = 900;
  static const double heroContentGapTv = 24;
  static const double heroContentBottomTv = 300;
  static const double heroEyebrowFontSizeTv = 22;
  static const double heroEyebrowGapTv = 14;
  static const double heroDescFontSizeTv = 28;
  static const double heroDescLineHeightTv = 40 / 28;
  static const double heroProgressFontSizeTv = 22;
  static const double heroProgressWidthTv = 320;
  static const double heroActionsGapTv = 18;
  static const double detailMetaFontSizeTv = 24;
  static const double detailMetaRunGapTv = 10;
  static const double detailMetaGapTv = 20;

  // ---- Ligne de chaîne (.v-tv .v-channel-row) : sans bordure, blanc
  // inversé et 1.04 au focus
  static const double channelRowGapTv = 22;
  static const EdgeInsets channelRowPaddingTv = EdgeInsets.symmetric(
    horizontal: 20,
    vertical: 16,
  );
  static const double channelRowRadiusTv = 20;
  static const double channelRowNameFontSizeTv = 26;
  static const double channelRowNameLineHeightTv = 32 / 26;
  static const double channelRowSecondaryFontSizeTv = 22;
  static const double channelRowProgramFontSizeTv = 22;
  static const double channelRowProgramLineHeightTv = 28 / 22;
  static const double channelRowNumberWidthTv = 44;
  static const double channelRowFocusScaleTv = 1.04;

  /// Piste de la progression d'une ligne en blanc inversé : noir à 15 %.
  static const Color channelRowInverseTrackTv = Color(0x26000000);

  // ---- Guide (.v-tv .v-epg)
  static const double epgChannelWidthTv = 320;
  static const double epgTimesHeightTv = 56;
  static const double epgTimesFontSizeTv = 22;
  static const double epgTimesPaddingStartTv = 14;
  static const double epgChannelGapTv = 18;
  static const double epgChannelFontSizeTv = 24;
  static const double epgRowHeightTv = 104;
  static const double epgRowPaddingYTv = 8;
  static const double epgCellGapTv = 6;
  static const double epgCellRadiusTv = 16;
  static const EdgeInsets epgCellPaddingTv = EdgeInsets.symmetric(
    horizontal: 18,
    vertical: 14,
  );
  static const double epgCellTitleFontSizeTv = 24;
  static const double epgCellTitleLineHeightTv = 30 / 24;
  static const double epgCellTimeFontSizeTv = 20;
  static const double epgCellTimeLineHeightTv = 26 / 20;
  static const double epgCellFocusScaleTv = 1.03;
  static const double epgNowLineWidthTv = 3;

  // ---- Lecteur (.v-tv .v-transport, .v-scrubber)
  static const EdgeInsets transportPaddingTv = EdgeInsets.symmetric(
    horizontal: 32,
    vertical: 28,
  );
  static const double transportGapTv = 18;
  static const double transportRadiusTv = 28;
  static const double transportKickerFontSizeTv = 22;
  static const double transportTitleFontSizeTv = 36;
  static const double transportTitleLineHeightTv = 44 / 36;
  static const double scrubberFontSizeTv = 22;
  static const double scrubberGapTv = 16;
  static const double scrubberTrackHeightTv = 8;
  static const double scrubberKnobSizeTv = 22;

  // ---- Panneau d'options (.v-tv .v-panel, .v-option)
  static const double panelPaddingTv = 22;
  static const double panelGapTv = 14;
  static const double panelRadiusTv = 28;
  static const double panelTitleFontSizeTv = 24;
  static const double optionFontSizeTv = 24;
  static const EdgeInsets optionPaddingTv = EdgeInsets.symmetric(
    horizontal: 20,
    vertical: 16,
  );
  static const double optionRadiusTv = 16;

  // ---- Épisode suivant (.v-tv .v-upnext)
  /// Assez large pour le titre et les deux boutons côte à côte, à droite
  /// de la vignette de 240 px.
  static const double upNextWidthTv = 760;
  static const double upNextLineGapTv = 6;
  static const double upNextActionsTopTv = 16;
  static const double upNextActionsGapTv = 20;

  /// Au-dessus du transport TV (226 px, posé à 54 px du bas).
  static const double upNextBottomTv = 304;
  static const double upNextPaddingTv = 18;
  static const double upNextGapTv = 22;
  static const double upNextRadiusTv = 28;
  static const double upNextThumbWidthTv = 240;
  static const double upNextThumbRadiusTv = 16;

  // ---- Tuile de chaîne sur TV : absente du bloc `.v-tv`, textes ramenés
  // aux tailles des cartes TV (`.v-tv .v-media-card`).
  static const double channelTileWidthTv = 300;
  static const double channelTileGapTv = 14;
  static const double channelTileTitleFontSizeTv = 24;
  static const double channelTileTitleLineHeightTv = 30 / 24;
  static const double channelTileRowFontSizeTv = 22;
  static const double channelTileArtFontSizeTv = 40;

  // ---- État vide sur TV : colonnes à la mesure des textes et boutons TV.
  static const double emptyMaxWidthTv = 760;
  static const double emptyActionsMaxWidthTv = 480;
  static const double emptyActionsGapTv = 18;

  // ---- Interrupteur (.v-tv .v-toggle)
  static const double toggleWidthTv = 68;
  static const double toggleHeightTv = 40;
  static const double toggleThumbSizeTv = 36;

  // ---- Champ (.v-tv .v-field)
  static const double fieldLabelFontSizeTv = 22;
  static const double fieldLabelLineHeightTv = 28 / 22;
  static const double fieldInputHeightTv = 76;
  static const double fieldInputPaddingXTv = 24;
  static const double fieldInputFontSizeTv = 28;
  static const double fieldInputRadiusTv = 18;
  static const double fieldHintFontSizeTv = 20;
  static const double fieldHintLineHeightTv = 26 / 20;

  /// Focus du champ : bordure `text-primary` et halo blanc de 4 px à 25 %.
  static const double fieldFocusRingWidthTv = 4;
  static const Color fieldFocusRingColorTv = Color(0x40FFFFFF);

  // ---- Carte source (.v-tv .v-source) : focus `surface-2`, 1.03, liseré
  static const EdgeInsets sourceRowPaddingTv = EdgeInsets.symmetric(
    horizontal: 30,
    vertical: 26,
  );
  static const double sourceRowGapTv = 24;
  static const double sourceRowRadiusTv = 24;
  static const double sourceIconSizeTv = 64;
  static const double sourceIconRadiusTv = 18;
  static const double sourceNameFontSizeTv = 28;
  static const double sourceMetaFontSizeTv = 22;
  static const double sourceMetaGapXTv = 20;
  static const double sourceMetaGapYTv = 8;
  static const double sourceFocusScaleTv = 1.03;

  // ---- Toast (.v-tv .v-toast)
  static const double toastFontSizeTv = 24;
  static const EdgeInsets toastPaddingTv = EdgeInsets.fromLTRB(18, 18, 28, 18);
  static const double toastGapTv = 16;
  static const double toastIconSizeTv = 44;

  // ---- État vide (.v-tv .v-empty__icon)
  static const double emptyIconBoxTv = 128;
  static const double emptyIconRadiusTv = 36;
  static const double emptyIconSizeTv = 58;

  // ---- Épisode (.v-tv .v-episode) : sans bordure, focus `surface-1`,
  // 1.03, liseré
  static const double episodeGapTv = 28;
  static const EdgeInsets episodePaddingTv = EdgeInsets.symmetric(
    horizontal: 20,
    vertical: 18,
  );
  static const double episodeRadiusTv = 22;
  static const double episodeThumbWidthTv = 300;
  static const double episodeThumbRadiusTv = 14;
  static const double episodeTitleFontSizeTv = 28;
  static const double episodeDescFontSizeTv = 22;
  static const double episodeDescLineHeightTv = 30 / 22;
  static const double episodeSeenFontSizeTv = 20;
  static const double episodeFocusScaleTv = 1.03;

  // ---- Clavier à l'écran (.v-keyboard, .v-key ; TV-02 pour le grand)
  static const int keyboardColumns = 7;
  static const double keyboardKeyWidth = 64;
  static const double keyboardKeyHeight = 64;
  static const double keyboardGap = 10;

  /// TV-02 : touches de 84 × 76 px, 12 px entre elles.
  static const double keyboardKeyWidthLarge = 84;
  static const double keyboardKeyHeightLarge = 76;
  static const double keyboardGapLarge = 12;
  static const double keyboardKeyRadius = 14;
  static const double keyboardKeyFontSize = 26;
  static const double keyboardKeyWideFontSize = 20;
  static const FontWeight keyboardKeyWeight = FontWeight.w600;

  /// `.v-key.is-focused` : blanc inversé, agrandie à 1.12.
  static const double keyboardKeyFocusScale = 1.12;

  // ---- Jumelage TV (.v-pair ; TV-01 pour la colonne)
  static const double pairGap = 40;
  static const double pairPadding = 36;
  static const double pairRadius = 28;
  static const double pairQrSize = 240;
  static const double pairQrPadding = 16;
  static const double pairQrRadius = 20;
  static const double pairCodeFontSize = 44;
  static const FontWeight pairCodeWeight = FontWeight.w800;

  /// 0.12em à 44 px.
  static const double pairCodeLetterSpacing = 5.28;
  static const double pairTextGap = 16;

  /// TV-01 : colonne de 900 px, 48 px de marge, QR de 280 px.
  static const double pairColumnWidth = 900;
  static const double pairColumnPadding = 48;
  static const double pairColumnGap = 28;
  static const double pairColumnQrSize = 280;
  static const double pairColumnTextGap = 18;
  static const double pairAddressGap = 10;

  /// Fond blanc obligatoire du QR code (`.v-pair__qr`) et modules
  /// sombres (#111 de la fiche), quel que soit le thème.
  static const Color pairQrBackground = Color(0xFFFFFFFF);
  static const Color pairQrForeground = Color(0xFF111111);

  // ---- Écrans TV-01 et TV-02
  /// TV-01 : 96 px entre le texte et le bloc de jumelage.
  static const double tvPairingScreenGap = 96;

  /// TV-01 : titre de 76 px sur 80.
  static const double tvWelcomeTitleFontSize = 76;
  static const double tvWelcomeTitleLineHeight = 80 / 76;
  static const double tvWelcomeTextMaxWidth = 680;

  /// TV-02 : titre de 48 px sur 56, 96 px entre formulaire et clavier.
  static const double tvAddSourceTitleFontSize = 48;
  static const double tvAddSourceTitleLineHeight = 56 / 48;
  static const double tvAddSourceKeyboardTop = 38;

  // ======================================================================
  // ---- Écrans TV (T10), d'après les maquettes TV-03 à TV-14

  /// TV-04 : texte du hero à 390 px du bas, au-dessus de la rangée ;
  /// fondu de 460 px.
  static const double tvHomeHeroContentBottom = 390;
  static const double tvHomeHeroFadeHeight = 460;

  /// TV-04 : la première rangée dépasse de 60 px sous le bas de l'écran.
  static const double tvHomeRailOverflow = 60;

  /// Écart entre deux rangées des écrans TV (Accueil, Films, Séries).
  static const double tvRailGap = 26;

  /// TV-07 : affiches de 220 px, au moins 28 px entre elles (sept par
  /// ligne sur 1728 px), 36 px entre les lignes.
  static const double tvPosterGridMinGap = 28;
  static const double tvPosterGridRowGap = 36;

  /// TV-07 : chips à 36 px sous la barre, rangées 26 px plus bas.
  static const double tvChipsTop = 36;
  static const double tvChipsBottom = 26;

  /// Films TV : 40 px entre les chips et les filtres Genre et Année ; les
  /// chips sont rognés 16 px après leur zone (focus agrandi), jamais sous
  /// les filtres.
  static const double tvChipsFiltersGap = 40;
  static const double tvChipsClipOutset = 16;

  /// Titre d'écran TV (TV-03, TV-14) : 48 px sur 56 ; 44 px sous le titre.
  static const double tvScreenTitleFontSize = 48;
  static const double tvScreenTitleLineHeight = 56 / 48;
  static const double tvScreenTitleGap = 44;

  /// Deux volets (TV-03, TV-14) : 64 px entre eux.
  static const double tvPaneGap = 64;

  /// TV-14 : volet des catégories de 520 px, lignes de 6 px d'écart,
  /// icônes de 44 px.
  static const double tvSettingsNavWidth = 520;
  static const double tvSettingsNavGap = 6;
  static const double tvSettingsDetailGap = 28;

  /// TV-03 : panneau de détail de 760 px, 36 px de marge, rayon 28.
  static const double tvSourcePanelWidth = 760;
  static const double tvSourcePanelPadding = 36;
  static const double tvSourcePanelRadius = 28;
  static const double tvSourcePanelGap = 28;
  static const double tvSourceListGap = 18;
  static const double tvSourcePanelTextGap = 10;
  static const double tvScreenTitleBackGap = 24;

  /// Direct TV, niveau 1 (écart du 13/12/2026) : deux colonnes de
  /// catégories, 32 px entre elles, 12 px entre les lignes.
  static const double tvCategoryColumnGap = 32;
  static const double tvCategoryRowGap = 12;

  /// TV-06 : aperçu de 262 px, image de 466 px, 56 px entre texte et
  /// image ; 26 px entre les blocs ; titre de 58 px sur 64 ; deux heures
  /// et six chaînes à la fois.
  static const double tvGuidePreviewHeight = 262;
  static const double tvGuidePreviewImageWidth = 466;
  static const double tvGuidePreviewImageRadius = 22;
  static const double tvGuidePreviewGap = 56;
  static const double tvGuideBlockGap = 26;
  static const double tvGuideTitleFontSize = 58;
  static const double tvGuideTitleLineHeight = 64 / 58;
  static const double tvGuideTextMaxWidth = 1000;
  static const Duration tvGuideVisibleSpan = Duration(hours: 2);
  static const int tvGuideVisibleRows = 6;

  /// Marge verticale minimale d'une cellule du guide quand les lignes se
  /// partagent la hauteur (TV-06 : lignes de 91 px environ).
  static const double epgCellMinPaddingY = 6;

  /// TV-09 : texte du hero à 150 px du bas, fondu de 360 px ; crédits à
  /// 60 px du bas, 56 px entre eux.
  static const double tvMovieHeroContentBottom = 150;
  static const double tvMovieHeroFadeHeight = 360;
  static const double tvMovieCreditsBottom = 60;
  static const double tvMovieCreditsGap = 56;
  static const double tvMovieCreditsLabelOpacity = 0.6;

  /// TV-10 (épisodes en dessous, écart du 14/12/2026) : texte sur 900 px,
  /// 24 px entre les blocs, 48 px sous Reprendre ; saisons et haut des
  /// épisodes visibles sur les 230 px du bas ; épisodes sur 1 200 px au
  /// plus ; voile de gauche à droite, et qui fonce vers le bas.
  static const double tvSeriesColumnWidth = 900;
  static const double tvSeriesBlockGap = 24;
  static const double tvSeriesHeroBottom = 48;
  static const double tvSeriesEpisodesPeek = 230;
  static const double tvSeriesEpisodeListMaxWidth = 1200;
  static const LinearGradient tvSeriesScrim = LinearGradient(
    colors: [Color(0xF50A0A0C), Color(0xE60A0A0C), Color(0xB30A0A0C)],
    stops: [0, 0.45, 1],
  );
  static const LinearGradient tvSeriesBottomScrim = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x000A0A0C), Color(0xCC0A0A0C)],
    stops: [0.5, 1],
  );

  /// TV-11 : liste des chaînes en verre de 640 px, 28 px de marge, rayon
  /// 32, fond à 82 % ; bandeau à 800 px du bord gauche quand elle est
  /// ouverte.
  static const double tvChannelListWidth = 640;
  static const double tvChannelListPadding = 28;
  static const double tvChannelListRadius = 32;
  static const double tvChannelListGap = 20;
  static const double tvChannelListRowGap = 6;
  static const Color tvChannelListBackground = Color(0xD1141418);
  static const LinearGradient tvChannelListScrim = LinearGradient(
    colors: [Color(0xBF000000), Color(0x33000000), Color(0x00000000)],
    stops: [0, 0.45, 0.7],
  );
  static const double tvChannelListTransportStart = 800;

  /// TV-11 : bandeau minimal après un zapping, 3 s.
  static const Duration tvZapBannerDuration = Duration(seconds: 3);

  /// TV-13 : colonne de 660 px, 80 px avant les résultats ; champ de
  /// 84 px, texte de 36 px ; 36 px entre les sections ; cartes de 440 px.
  static const double tvSearchColumnWidth = 660;
  static const double tvSearchColumnGap = 80;
  static const double tvSearchColumnTop = 20;
  static const double tvSearchBlockGap = 32;
  static const double tvSearchFieldHeight = 84;
  static const double tvSearchFieldPaddingX = 28;
  static const double tvSearchFieldFontSize = 36;
  static const double tvSearchCaretWidth = 3;
  static const double tvSearchCaretHeight = 38;
  static const double tvSearchSectionGap = 36;
  static const double tvSearchSectionTitleGap = 18;
  static const double tvSearchCardWidth = 440;
  static const double tvSearchCardGap = 32;
}
