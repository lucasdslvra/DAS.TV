import 'package:material_ui/material_ui.dart';

import '../../../core/design/layout/v_tv_row_snap.dart';
import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/theme/verre_metrics.dart';

/// En-tête des écrans Films et Séries sur TV (TV-07, TV-08, T10), posé en
/// tête de la grille d'affiches et défilant avec elle :
///
/// - chips des rubriques et des catégories (et filtres Genre, Année des
///   films), à 36 px sous la barre ; le focus y ramène la page en haut ;
/// - rangée « Reprendre » s'il y a des contenus entamés, calée sous la
///   marge de sécurité quand elle prend le focus ;
/// - titre de la rubrique choisie (`tv-title`) et nombre de titres.
///
/// Pas de champ de recherche : le clavier du système couvrirait l'écran ;
/// la Recherche a son clavier à l'écran (TV-13).
class TvLibraryHeader extends StatelessWidget {
  const TvLibraryHeader({
    super.key,
    required this.chips,
    required this.title,
    this.filters = const [],
    this.resumeRail,
    this.count,
  });

  final Widget chips;
  final List<Widget> filters;
  final Widget? resumeRail;

  /// Rubrique ou catégorie choisie (« Ajoutés récemment »).
  final String title;

  /// « 12 800 films », annoncé aux lecteurs d'écran quand il change.
  final String? count;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final margin = verre.space.tv;
    final resumeRail = this.resumeRail;
    final count = this.count;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        VTvRowSnap(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              margin,
              VerreMetrics.tvChipsTop,
              margin,
              0,
            ),
            child: FocusTraversalGroup(
              child: Row(
                children: [
                  Expanded(
                    // Les chips défilent sans être rognés en haut, en bas
                    // ni à gauche (focus agrandi), mais pas sous les
                    // filtres Genre et Année.
                    child: filters.isEmpty
                        ? chips
                        : ClipRect(clipper: const _ClipEnd(), child: chips),
                  ),
                  for (final (index, filter) in filters.indexed) ...[
                    SizedBox(
                      width: index == 0
                          ? VerreMetrics.tvChipsFiltersGap
                          : verre.space.s3,
                    ),
                    filter,
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: VerreMetrics.tvChipsBottom),
        if (resumeRail != null) ...[
          VTvRowSnap(inset: VerreMetrics.tvSafeVertical, child: resumeRail),
          const SizedBox(height: VerreMetrics.tvRailGap),
        ],
        Padding(
          padding: EdgeInsets.symmetric(horizontal: margin),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: verre.text.tvTitle,
                  ),
                ),
              ),
              if (count != null) ...[
                SizedBox(width: verre.space.s4),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    count,
                    style: verre.text.tvCaption.copyWith(
                      color: verre.colors.textTertiary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: VerreMetrics.railPaddingTv.top),
      ],
    );
  }
}

/// Rogne seulement le bord droit, un peu au-delà pour le chip focalisé
/// agrandi : rien ne passe sous les filtres.
class _ClipEnd extends CustomClipper<Rect> {
  const _ClipEnd();

  @override
  Rect getClip(Size size) => Rect.fromLTRB(
    -size.width,
    -size.height,
    size.width + VerreMetrics.tvChipsClipOutset,
    size.height * 2,
  );

  @override
  bool shouldReclip(_ClipEnd oldClipper) => false;
}
