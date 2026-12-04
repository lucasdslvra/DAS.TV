import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design/theme/verre_context.dart';
import '../core/design/widgets/v_button.dart';
import '../core/l10n/generated/app_localizations.dart';
import 'router.dart';

/// Écran provisoire, remplacé par l'accueil (US14).
class BootScreen extends StatelessWidget {
  const BootScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final space = context.verre.space;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(space.s5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.bootPlaceholder, textAlign: TextAlign.center),
              if (devRoutesEnabled) ...[
                SizedBox(height: space.s6),
                VButton(
                  label: l10n.bootOpenGallery,
                  variant: VButtonVariant.plain,
                  size: VButtonSize.small,
                  onPressed: () => context.push(AppRoutes.gallery),
                ),
                SizedBox(height: space.s3),
                VButton(
                  label: l10n.bootOpenPlayer,
                  variant: VButtonVariant.plain,
                  size: VButtonSize.small,
                  onPressed: () => context.push(AppRoutes.playerPrototype),
                ),
                SizedBox(height: space.s3),
                VButton(
                  label: l10n.bootOpenImport,
                  variant: VButtonVariant.plain,
                  size: VButtonSize.small,
                  onPressed: () => context.push(AppRoutes.importPrototype),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
