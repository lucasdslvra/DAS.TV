import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/widgets/v_button.dart';
import '../../../core/design/widgets/v_dialog.dart';
import '../../../core/design/widgets/v_toast.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/utils/app_log.dart';
import '../domain/update_checker.dart';
import 'settings_providers.dart';

/// Montre le résultat d'une vérification des mises à jour (US17).
///
/// Une version plus récente ouvre un dialogue (feuille sur mobile) qui
/// propose la page de la release dans le navigateur. Les autres résultats ne
/// s'affichent que si l'utilisateur a lancé la vérification ([manual],
/// Réglages) : au démarrage, rien ne s'affiche hors ligne ou en cas
/// d'erreur.
Future<void> presentUpdateResult(
  BuildContext context,
  UpdateCheckResult result, {
  required UrlOpener openUrl,
  required bool manual,
}) async {
  final l10n = AppLocalizations.of(context);
  switch (result) {
    case UpdateAvailable(:final release, :final current):
      final open = await showVDialog<bool>(
        context,
        title: l10n.updateAvailableTitle,
        text: l10n.updateAvailableText(
          release.version.toString(),
          current.toString(),
        ),
        actions: [
          VDialogAction(
            label: l10n.updateOpenRelease,
            value: true,
            variant: VButtonVariant.primary,
          ),
          VDialogAction(label: l10n.updateLater, value: false, autofocus: true),
        ],
      );
      if (open != true || !context.mounted) return;
      var opened = false;
      try {
        opened = await openUrl(release.pageUrl);
      } on Object catch (error) {
        AppLog.warning('Navigateur indisponible', error: error);
      }
      if (!opened && context.mounted) {
        showVToast(
          context,
          message: l10n.updateOpenFailed,
          tone: VToastTone.error,
        );
      }
    case UpToDate(:final current) when manual:
      showVToast(context, message: l10n.updateUpToDate(current.toString()));
    case UpdateCheckFailed() when manual:
      showVToast(
        context,
        message: l10n.updateCheckFailed,
        tone: VToastTone.error,
      );
    case UpToDate() || UpdateCheckFailed() || UpdateCheckSkipped():
      break;
  }
}

/// Journalise un échec de vérification, sans URL complète (ADR 0002).
void logUpdateResult(UpdateCheckResult result) {
  if (result case UpdateCheckFailed(:final error)) {
    AppLog.warning('Vérification des mises à jour : échec', error: error);
  }
}

/// Vérifie au démarrage, une fois la première image affichée et au plus
/// une fois par jour, si une nouvelle version est publiée (US17).
/// L'interface n'attend pas ; hors ligne ou en cas d'erreur, rien ne
/// s'affiche.
///
/// Le dialogue s'ouvre dans [dialogContext] (la route du haut du
/// navigateur racine), et attend que [canPresent] le permette (pas sur le lecteur
/// plein écran) : [changes] signale chaque changement d'écran.
class StartupUpdateCheck extends ConsumerStatefulWidget {
  const StartupUpdateCheck({
    super.key,
    required this.dialogContext,
    required this.canPresent,
    required this.changes,
    required this.child,
  });

  final BuildContext? Function() dialogContext;
  final bool Function() canPresent;
  final Listenable changes;
  final Widget child;

  @override
  ConsumerState<StartupUpdateCheck> createState() => _StartupUpdateCheckState();
}

class _StartupUpdateCheckState extends ConsumerState<StartupUpdateCheck> {
  UpdateAvailable? _pending;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    widget.changes.removeListener(_onChange);
    super.dispose();
  }

  /// Écran changé (ou résultat arrivé) : essai une fois la frame suivante
  /// construite. Le routeur peut avoir changé d'adresse sans que le
  /// navigateur ait encore remplacé ses pages ; un dialogue ouvert avant
  /// partirait avec elles.
  void _onChange() {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _presentWhenPossible())
      ..ensureVisualUpdate();
  }

  Future<void> _start() async {
    if (!mounted) return;
    UpdateCheckResult result;
    try {
      result = await ref.read(updateCheckerProvider).checkAtStartup();
    } on Object catch (error) {
      result = UpdateCheckFailed(error);
    }
    logUpdateResult(result);
    if (!mounted || result is! UpdateAvailable) return;
    _pending = result;
    widget.changes.addListener(_onChange);
    _onChange();
  }

  void _presentWhenPossible() {
    final pending = _pending;
    if (pending == null || !mounted || !widget.canPresent()) return;
    final context = widget.dialogContext();
    if (context == null || !context.mounted) return;
    _pending = null;
    widget.changes.removeListener(_onChange);
    presentUpdateResult(
      context,
      pending,
      openUrl: ref.read(urlOpenerProvider),
      manual: false,
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
