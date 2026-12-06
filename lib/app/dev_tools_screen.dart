import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design/theme/verre_context.dart';
import '../core/design/theme/verre_metrics.dart';
import '../core/design/widgets/v_button.dart';
import '../core/design/widgets/v_icon.dart';
import '../core/design/widgets/v_icon_button.dart';
import '../core/design/widgets/v_mobile_header.dart';
import '../core/l10n/generated/app_localizations.dart';
import '../core/network/network_provider.dart';
import '../features/settings/data/github_release_source.dart';
import '../features/settings/domain/update_checker.dart';
import '../features/settings/presentation/settings_providers.dart';
import '../features/settings/presentation/update_check.dart';
import 'router.dart';

/// Vérification des mises à jour pour l'essai contre une prerelease
/// (US17) : prereleases comprises, comme depuis une version 0.0.0. Toute
/// release publiée est donc proposée.
final prereleaseUpdateCheckerProvider = Provider<UpdateChecker>(
  (ref) => UpdateChecker(
    source: GitHubReleaseSource(
      ref.watch(networkClientProvider),
      includePrereleases: true,
    ),
    store: ref.watch(settingsRepositoryProvider),
    current: const AppVersion(0, 0, 0),
  ),
);

/// Outils de développement (route `/dev`, compilée seulement avec les
/// routes de développement) : galerie des widgets, prototypes et essai de
/// la mise à jour contre une prerelease.
class DevToolsScreen extends ConsumerWidget {
  const DevToolsScreen({super.key});

  Future<void> _tryUpdate(BuildContext context, WidgetRef ref) async {
    UpdateCheckResult result;
    try {
      result = await ref.read(prereleaseUpdateCheckerProvider).checkNow();
    } on Object catch (error) {
      result = UpdateCheckFailed(error);
    }
    logUpdateResult(result);
    if (!context.mounted) return;
    await presentUpdateResult(
      context,
      result,
      openUrl: ref.read(urlOpenerProvider),
      manual: true,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final space = context.verre.space;
    Widget tool(String label, String route) => VButton(
      label: label,
      variant: VButtonVariant.plain,
      block: true,
      onPressed: () => context.push(route),
    );
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            VMobileHeader.navbar(
              title: l10n.devTools,
              leading: VIconButton(
                icon: VIcons.left,
                semanticLabel: l10n.actionBack,
                variant: VIconButtonVariant.solid,
                size: VIconButtonSize.small,
                onPressed: () => context.canPop()
                    ? context.pop()
                    : context.go(AppRoutes.boot),
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(space.s5),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: VerreMetrics.emptyActionsMaxWidth,
                    ),
                    child: FocusTraversalGroup(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          tool(l10n.bootOpenGallery, AppRoutes.gallery),
                          SizedBox(height: space.s3),
                          tool(l10n.bootOpenPlayer, AppRoutes.playerPrototype),
                          SizedBox(height: space.s3),
                          tool(l10n.bootOpenImport, AppRoutes.importPrototype),
                          SizedBox(height: space.s3),
                          VButton(
                            label: l10n.devUpdateTrial,
                            variant: VButtonVariant.plain,
                            block: true,
                            onPressed: () => _tryUpdate(context, ref),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
