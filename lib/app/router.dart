import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../core/design/gallery/gallery_screen.dart';
import '../features/channels/domain/channel.dart';
import '../features/channels/presentation/channels_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/player/data/media_kit_player_service.dart';
import '../features/player/data/media_kit_video_view.dart';
import '../features/player/presentation/live_player_screen.dart';
import '../features/player/presentation/player_prototype_screen.dart';
import '../features/sources/data/import_prototype_runner.dart';
import '../features/sources/presentation/add_source_screen.dart';
import '../features/sources/presentation/import_prototype_screen.dart';
import 'boot_screen.dart';
import 'main_shell.dart';

abstract final class AppRoutes {
  /// Démarrage : l'Accueil s'il existe une source, sinon l'écran provisoire
  /// (remplacé par l'écran Bienvenue, US13).
  static const String boot = '/';

  /// Accueil (US14).
  static const String home = '/home';

  /// Ajout d'une source M3U (US01).
  static const String addSource = '/sources/add';

  /// Écran Direct : chaînes groupées (US01), aperçu PC (US02).
  static const String live = '/live';

  /// Direct ouvert sur l'onglet Favoris (« Tout voir » de l'Accueil, US14).
  static const String liveFavorites = '/live?tab=favorites';

  /// Lecteur direct plein écran (US02), ouvert depuis l'écran Direct.
  static const String livePlayer = '/live/play';

  /// Accès à la galerie et aux prototypes, développement uniquement.
  static const String devTools = '/dev';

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
        builder: (context, state) => const BootScreen(openHome: true),
      ),
      GoRoute(
        path: AppRoutes.addSource,
        builder: (context, state) => AddSourceScreen(
          onImported: () => context.go(AppRoutes.live),
          onClose: () =>
              context.canPop() ? context.pop() : context.go(AppRoutes.boot),
        ),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(
          current: MainSection.fromPath(state.uri.path) ?? MainSection.home,
          child: child,
        ),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            pageBuilder: (context, state) => NoTransitionPage(
              child: HomeScreen(
                topBar: const MainTopBar(current: MainSection.home),
                headerActions: mainActions(context, mobile: true),
                onOpenPlayer: () => context.push<void>(AppRoutes.livePlayer),
                onShowFavorites: () => context.go(AppRoutes.liveFavorites),
                onShowChannels: () => context.go(AppRoutes.live),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.live,
            pageBuilder: (context, state) => NoTransitionPage(
              // Une page par onglet demandé : « Tout voir » rouvre Direct
              // sur les favoris.
              key: state.pageKey,
              child: ChannelsScreen(
                key: ValueKey(state.uri.query),
                initialFilter: state.uri.queryParameters['tab'] == 'favorites'
                    ? const FavoriteChannels()
                    : const AllChannels(),
                topBar: const MainTopBar(current: MainSection.live),
                headerActions: mainActions(context, mobile: true),
                onAddSource: () => context.push(AppRoutes.addSource),
                onOpenPlayer: () => context.push<void>(AppRoutes.livePlayer),
              ),
            ),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.livePlayer,
        builder: (context, state) => LivePlayerScreen(
          onClose: () =>
              context.canPop() ? context.pop() : context.go(AppRoutes.live),
        ),
      ),
      if (devRoutes) ...[
        GoRoute(
          path: AppRoutes.devTools,
          builder: (context, state) => const BootScreen(openHome: false),
        ),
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
