import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/widgets/v_toast.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/utils/app_log.dart';
import '../../epg/presentation/default_guide_controller.dart';
import '../../epg/presentation/default_guide_settings.dart';
import 'add_source_controller.dart';
import 'add_source_screen.dart';

/// Guide par défaut (ADR 0026) : un échec ne gêne jamais l'ajout.
Future<void> guardDefaultGuide(Future<void> Function() action) async {
  try {
    await action();
  } on Object catch (error) {
    AppLog.warning('Guide par défaut indisponible', error: error);
  }
}

/// Fin d'un ajout de source : toast qui résume l'import, offre du guide par
/// défaut (une seule fois), puis [onImported].
///
/// Partagé par l'écran d'ajout et l'écran Bienvenue de la TV, où le
/// téléphone peut lancer l'ajout (US09).
void handleAddSourceState(
  BuildContext context,
  WidgetRef ref,
  AddSourceState? previous,
  AddSourceState next,
  VoidCallback onImported,
) {
  final report = next.report;
  if (next.phase != AddSourcePhase.done || report == null) return;
  if (previous?.phase == AddSourcePhase.done) return;
  final l10n = AppLocalizations.of(context);
  showVToast(context, message: importSummary(l10n, next.sourceName!, report));
  final guide = ref.read(defaultGuideControllerProvider.notifier);
  if (ref.read(defaultGuideControllerProvider).shouldOffer) {
    // Proposé une seule fois, avant d'ouvrir la liste des chaînes.
    unawaited(
      guardDefaultGuide(() => offerDefaultGuide(context, ref)).then((_) {
        if (context.mounted) onImported();
      }),
    );
    return;
  }
  // Guide par défaut actif : relu pour les chaînes de la nouvelle source.
  unawaited(guardDefaultGuide(guide.channelsChanged));
  onImported();
}

/// Enveloppe un écran où un ajout peut se terminer sans le formulaire
/// d'ajout (Bienvenue TV, US09) : charge le réglage du guide par défaut et
/// mène la fin de l'ajout ([handleAddSourceState]).
class AddSourceCompletion extends ConsumerStatefulWidget {
  const AddSourceCompletion({
    super.key,
    required this.onImported,
    required this.child,
  });

  final VoidCallback onImported;
  final Widget child;

  @override
  ConsumerState<AddSourceCompletion> createState() =>
      _AddSourceCompletionState();
}

class _AddSourceCompletionState extends ConsumerState<AddSourceCompletion> {
  @override
  void initState() {
    super.initState();
    unawaited(
      guardDefaultGuide(ref.read(defaultGuideControllerProvider.notifier).load),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      addSourceControllerProvider,
      (previous, next) =>
          handleAddSourceState(context, ref, previous, next, widget.onImported),
    );
    return widget.child;
  }
}
