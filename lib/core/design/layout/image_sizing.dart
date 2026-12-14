import 'package:material_ui/material_ui.dart';

/// Largeur de décodage, en pixels physiques, d'une image affichée sur
/// [logicalWidth] px logiques (`ResizeImage`) : une image de 1 000 px
/// ou plus ne pèse en mémoire que ce que l'écran montre (T11, ADR 0034).
int imageCacheWidth(BuildContext context, double logicalWidth) =>
    (logicalWidth * MediaQuery.devicePixelRatioOf(context)).round();

/// Largeur de décodage d'une image qui couvre l'écran (hero, fond des
/// fiches) : le plus grand côté de l'écran, qui suffit aussi en portrait.
/// Une image de fond TMDB d'origine (3840 px, 33 Mo décodée) n'en pèse plus
/// que le quart sur un écran 1080p.
int screenImageCacheWidth(BuildContext context) =>
    imageCacheWidth(context, MediaQuery.sizeOf(context).longestSide);
