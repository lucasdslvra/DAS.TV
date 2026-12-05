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

  // ---- TV (« Adapter aux écrans », fiche Focus TV)
  /// Agrandissement au focus sur TV (`focus-scale` vaut 1.05 ailleurs).
  static const double tvFocusScale = 1.08;

  /// Marge de sécurité haute et basse (les côtés utilisent `space-tv`).
  static const double tvSafeVertical = 54;
}
