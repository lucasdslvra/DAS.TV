import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/verre_context.dart';

/// Surface logique de 1920 × 1080 mise à l'échelle de l'écran (T09,
/// ADR 0030).
///
/// Les maquettes TV et le bloc `.v-tv` de `bundle.css` donnent leurs tailles
/// en pixels d'un écran 1920 × 1080. Android annonce une TV 1080p à
/// 960 × 540 dp (densité 2) et une TV 4K à 960 × 540 ou 1920 × 1080 dp selon
/// le modèle : la surface fixe garde les tailles des maquettes partout.
/// Un écran d'un autre rapport garde des bandes `bg` sur les côtés.
class VTvViewport extends StatelessWidget {
  const VTvViewport({super.key, required this.child});

  /// Taille logique de la surface TV.
  static const Size canvas = Size(1920, 1080);

  final Widget child;

  /// Échelle de la surface dans un espace de [available].
  static double scaleFor(Size available) => math.min(
    available.width / canvas.width,
    available.height / canvas.height,
  );

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return ColoredBox(
      color: context.verre.colors.bg,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = scaleFor(constraints.biggest);
          if (!scale.isFinite || scale <= 0) return const SizedBox.shrink();
          return Center(
            child: SizedBox(
              width: canvas.width * scale,
              height: canvas.height * scale,
              child: FittedBox(
                child: SizedBox.fromSize(
                  size: canvas,
                  child: MediaQuery(
                    // Les marges de sécurité de la charte (96 × 54 px)
                    // remplacent celles du système.
                    data: media.copyWith(
                      size: canvas,
                      devicePixelRatio: media.devicePixelRatio * scale,
                      padding: EdgeInsets.zero,
                      viewPadding: EdgeInsets.zero,
                      viewInsets: EdgeInsets.zero,
                    ),
                    child: child,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
