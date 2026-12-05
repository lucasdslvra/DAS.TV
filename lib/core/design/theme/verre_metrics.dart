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

  // ---- TV (« Adapter aux écrans », fiche Focus TV)
  /// Agrandissement au focus sur TV (`focus-scale` vaut 1.05 ailleurs).
  static const double tvFocusScale = 1.08;

  /// Marge de sécurité haute et basse (les côtés utilisent `space-tv`).
  static const double tvSafeVertical = 54;
}
