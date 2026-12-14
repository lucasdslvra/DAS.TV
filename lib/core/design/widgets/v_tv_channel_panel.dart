import 'package:material_ui/material_ui.dart';

import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'src/v_glass.dart';

/// Liste des chaînes en surimpression du lecteur direct TV (TV-11) : verre
/// sombre de 640 px, titre, légende à droite, liste, aide en bas.
///
/// Toujours posé sur l'image, en thème sombre. L'écran le place (marges de
/// sécurité TV) et fournit la liste, en général des `VChannelRow` en
/// carte.
class VTvChannelPanel extends StatelessWidget {
  const VTvChannelPanel({
    super.key,
    required this.title,
    required this.child,
    this.caption,
    this.hint,
  });

  /// « Chaînes ».
  final String title;

  /// À droite du titre : nombre de chaînes, liste en cours.
  final String? caption;

  /// Aide en bas : « OK : regarder · → : fermer la liste ».
  final String? hint;

  /// La liste, qui prend la hauteur restante.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final secondary = colors.onMedia.withValues(
      alpha: VerreMetrics.onMediaSecondaryOpacity,
    );
    final small = verre.text.tvCaption.copyWith(color: secondary);
    return SizedBox(
      width: VerreMetrics.tvChannelListWidth,
      child: VGlass(
        borderRadius: BorderRadius.circular(VerreMetrics.tvChannelListRadius),
        blur: verre.effects.blurBar,
        color: VerreMetrics.tvChannelListBackground,
        child: Padding(
          padding: const EdgeInsets.all(VerreMetrics.tvChannelListPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: verre.text.tvTitle.copyWith(
                          color: colors.onMedia,
                        ),
                      ),
                    ),
                  ),
                  if (caption case final caption?) Text(caption, style: small),
                ],
              ),
              const SizedBox(height: VerreMetrics.tvChannelListGap),
              Expanded(child: FocusTraversalGroup(child: child)),
              if (hint case final hint?) ...[
                const SizedBox(height: VerreMetrics.tvChannelListGap),
                Text(hint, style: small),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
