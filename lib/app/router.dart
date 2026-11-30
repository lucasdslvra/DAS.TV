import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../core/design/gallery/gallery_screen.dart';
import 'boot_screen.dart';

abstract final class AppRoutes {
  static const String boot = '/';

  /// Galerie des widgets Verre, debug uniquement.
  static const String gallery = '/dev/gallery';
}

/// Routeur de l'application.
///
/// Les routes de développement n'existent qu'en debug : en release,
/// `kDebugMode` est une constante fausse et la galerie n'est pas compilée.
GoRouter buildRouter({bool enableDevRoutes = true}) {
  final devRoutes = kDebugMode && enableDevRoutes;
  return GoRouter(
    initialLocation: AppRoutes.boot,
    routes: [
      GoRoute(
        path: AppRoutes.boot,
        builder: (context, state) => const BootScreen(),
      ),
      if (devRoutes)
        GoRoute(
          path: AppRoutes.gallery,
          builder: (context, state) => const GalleryScreen(),
        ),
    ],
  );
}
