import 'package:material_ui/material_ui.dart';

import '../../../core/design/widgets/v_button.dart';
import '../../../core/design/widgets/v_dialog.dart';
import '../../../core/design/widgets/v_progress.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/playback_progress.dart';
import 'resume_labels.dart';

/// Choix devant un contenu entamé (US08).
enum ResumeChoice {
  /// « Reprendre à 42:10 ».
  resume,

  /// « Depuis le début ».
  fromStart,
}

/// Position de départ d'un [choice] : celle enregistrée pour reprendre,
/// `null` (le début) sinon.
Duration? startOf(ResumeChoice choice, PlaybackPosition progress) =>
    choice == ResumeChoice.resume ? progress.position : null;

/// « Reprendre la lecture ? » (MO-09) : dialogue sur PC et TV, feuille sur
/// mobile. Rend le choix, ou `null` si l'utilisateur ferme sans choisir.
Future<ResumeChoice?> showResumePrompt(
  BuildContext context,
  PlaybackPosition progress,
) {
  final l10n = AppLocalizations.of(context);
  final fraction = progress.fraction;
  return showVDialog<ResumeChoice>(
    context,
    title: l10n.resumePromptTitle,
    text: resumePromptText(l10n, progress),
    content: fraction == null
        ? null
        : (context) => VProgress(
            value: fraction,
            size: VProgressSize.medium,
            semanticLabel: resumeProgressLabel(l10n, progress),
          ),
    actions: [
      VDialogAction(
        label: resumeAtLabel(l10n, progress),
        value: ResumeChoice.resume,
        variant: VButtonVariant.primary,
        autofocus: true,
      ),
      VDialogAction(label: l10n.resumeFromStart, value: ResumeChoice.fromStart),
    ],
  );
}
