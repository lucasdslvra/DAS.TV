import 'package:material_ui/material_ui.dart';

import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'v_icon.dart';

/// Zone sans contenu (fiche État vide) : premier lancement, recherche sans
/// résultat, favoris vides.
///
/// Icône dans une tuile `surface-1`, titre, texte, actions empilées et
/// note. Centré dans la place disponible et défilable : le texte agrandi à
/// 200 % ne déborde pas.
class VEmptyState extends StatelessWidget {
  const VEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.text,
    this.actions = const [],
    this.note,
    this.prominent = false,
  });

  final VIcons icon;
  final String title;
  final String? text;

  /// Boutons, empilés sur toute la largeur de la colonne d'actions.
  final List<Widget> actions;

  /// Note en bas (`.v-note`), par exemple « Cette application ne fournit
  /// aucun contenu. ».
  final String? note;

  /// Écran Bienvenue (PC-01, MO-01) : titre en `title-1`, et colonne de
  /// 560 px au plus.
  final bool prominent;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final text = this.text;
    final note = this.note;
    const gap = SizedBox(height: VerreMetrics.emptyGap);

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(vertical: verre.space.s6),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: prominent
                ? VerreMetrics.emptyMaxWidthWide
                : VerreMetrics.emptyMaxWidth,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: VerreMetrics.emptyIconBox,
                height: VerreMetrics.emptyIconBox,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.surface1,
                  borderRadius: BorderRadius.circular(
                    VerreMetrics.emptyIconRadius,
                  ),
                ),
                child: VIcon(
                  icon,
                  size: VerreMetrics.emptyIconSize,
                  color: colors.textPrimary,
                ),
              ),
              gap,
              Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: (prominent ? verre.text.title1 : verre.text.title2)
                      .copyWith(color: colors.textPrimary),
                ),
              ),
              if (text != null) ...[
                gap,
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: verre.text.body.copyWith(color: colors.textSecondary),
                ),
              ],
              if (actions.isNotEmpty) ...[
                const SizedBox(
                  height: VerreMetrics.emptyGap + VerreMetrics.emptyActionsTop,
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: VerreMetrics.emptyActionsMaxWidth,
                  ),
                  child: FocusTraversalGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (index, action) in actions.indexed) ...[
                          if (index > 0)
                            const SizedBox(
                              height: VerreMetrics.emptyActionsGap,
                            ),
                          action,
                        ],
                      ],
                    ),
                  ),
                ),
              ],
              if (note != null) ...[
                gap,
                Text(
                  note,
                  textAlign: TextAlign.center,
                  style: verre.text.footnote.copyWith(
                    color: colors.textTertiary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
