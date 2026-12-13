// GÉNÉRÉ par tool/gen_tokens.dart depuis docs/design/tokens.json.
// Ne pas modifier à la main : modifier tokens.json puis relancer
// `dart run tool/gen_tokens.dart`.

import 'dart:ui' show Color, FontWeight, Offset;

import 'package:flutter/painting.dart' show BoxShadow, TextStyle;

/// Couleurs, une instance par thème.
class VerreColors {
  const VerreColors({
    required this.bg,
    required this.surface1,
    required this.surface2,
    required this.glass,
    required this.glassStrong,
    required this.glassBorder,
    required this.separator,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.inverseBg,
    required this.inverseText,
    required this.onMedia,
    required this.scrim,
    required this.accent,
    required this.live,
    required this.success,
    required this.warning,
    required this.danger,
    required this.progressTrack,
    required this.progressFill,
    required this.mediaTrack,
  });

  /// Fond de toutes les pages (PC, mobile, TV). Le thème sombre est le thème par défaut.
  final Color bg;

  /// Cartes, tuiles de chaînes, champs, chips non sélectionnés, groupes de réglages.
  final Color surface1;

  /// Survol et pression d'un élément posé sur surface-1, piste des interrupteurs éteints.
  final Color surface2;

  /// Panneaux en verre dépoli : barre de navigation, barre d'onglets, commandes du lecteur. Toujours avec blur-glass.
  final Color glass;

  /// Verre plus opaque pour les feuilles modales et les panneaux posés sur une vidéo très claire.
  final Color glassStrong;

  /// Liseré 1 px autour de tout panneau en verre.
  final Color glassBorder;

  /// Filets entre lignes de liste et dans la grille du guide.
  final Color separator;

  /// Titres et texte courant sur bg et surface-1.
  final Color textPrimary;

  /// Méta-données : nom de chaîne, horaires, durée. Contraste ≥ 7:1 sur bg.
  final Color textSecondary;

  /// Texte d'aide, placeholders, libellés d'onglets inactifs. Contraste ≥ 4.5:1 sur bg et surface-1.
  final Color textTertiary;

  /// Fond du bouton principal, de l'onglet et du chip sélectionnés.
  final Color inverseBg;

  /// Texte et icônes posés sur inverse-bg.
  final Color inverseText;

  /// Texte et icônes posés sur une image ou une vidéo, dans les deux thèmes (toujours avec un voile scrim).
  final Color onMedia;

  /// Voile sombre sous le texte du hero et du lecteur, quel que soit le thème.
  final Color scrim;

  /// Liens, interrupteur activé, champ en saisie, anneau de focus clavier. Jamais en grande surface.
  final Color accent;

  /// Badge EN DIRECT et ligne « maintenant » du guide. Texte blanc dessus : 5.4:1.
  final Color live;

  /// Source à jour, import réussi, épisode vu.
  final Color success;

  /// Abonnement Xtream proche de l'expiration, EPG ancien.
  final Color warning;

  /// Texte d'erreur, action destructive (supprimer une source).
  final Color danger;

  /// Piste des barres de progression sur bg et surface-1.
  final Color progressTrack;

  /// Remplissage des barres de progression (programme en cours, reprise).
  final Color progressFill;

  /// Piste des barres de progression posées sur une image ou une vidéo.
  final Color mediaTrack;

  static const VerreColors dark = VerreColors(
    bg: Color(0xFF0A0A0C),
    surface1: Color(0xFF1C1C20),
    surface2: Color(0xFF2A2A30),
    glass: Color(0x9E28282E),
    glassStrong: Color(0xDB1E1E22),
    glassBorder: Color(0x1FFFFFFF),
    separator: Color(0x14FFFFFF),
    textPrimary: Color(0xFFF5F5F7),
    textSecondary: Color(0xFFA1A1A6),
    textTertiary: Color(0xFF8E8E93),
    inverseBg: Color(0xFFF5F5F7),
    inverseText: Color(0xFF0A0A0C),
    onMedia: Color(0xFFFFFFFF),
    scrim: Color(0xE60A0A0C),
    accent: Color(0xFF0A84FF),
    live: Color(0xFFD70015),
    success: Color(0xFF30D158),
    warning: Color(0xFFFFD60A),
    danger: Color(0xFFFF6961),
    progressTrack: Color(0x2EFFFFFF),
    progressFill: Color(0xFFF5F5F7),
    mediaTrack: Color(0x47FFFFFF),
  );

  static const VerreColors light = VerreColors(
    bg: Color(0xFFF5F5F7),
    surface1: Color(0xFFFFFFFF),
    surface2: Color(0xFFE8E8ED),
    glass: Color(0xB8FFFFFF),
    glassStrong: Color(0xE6FAFAFC),
    glassBorder: Color(0x14000000),
    separator: Color(0x1A000000),
    textPrimary: Color(0xFF1D1D1F),
    textSecondary: Color(0xFF515154),
    textTertiary: Color(0xFF6E6E73),
    inverseBg: Color(0xFF1D1D1F),
    inverseText: Color(0xFFFFFFFF),
    onMedia: Color(0xFFFFFFFF),
    scrim: Color(0xE60A0A0C),
    accent: Color(0xFF0066CC),
    live: Color(0xFFD70015),
    success: Color(0xFF248A3D),
    warning: Color(0xFFB25000),
    danger: Color(0xFFD70015),
    progressTrack: Color(0x1F000000),
    progressFill: Color(0xFF1D1D1F),
    mediaTrack: Color(0x47FFFFFF),
  );

  /// Couleurs par nom de token (galerie, tests).
  Map<String, Color> get byName => {
    'bg': bg,
    'surface-1': surface1,
    'surface-2': surface2,
    'glass': glass,
    'glass-strong': glassStrong,
    'glass-border': glassBorder,
    'separator': separator,
    'text-primary': textPrimary,
    'text-secondary': textSecondary,
    'text-tertiary': textTertiary,
    'inverse-bg': inverseBg,
    'inverse-text': inverseText,
    'on-media': onMedia,
    'scrim': scrim,
    'accent': accent,
    'live': live,
    'success': success,
    'warning': warning,
    'danger': danger,
    'progress-track': progressTrack,
    'progress-fill': progressFill,
    'media-track': mediaTrack,
  };

  static VerreColors lerp(VerreColors a, VerreColors b, double t) =>
      VerreColors(
        bg: Color.lerp(a.bg, b.bg, t)!,
        surface1: Color.lerp(a.surface1, b.surface1, t)!,
        surface2: Color.lerp(a.surface2, b.surface2, t)!,
        glass: Color.lerp(a.glass, b.glass, t)!,
        glassStrong: Color.lerp(a.glassStrong, b.glassStrong, t)!,
        glassBorder: Color.lerp(a.glassBorder, b.glassBorder, t)!,
        separator: Color.lerp(a.separator, b.separator, t)!,
        textPrimary: Color.lerp(a.textPrimary, b.textPrimary, t)!,
        textSecondary: Color.lerp(a.textSecondary, b.textSecondary, t)!,
        textTertiary: Color.lerp(a.textTertiary, b.textTertiary, t)!,
        inverseBg: Color.lerp(a.inverseBg, b.inverseBg, t)!,
        inverseText: Color.lerp(a.inverseText, b.inverseText, t)!,
        onMedia: Color.lerp(a.onMedia, b.onMedia, t)!,
        scrim: Color.lerp(a.scrim, b.scrim, t)!,
        accent: Color.lerp(a.accent, b.accent, t)!,
        live: Color.lerp(a.live, b.live, t)!,
        success: Color.lerp(a.success, b.success, t)!,
        warning: Color.lerp(a.warning, b.warning, t)!,
        danger: Color.lerp(a.danger, b.danger, t)!,
        progressTrack: Color.lerp(a.progressTrack, b.progressTrack, t)!,
        progressFill: Color.lerp(a.progressFill, b.progressFill, t)!,
        mediaTrack: Color.lerp(a.mediaTrack, b.mediaTrack, t)!,
      );
}

/// Styles de texte, communs aux deux thèmes (sans couleur).
class VerreTextStyles {
  const VerreTextStyles({
    required this.display,
    required this.title1,
    required this.title2,
    required this.title3,
    required this.headline,
    required this.body,
    required this.callout,
    required this.footnote,
    required this.caption,
    required this.label,
    required this.tab,
    required this.tvDisplay,
    required this.tvTitle,
    required this.tvHeadline,
    required this.tvBody,
    required this.tvCaption,
  });

  /// Famille `sans`, embarquée dans assets/fonts/.
  static const String fontSans = 'Inter';

  /// Titre du hero sur PC (une ou deux lignes max).
  final TextStyle display;

  /// Grand titre d'écran sur mobile, titre de fiche sur PC.
  final TextStyle title1;

  /// Titre d'écran sur PC, titre de feuille modale.
  final TextStyle title2;

  /// Titre de rangée et de section.
  final TextStyle title3;

  /// Titre de programme dans une liste, libellé de bouton.
  final TextStyle headline;

  /// Synopsis, paragraphes.
  final TextStyle body;

  /// Nom de chaîne, onglets de navigation, chips.
  final TextStyle callout;

  /// Méta secondaires, programme suivant.
  final TextStyle footnote;

  /// Horaires sous les barres de progression.
  final TextStyle caption;

  /// Badges, toujours en capitales.
  final TextStyle label;

  /// Libellés de la barre d'onglets mobile.
  final TextStyle tab;

  /// Hero sur TV 1920×1080 (display × 1.5 environ).
  final TextStyle tvDisplay;

  /// Titre de rangée sur TV.
  final TextStyle tvTitle;

  /// Sous-titre et titre de bloc sur TV (`.v-tv-headline`).
  final TextStyle tvHeadline;

  /// Texte courant sur TV : jamais sous 24 px.
  final TextStyle tvBody;

  /// Plus petit texte autorisé sur TV.
  final TextStyle tvCaption;

  static const VerreTextStyles standard = VerreTextStyles(
    display: TextStyle(
      fontFamily: 'Inter',
      fontSize: 60.0,
      height: 1.0333,
      fontWeight: FontWeight.w800,
      letterSpacing: -2.1,
    ),
    title1: TextStyle(
      fontFamily: 'Inter',
      fontSize: 34.0,
      height: 1.1765,
      fontWeight: FontWeight.w800,
      letterSpacing: -1.02,
    ),
    title2: TextStyle(
      fontFamily: 'Inter',
      fontSize: 28.0,
      height: 1.2143,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.7,
    ),
    title3: TextStyle(
      fontFamily: 'Inter',
      fontSize: 22.0,
      height: 1.2727,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.33,
    ),
    headline: TextStyle(
      fontFamily: 'Inter',
      fontSize: 17.0,
      height: 1.2941,
      fontWeight: FontWeight.w600,
    ),
    body: TextStyle(
      fontFamily: 'Inter',
      fontSize: 17.0,
      height: 1.5294,
      fontWeight: FontWeight.w400,
    ),
    callout: TextStyle(
      fontFamily: 'Inter',
      fontSize: 15.0,
      height: 1.3333,
      fontWeight: FontWeight.w500,
    ),
    footnote: TextStyle(
      fontFamily: 'Inter',
      fontSize: 13.0,
      height: 1.3846,
      fontWeight: FontWeight.w400,
    ),
    caption: TextStyle(
      fontFamily: 'Inter',
      fontSize: 12.0,
      height: 1.3333,
      fontWeight: FontWeight.w500,
    ),
    label: TextStyle(
      fontFamily: 'Inter',
      fontSize: 11.0,
      height: 1.2727,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.44,
    ),
    tab: TextStyle(
      fontFamily: 'Inter',
      fontSize: 10.0,
      height: 1.2,
      fontWeight: FontWeight.w600,
    ),
    tvDisplay: TextStyle(
      fontFamily: 'Inter',
      fontSize: 88.0,
      height: 1.0227,
      fontWeight: FontWeight.w800,
      letterSpacing: -3.08,
    ),
    tvTitle: TextStyle(
      fontFamily: 'Inter',
      fontSize: 38.0,
      height: 1.2105,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.76,
    ),
    tvHeadline: TextStyle(
      fontFamily: 'Inter',
      fontSize: 30.0,
      height: 1.2667,
      fontWeight: FontWeight.w600,
    ),
    tvBody: TextStyle(
      fontFamily: 'Inter',
      fontSize: 28.0,
      height: 1.4286,
      fontWeight: FontWeight.w400,
    ),
    tvCaption: TextStyle(
      fontFamily: 'Inter',
      fontSize: 24.0,
      height: 1.25,
      fontWeight: FontWeight.w500,
    ),
  );

  /// Styles par nom de token (galerie, tests).
  Map<String, TextStyle> get byName => {
    'display': display,
    'title-1': title1,
    'title-2': title2,
    'title-3': title3,
    'headline': headline,
    'body': body,
    'callout': callout,
    'footnote': footnote,
    'caption': caption,
    'label': label,
    'tab': tab,
    'tv-display': tvDisplay,
    'tv-title': tvTitle,
    'tv-headline': tvHeadline,
    'tv-body': tvBody,
    'tv-caption': tvCaption,
  };

  static VerreTextStyles lerp(VerreTextStyles a, VerreTextStyles b, double t) =>
      VerreTextStyles(
        display: TextStyle.lerp(a.display, b.display, t)!,
        title1: TextStyle.lerp(a.title1, b.title1, t)!,
        title2: TextStyle.lerp(a.title2, b.title2, t)!,
        title3: TextStyle.lerp(a.title3, b.title3, t)!,
        headline: TextStyle.lerp(a.headline, b.headline, t)!,
        body: TextStyle.lerp(a.body, b.body, t)!,
        callout: TextStyle.lerp(a.callout, b.callout, t)!,
        footnote: TextStyle.lerp(a.footnote, b.footnote, t)!,
        caption: TextStyle.lerp(a.caption, b.caption, t)!,
        label: TextStyle.lerp(a.label, b.label, t)!,
        tab: TextStyle.lerp(a.tab, b.tab, t)!,
        tvDisplay: TextStyle.lerp(a.tvDisplay, b.tvDisplay, t)!,
        tvTitle: TextStyle.lerp(a.tvTitle, b.tvTitle, t)!,
        tvHeadline: TextStyle.lerp(a.tvHeadline, b.tvHeadline, t)!,
        tvBody: TextStyle.lerp(a.tvBody, b.tvBody, t)!,
        tvCaption: TextStyle.lerp(a.tvCaption, b.tvCaption, t)!,
      );
}

/// Espacements (grille de 4 px).
class VerreSpacing {
  const VerreSpacing({
    required this.s1,
    required this.s2,
    required this.s3,
    required this.s4,
    required this.s5,
    required this.s6,
    required this.s8,
    required this.s10,
    required this.s12,
    required this.s16,
    required this.tv,
  });

  /// Écart entre un titre et sa méta très serrée.
  final double s1;

  /// Écart entre chips, entre icône et texte d'un onglet.
  final double s2;

  /// Écart entre boutons, entre affiche et légende.
  final double s3;

  /// Padding des panneaux compacts, écart entre tuiles.
  final double s4;

  /// Marge latérale des écrans mobiles.
  final double s5;

  /// Écart entre cartes 16:9 d'une rangée.
  final double s6;

  /// Écart entre sections sur mobile.
  final double s8;

  /// Écart entre rangées sur PC.
  final double s10;

  /// Marge latérale des écrans PC.
  final double s12;

  /// Grand espacement de hero et d'écran vide.
  final double s16;

  /// Marge de sécurité TV (5 % de 1920 px) sur les quatre bords.
  final double tv;

  static const VerreSpacing standard = VerreSpacing(
    s1: 4.0,
    s2: 8.0,
    s3: 12.0,
    s4: 16.0,
    s5: 20.0,
    s6: 24.0,
    s8: 32.0,
    s10: 40.0,
    s12: 48.0,
    s16: 64.0,
    tv: 96.0,
  );
}

/// Rayons des coins.
class VerreRadii {
  const VerreRadii({
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.full,
  });

  /// Badges (EN DIRECT, 4K).
  final double xs;

  /// Petits logos de chaîne (40 px), vignettes d'épisode.
  final double sm;

  /// Affiches 2:3, logos 52 px, champs de saisie.
  final double md;

  /// Cartes 16:9, tuiles de chaînes, groupes de réglages.
  final double lg;

  /// Panneaux en verre du lecteur, feuilles modales, carte vedette mobile.
  final double xl;

  /// Boutons, chips, barre de navigation, barre d'onglets, boutons icône.
  final double full;

  static const VerreRadii standard = VerreRadii(
    xs: 6.0,
    sm: 10.0,
    md: 14.0,
    lg: 16.0,
    xl: 22.0,
    full: 999.0,
  );
}

/// Ombres, une instance par thème.
class VerreShadows {
  const VerreShadows({required this.focus, required this.float});

  /// Élément focalisé (télécommande, clavier, survol PC), avec focus-scale.
  final List<BoxShadow> focus;

  /// Barre d'onglets flottante, toasts, feuilles modales.
  final List<BoxShadow> float;

  static const VerreShadows dark = VerreShadows(
    focus: <BoxShadow>[
      BoxShadow(
        color: Color(0x8C000000),
        offset: Offset(0.0, 24.0),
        blurRadius: 48.0,
        spreadRadius: 0.0,
      ),
      BoxShadow(
        color: Color(0x2EFFFFFF),
        offset: Offset(0.0, 0.0),
        blurRadius: 0.0,
        spreadRadius: 1.0,
      ),
    ],
    float: <BoxShadow>[
      BoxShadow(
        color: Color(0x80000000),
        offset: Offset(0.0, 10.0),
        blurRadius: 30.0,
        spreadRadius: 0.0,
      ),
    ],
  );

  static const VerreShadows light = VerreShadows(
    focus: <BoxShadow>[
      BoxShadow(
        color: Color(0x2E000000),
        offset: Offset(0.0, 20.0),
        blurRadius: 40.0,
        spreadRadius: 0.0,
      ),
      BoxShadow(
        color: Color(0x0F000000),
        offset: Offset(0.0, 0.0),
        blurRadius: 0.0,
        spreadRadius: 1.0,
      ),
    ],
    float: <BoxShadow>[
      BoxShadow(
        color: Color(0x1F000000),
        offset: Offset(0.0, 10.0),
        blurRadius: 30.0,
        spreadRadius: 0.0,
      ),
    ],
  );

  static VerreShadows lerp(VerreShadows a, VerreShadows b, double t) =>
      VerreShadows(
        focus: BoxShadow.lerpList(a.focus, b.focus, t)!,
        float: BoxShadow.lerpList(a.float, b.float, t)!,
      );
}

/// Flous, agrandissement et durée du focus.
class VerreEffects {
  const VerreEffects({
    required this.blurGlass,
    required this.blurBar,
    required this.focusScale,
    required this.durationFocus,
  });

  /// Flou des panneaux en verre (backdrop-filter).
  final double blurGlass;

  /// Flou des barres posées sur une vidéo (lecteur, barre d'onglets).
  final double blurBar;

  /// Agrandissement d'une carte focalisée (1.08 sur TV).
  final double focusScale;

  /// Durée de l'animation de focus et de survol.
  final Duration durationFocus;

  static const VerreEffects standard = VerreEffects(
    blurGlass: 24.0,
    blurBar: 30.0,
    focusScale: 1.05,
    durationFocus: Duration(milliseconds: 200),
  );
}
