import 'package:material_ui/material_ui.dart';

import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'v_focusable.dart';
import 'v_icon.dart';

/// Carte source (fiche Carte source).
///
/// Seule la carte de choix existe pour l'instant : écran Bienvenue PC
/// (PC-01), un type de source à ajouter. Carte `surface-1` arrondie, icône
/// dans une tuile `surface-2` (`.v-source__icon`), titre et description.
/// Toute la carte est cliquable, avec le focus Verre (agrandissement et
/// ombre) ; elle s'allonge si le texte agrandi l'exige. La ligne de l'écran
/// Sources (nom, chaînes, interrupteur, bouton « Plus ») arrive avec US11.
class VSourceCard extends StatelessWidget {
  const VSourceCard.choice({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.onPressed,
  });

  final VIcons icon;
  final String title;
  final String description;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final radius = BorderRadius.circular(verre.radius.lg);
    const gap = SizedBox(height: VerreMetrics.sourceChoiceGap);

    return VFocusable(
      onPressed: onPressed,
      borderRadius: radius,
      semanticLabel: '$title. $description',
      builder: (context, state) => DecoratedBox(
        decoration: BoxDecoration(color: colors.surface1, borderRadius: radius),
        child: Padding(
          padding: EdgeInsets.all(verre.space.s6),
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: VerreMetrics.sourceIconSize,
                  height: VerreMetrics.sourceIconSize,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.surface2,
                    borderRadius: BorderRadius.circular(verre.radius.md),
                  ),
                  child: VIcon(icon, color: colors.textPrimary),
                ),
                gap,
                Text(
                  title,
                  style: verre.text.headline.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                gap,
                Text(
                  description,
                  style: verre.text.footnote.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
