import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../core/design/gallery/gallery_screen.dart';
import '../features/player/data/media_kit_player_service.dart';
import '../features/player/data/media_kit_video_view.dart';
import '../features/player/presentation/player_prototype_screen.dart';
import '../features/sources/data/import_prototype_runner.dart';
import '../features/sources/presentation/import_prototype_screen.dart';
import 'boot_screen.dart';

abstract final class AppRoutes {
  static const String boot = '/';

  /// Galerie des widgets Verre, développement uniquement.
  static const String gallery = '/dev/gallery';

  /// Prototype de lecture (T03), développement uniquement.
  static const String playerPrototype = '/dev/player';

  /// Prototype d'import de 10 000 entrées (T07), développement uniquement.
  static const String importPrototype = '/dev/import';
}

/// Routes de développement compilées : toujours en debug, et dans un build
/// profile ou release seulement avec `--dart-define=DASTV_DEV_ROUTES=true`
/// (IPA de test iOS, vérifications à la main). Sinon la constante est fausse
/// et les écrans de développement ne sont pas compilés.
const bool devRoutesEnabled =
    kDebugMode || bool.fromEnvironment('DASTV_DEV_ROUTES');

/// Routeur de l'application.
GoRouter buildRouter({bool enableDevRoutes = true}) {
  final devRoutes = devRoutesEnabled && enableDevRoutes;
  return GoRouter(
    initialLocation: AppRoutes.boot,
    routes: [
      GoRoute(
        path: AppRoutes.boot,
        builder: (context, state) => const BootScreen(),
      ),
      if (devRoutes) ...[
        GoRoute(
          path: AppRoutes.gallery,
          builder: (context, state) => const GalleryScreen(),
        ),
        GoRoute(
          path: AppRoutes.playerPrototype,
          builder: (context, state) => PlayerPrototypeScreen(
            createService: createMediaKitPlayerService,
            buildVideoView: (context, service) =>
                MediaKitVideoView(service: service),
          ),
        ),
        GoRoute(
          path: AppRoutes.importPrototype,
          builder: (context, state) =>
              const ImportPrototypeScreen(runImport: runImportPrototype),
        ),
      ],
    ],
  );
}
