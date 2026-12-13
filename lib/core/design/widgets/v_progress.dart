import 'package:material_ui/material_ui.dart';

import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';

/// Hauteurs de la fiche Progression.
enum VProgressSize {
  /// 3 px : listes.
  small,

  /// 4 px (`--md`) : cartes.
  medium,

  /// 5 px (`--lg`) : lecteur, import.
  large,
}

/// Couleurs de la fiche Progression.
enum VProgressTone {
  /// `progress-fill` sur `progress-track`.
  neutral,

  /// Remplissage `accent` : import et téléchargement.
  accent,

  /// Sur image : `on-media` sur `media-track`.
  media,
}

/// Barre de progression (fiche Progression) : programme en cours, reprise,
/// import d'une playlist.
///
/// Sur TV (`.v-tv .v-progress`) : 5 px, quelle que soit la taille.
class VProgress extends StatelessWidget {
  const VProgress({
    super.key,
    required this.value,
    this.size = VProgressSize.small,
    this.tone = VProgressTone.neutral,
    this.semanticLabel,
  });

  /// Avancement, de 0 à 1.
  final double value;
  final VProgressSize size;
  final VProgressTone tone;

  /// Ce qui progresse, pour les lecteurs d'écran (« Import de la playlist »).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final height = FormFactor.of(context) == FormFactor.tv
        ? VerreMetrics.progressHeightTv
        : switch (size) {
            VProgressSize.small => VerreMetrics.progressHeight,
            VProgressSize.medium => VerreMetrics.progressHeightMd,
            VProgressSize.large => VerreMetrics.progressHeightLg,
          };
    final (track, fill) = switch (tone) {
      VProgressTone.neutral => (colors.progressTrack, colors.progressFill),
      VProgressTone.accent => (colors.progressTrack, colors.accent),
      VProgressTone.media => (colors.mediaTrack, colors.onMedia),
    };
    final clamped = value.clamp(0.0, 1.0);
    final radius = BorderRadius.circular(verre.radius.full);
    return Semantics(
      label: semanticLabel,
      value: '${(clamped * 100).round()} %',
      child: ClipRRect(
        borderRadius: radius,
        child: SizedBox(
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(color: track),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(
                widthFactor: clamped,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: fill, borderRadius: radius),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
