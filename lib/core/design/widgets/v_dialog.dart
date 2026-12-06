import 'package:material_ui/material_ui.dart';

import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import 'src/v_glass.dart';
import 'v_button.dart';

/// Bouton d'un [VDialog] : renvoie [value] en fermant le dialogue.
final class VDialogAction<T> {
  const VDialogAction({
    required this.label,
    required this.value,
    this.variant = VButtonVariant.plain,
    this.autofocus = false,
  });

  final String label;
  final T value;

  /// `primary` (action principale), `danger` (supprimer une source) ou
  /// `plain`.
  final VButtonVariant variant;

  /// Focus à l'ouverture : de préférence l'action sans risque (Annuler).
  final bool autofocus;
}

/// Dialogue centré (PC, TV) ou feuille ancrée en bas (mobile), pour une
/// décision courte (fiche Dialogue et feuille) : confirmation de suppression
/// d'une source (US11), reprise de lecture (US8).
///
/// Verre `glass-strong`, titre, texte, puis les actions en pleine largeur,
/// la principale en haut. [VDialog] dessine le panneau ; [showVDialog]
/// l'ouvre sur un fond assombri et rend la valeur choisie.
class VDialog extends StatelessWidget {
  const VDialog({
    super.key,
    required this.title,
    required this.actions,
    this.text,
    this.sheet = false,
    this.onSelected,
  });

  final String title;
  final String? text;
  final List<VDialogAction<Object?>> actions;

  /// Feuille ancrée en bas, avec poignée (mobile).
  final bool sheet;

  /// Action choisie ; par défaut, ferme la route avec sa valeur.
  final ValueChanged<Object?>? onSelected;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final borderRadius = sheet
        ? const BorderRadius.vertical(
            top: Radius.circular(VerreMetrics.sheetRadius),
          )
        : BorderRadius.circular(verre.radius.xl);
    final gap = sheet ? VerreMetrics.sheetGap : VerreMetrics.dialogGap;
    final select =
        onSelected ?? (Object? value) => Navigator.of(context).pop(value);

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (sheet) ...[
          Center(
            child: Opacity(
              opacity: VerreMetrics.sheetGrabberOpacity,
              child: Container(
                width: VerreMetrics.sheetGrabberSize.width,
                height: VerreMetrics.sheetGrabberSize.height,
                decoration: BoxDecoration(
                  color: colors.textTertiary,
                  borderRadius: BorderRadius.circular(verre.radius.full),
                ),
              ),
            ),
          ),
          SizedBox(height: gap),
        ],
        Semantics(
          header: true,
          child: Text(
            title,
            style: verre.text.title2.copyWith(
              fontSize: VerreMetrics.dialogTitleFontSize,
              height: VerreMetrics.dialogTitleLineHeight,
              fontWeight: VerreMetrics.dialogTitleWeight,
              letterSpacing:
                  VerreMetrics.dialogTitleFontSize *
                  VerreMetrics.dialogTitleLetterSpacingEm,
              color: colors.textPrimary,
            ),
          ),
        ),
        if (text != null) ...[
          SizedBox(height: gap),
          Text(
            text!,
            style: verre.text.callout.copyWith(
              fontSize: VerreMetrics.dialogTextFontSize,
              height: VerreMetrics.dialogTextLineHeight,
              fontWeight: FontWeight.normal,
              color: colors.textSecondary,
            ),
          ),
        ],
        SizedBox(height: gap),
        for (final (index, action) in actions.indexed) ...[
          if (index > 0) const SizedBox(height: VerreMetrics.dialogActionsGap),
          VButton(
            label: action.label,
            variant: action.variant,
            block: true,
            autofocus: action.autofocus,
            onPressed: () => select(action.value),
          ),
        ],
      ],
    );

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: FocusTraversalGroup(
        child: VGlass(
          borderRadius: borderRadius,
          blur: verre.effects.blurBar,
          color: colors.glassStrong,
          shadows: sheet ? const [] : verre.shadows.float,
          child: Padding(
            padding: sheet
                ? VerreMetrics.sheetPadding.add(
                    EdgeInsets.only(
                      bottom: MediaQuery.paddingOf(context).bottom,
                    ),
                  )
                : const EdgeInsets.all(VerreMetrics.dialogPadding),
            child: content,
          ),
        ),
      ),
    );
  }
}

/// Ouvre un [VDialog] : centré sur PC et TV, en feuille sur mobile. Toucher
/// le fond ou Échap ferme sans choix (`null`).
Future<T?> showVDialog<T>(
  BuildContext context, {
  required String title,
  String? text,
  required List<VDialogAction<T>> actions,
}) {
  final sheet = FormFactor.of(context) == FormFactor.mobile;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: VerreMetrics.dialogBackdrop,
    transitionDuration: context.verre.effects.durationFocus,
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      final dialog = VDialog(
        title: title,
        text: text,
        actions: actions,
        sheet: sheet,
      );
      if (sheet) {
        // Texte agrandi : la feuille défile plutôt que de déborder.
        return Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight:
                  MediaQuery.sizeOf(dialogContext).height -
                  MediaQuery.paddingOf(dialogContext).top,
            ),
            child: SingleChildScrollView(child: dialog),
          ),
        );
      }
      return SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(VerreMetrics.dialogMargin),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: VerreMetrics.dialogMaxWidth,
              ),
              child: SingleChildScrollView(child: dialog),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        ),
  );
}
