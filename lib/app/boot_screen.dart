import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design/theme/verre_context.dart';
import '../core/design/widgets/v_button.dart';
import '../core/design/widgets/v_icon.dart';
import '../core/l10n/generated/app_localizations.dart';
import '../features/sources/presentation/sources_providers.dart';
import 'router.dart';

/// Écran provisoire, remplacé par l'écran Bienvenue (US13). Depuis US01 :
/// « Ajouter une source », et « Voir les chaînes » dès qu'une source existe.
///
/// Au démarrage ([openHome]), ouvre l'Accueil dès qu'une source existe
/// (US14). Sans [openHome] (route `/dev`), reste affiché : c'est l'accès aux
/// outils de développement.
class BootScreen extends ConsumerWidget {
  const BootScreen({super.key, required this.openHome});

  final bool openHome;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final space = context.verre.space;
    final sources = ref.watch(hasSourcesProvider);
    final hasSources = sources.value ?? false;
    if (openHome) {
      if (hasSources) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) context.go(AppRoutes.home);
        });
      }
      // Rien tant que la base n'a pas répondu, ni avant d'ouvrir l'Accueil.
      if ((!sources.hasValue && !sources.hasError) || hasSources) {
        return const Scaffold();
      }
    }
    return Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(space.s5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.bootPlaceholder, textAlign: TextAlign.center),
              SizedBox(height: space.s6),
              VButton(
                label: l10n.actionAddSource,
                icon: VIcons.plus,
                onPressed: () => context.push(AppRoutes.addSource),
              ),
              if (hasSources) ...[
                SizedBox(height: space.s3),
                VButton(
                  label: l10n.bootShowChannels,
                  variant: VButtonVariant.plain,
                  onPressed: () => context.go(AppRoutes.live),
                ),
              ],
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
