import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'src/v_glass.dart';
import 'v_icon.dart';

/// Variantes de la fiche Toast.
enum VToastTone {
  /// Coche `success` : import terminé.
  success,

  /// Alerte `danger` : échec.
  error,
}

/// Message bref, non bloquant, en pilule de verre (fiche Toast).
///
/// Pour l'afficher en bas d'écran pendant 4 s : [showVToast]. Sur TV
/// (`.v-tv .v-toast`) : texte de 24 px, pastille de 44 px, au-dessus de la
/// marge de sécurité basse.
class VToast extends StatelessWidget {
  const VToast({
    super.key,
    required this.message,
    this.tone = VToastTone.success,
  });

  final String message;
  final VToastTone tone;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final tv = FormFactor.of(context) == FormFactor.tv;
    final (icon, iconColor) = switch (tone) {
      VToastTone.success => (VIcons.check, colors.success),
      VToastTone.error => (VIcons.alert, colors.danger),
    };
    return Semantics(
      liveRegion: true,
      container: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: VerreMetrics.toastMaxWidth),
        child: VGlass(
          borderRadius: BorderRadius.circular(verre.radius.full),
          blur: verre.effects.blurBar,
          color: colors.glassStrong,
          shadows: verre.shadows.float,
          child: Padding(
            padding: tv
                ? VerreMetrics.toastPaddingTv
                : VerreMetrics.toastPadding,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.surface2,
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox.square(
                    dimension: tv
                        ? VerreMetrics.toastIconSizeTv
                        : VerreMetrics.toastIconSize,
                    child: Center(
                      child: VIcon(icon, size: VIcon.sm, color: iconColor),
                    ),
                  ),
                ),
                SizedBox(
                  width: tv ? VerreMetrics.toastGapTv : VerreMetrics.toastGap,
                ),
                Flexible(
                  // Style complet, sans héritage : le toast vit dans
                  // l'overlay racine, hors de tout DefaultTextStyle.
                  child: Text(
                    message,
                    style: verre.text.callout.copyWith(
                      fontSize: tv ? VerreMetrics.toastFontSizeTv : null,
                      color: colors.textPrimary,
                      decoration: TextDecoration.none,
                      inherit: false,
                    ),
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

/// Durée d'affichage d'un toast sans action (fiche Toast).
const Duration vToastDuration = Duration(seconds: 4);

OverlayEntry? _currentToast;
Timer? _currentTimer;

/// Affiche [message] en bas de l'écran pendant [duration], au-dessus de
/// toutes les routes (il survit à une navigation). Un nouveau toast remplace
/// le précédent.
void showVToast(
  BuildContext context, {
  required String message,
  VToastTone tone = VToastTone.success,
  Duration duration = vToastDuration,
}) {
  hideVToast();
  final overlay = Overlay.of(context, rootOverlay: true);
  final entry = OverlayEntry(
    builder: (context) {
      final verre = context.verre;
      final bottom =
          MediaQuery.paddingOf(context).bottom +
          switch (FormFactor.of(context)) {
            FormFactor.mobile => VerreMetrics.toastBottomMobile,
            FormFactor.desktop => VerreMetrics.toastBottomDesktop,
            FormFactor.tv => VerreMetrics.tvSafeVertical,
          };
      return Positioned(
        left: verre.space.s5,
        right: verre.space.s5,
        bottom: bottom,
        child: Center(
          child: VToast(message: message, tone: tone),
        ),
      );
    },
  );
  overlay.insert(entry);
  _currentToast = entry;
  _currentTimer = Timer(duration, hideVToast);
}

/// Retire le toast affiché, s'il y en a un.
void hideVToast() {
  _currentTimer?.cancel();
  _currentTimer = null;
  _currentToast?.remove();
  _currentToast = null;
}
