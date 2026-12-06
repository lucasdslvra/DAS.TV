import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design/theme/verre_context.dart';
import '../core/design/theme/verre_metrics.dart';
import '../core/design/widgets/v_button.dart';
import '../core/design/widgets/v_icon.dart';
import '../core/design/widgets/v_icon_button.dart';
import '../core/design/widgets/v_mobile_header.dart';
import '../core/l10n/generated/app_localizations.dart';
import 'router.dart';

/// Outils de développement (route `/dev`, compilée seulement avec les
/// routes de développement) : galerie des widgets et prototypes.
class DevToolsScreen extends StatelessWidget {
  const DevToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
