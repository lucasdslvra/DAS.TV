import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/verre_metrics.dart';

/// Jeu d'icônes de la fiche Icônes ; un SVG par valeur dans `assets/icons/`.
enum VIcons {
  play,
  pause,
  search,
  settings,
  heart,

  /// Cœur plein : chaîne favorite (« Retirer des favoris », PC-05).
  heartFill,
  guide,
  home,
  live,
  film,
  series,
  source,
  plus,
  close,
  down,
  up,
  left,
  right,
  cc,
  back10,
  fwd10,
  refresh,
  trash,
  check,
  alert,
  more,
  link,
  file,
  server,
  globe,
  moon,
  storage,
  info,
  speaker,
  expand;

  String get assetPath => 'assets/icons/$name.svg';
}

/// Icône en trait (grille 24, trait 2 px), couleur héritée de l'[IconTheme].
///
/// Décorative par défaut : un bouton à icône seule porte lui-même son
/// libellé (voir `VIconButton`).
class VIcon extends StatelessWidget {
  const VIcon(
    this.icon, {
    super.key,
    this.size = VerreMetrics.iconMd,
    this.color,
    this.semanticLabel,
  });

  /// `.v-icon--sm`.
  static const double sm = VerreMetrics.iconSm;

  /// `.v-icon`.
  static const double md = VerreMetrics.iconMd;

  /// `.v-icon--lg`.
  static const double lg = VerreMetrics.iconLg;

  final VIcons icon;
  final double size;
  final Color? color;

  /// Libellé lu par les lecteurs d'écran ; `null` = icône décorative.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? IconTheme.of(context).color;
    return SvgPicture.asset(
      icon.assetPath,
      width: size,
      height: size,
      colorFilter: color == null
          ? null
          : ColorFilter.mode(color, BlendMode.srcIn),
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }
}
