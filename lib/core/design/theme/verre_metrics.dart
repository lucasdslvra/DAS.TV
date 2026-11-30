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

  // ---- TV (« Adapter aux écrans », fiche Focus TV)
  /// Agrandissement au focus sur TV (`focus-scale` vaut 1.05 ailleurs).
  static const double tvFocusScale = 1.08;

  /// Marge de sécurité haute et basse (les côtés utilisent `space-tv`).
  static const double tvSafeVertical = 54;
}
