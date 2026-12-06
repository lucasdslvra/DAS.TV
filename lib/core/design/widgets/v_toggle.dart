import 'package:material_ui/material_ui.dart';

import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'v_focusable.dart';

/// Interrupteur on/off (fiche Interrupteur) : activation d'une source,
/// réglages. Effet immédiat, sans bouton Enregistrer.
///
/// Piste `surface-2`, `accent` une fois activé ; curseur blanc qui glisse.
/// [semanticLabel] est obligatoire : l'interrupteur n'a pas de texte visible
/// (« Source Maison active »). Focus Verre (agrandissement et ombre), Entrée
/// et Espace basculent.
class VToggle extends StatelessWidget {
  const VToggle({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
  });

  final bool value;

  /// `null` : désactivé.
  final ValueChanged<bool>? onChanged;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final radius = BorderRadius.circular(verre.radius.full);
    final onChanged = this.onChanged;
    final direction = Directionality.of(context);

    // VFocusable fusionne sa sémantique (libellé, tap) avec l'état coché.
    return VFocusable(
      onPressed: onChanged == null ? null : () => onChanged(!value),
      borderRadius: radius,
      isButton: false,
      semanticLabel: semanticLabel,
      builder: (context, state) => Semantics(
        toggled: value,
        child: Opacity(
          opacity: onChanged == null ? VerreMetrics.disabledOpacity : 1,
          child: AnimatedContainer(
            duration: verre.effects.durationFocus,
            width: VerreMetrics.toggleWidth,
            height: VerreMetrics.toggleHeight,
            padding: const EdgeInsets.all(VerreMetrics.toggleInset),
            decoration: BoxDecoration(
              color: value ? colors.accent : colors.surface2,
              borderRadius: radius,
            ),
            child: AnimatedAlign(
              duration: verre.effects.durationFocus,
              curve: Curves.easeOut,
              alignment:
                  (value
                          ? AlignmentDirectional.centerEnd
                          : AlignmentDirectional.centerStart)
                      .resolve(direction),
              child: Container(
                width: VerreMetrics.toggleThumbSize,
                height: VerreMetrics.toggleThumbSize,
                decoration: BoxDecoration(
                  // Curseur blanc dans les deux thèmes (`#ffffff`).
                  color: colors.onMedia,
                  shape: BoxShape.circle,
                  boxShadow: VerreMetrics.toggleThumbShadow,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
