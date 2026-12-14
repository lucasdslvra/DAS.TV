import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design/gallery/gallery_screen.dart';
import '../core/design/layout/form_factor.dart';
import '../features/channels/domain/channel.dart';
import '../features/channels/presentation/channels_screen.dart';
import '../features/epg/presentation/guide_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/onboarding/presentation/welcome_screen.dart';
import '../features/player/data/media_kit_player_service.dart';
import '../features/player/data/media_kit_video_view.dart';
import '../features/player/presentation/live_player_screen.dart';
import '../features/player/presentation/player_prototype_screen.dart';
import '../features/player/presentation/vod_player_screen.dart';
import '../features/search/presentation/search_screen.dart';
import '../features/settings/presentation/crash_reports_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/sources/data/import_prototype_runner.dart';
import '../features/sources/presentation/add_source_controller.dart';
import '../features/sources/presentation/add_source_screen.dart';
import '../features/sources/presentation/edit_source_screen.dart';
import '../features/sources/presentation/import_prototype_screen.dart';
import '../features/sources/presentation/sources_providers.dart';
import '../features/sources/presentation/sources_screen.dart';
import '../features/vod/domain/playback_progress.dart';
import '../features/vod/presentation/movie_detail_screen.dart';
import '../features/vod/presentation/movies_screen.dart';
import '../features/vod/presentation/series_detail_screen.dart';
import '../features/vod/presentation/series_screen.dart';
import 'dev_tools_screen.dart';
import 'main_shell.dart';

abstract final class AppRoutes {
  /// Démarrage : écran vide le temps de lire la base, puis l'Accueil s'il
  /// existe une source, sinon l'écran Bienvenue ([redirectForSources]).
  static const String boot = '/';

  /// Écran Bienvenue, tant qu'aucune source n'existe (US13).
  static const String welcome = '/welcome';

  /// Ajout de la première source depuis l'écran Bienvenue : sur l'URL, ou
  /// sur le fichier avec `?mode=file`. Retour : l'écran Bienvenue.
  static const String welcomeAddSource = '/welcome/add';

  /// Même formulaire, ouvert sur le fichier local.
  static const String welcomeAddFile = '/welcome/add?mode=file';

  /// Formulaire d'ajout ouvert sur le compte Xtream (US05).
  static const String welcomeAddXtream = '/welcome/add?mode=xtream';

  /// TV : ajout ouvert sur la saisie à la télécommande (TV-02, US09).
  static const String welcomeAddRemote = '/welcome/add?view=remote';

  /// Accueil (US14).
  static const String home = '/home';

  /// Ajout d'une source M3U (US01), depuis l'écran Direct ou l'écran
  /// Sources.
  static const String addSource = '/sources/add';

  /// Écran Sources (US11), ouvert depuis Réglages › Contenu.
  static const String sources = '/sources';

  /// « Modifier » une source (US11).
  static String editSource(int id) => '/sources/$id/edit';

  /// Écran Direct : chaînes groupées (US01), aperçu PC (US02).
  static const String live = '/live';

  /// Direct ouvert sur l'onglet Favoris (« Tout voir » de l'Accueil, US14).
  static const String liveFavorites = '/live?tab=favorites';

  /// Lecteur direct plein écran (US02), ouvert depuis l'écran Direct.
  static const String livePlayer = '/live/play';

  /// Direct TV, niveau 2 (T10) : chaînes d'une catégorie, au-dessus de
  /// l'écran des catégories ; Retour y revient.
  static const String liveChannelsPath = '/live/channels';

  /// Chaînes de [filter] (favoris, toutes, ou un groupe) sur TV.
  static String liveChannels(ChannelFilter filter) => Uri(
    path: liveChannelsPath,
    queryParameters: switch (filter) {
      FavoriteChannels() => {'filter': 'favorites'},
      GroupChannels(:final group) => {'filter': 'group', 'group': ?group},
      AllChannels() || SearchChannels() => {'filter': 'all'},
    },
  ).toString();

  /// Filtre lu dans les paramètres de [liveChannels].
  static ChannelFilter channelFilterOf(GoRouterState state) {
    final query = state.uri.queryParameters;
    return switch (query['filter']) {
      'favorites' => const FavoriteChannels(),
      'group' => GroupChannels(query['group']),
      _ => const AllChannels(),
    };
  }

  /// Guide des programmes (US04).
  static const String guide = '/guide';

  /// Films (US06) : Vidéothèque sur mobile.
  static const String movies = '/movies';

  /// Fiche d'un film (US06), hors du cadre de la navigation (pas de barre
  /// d'onglets sur mobile, MO-09).
  static String movie(int id) => '/movies/$id';

  /// Lecteur d'un film (US06), à [start] (« Reprendre », US08) ou depuis
  /// le début.
  static String moviePlayer(int id, {Duration? start}) =>
      '/movies/$id/play${_startQuery(start)}';

  /// Séries (US07) : sous Vidéothèque sur mobile.
  static const String series = '/series';

  /// Fiche d'une série (US07), hors du cadre de la navigation.
  static String seriesDetail(int id) => '/series/$id';

  /// Lecteur d'un épisode de la série [seriesId] (US07), à [start]
  /// (« Reprendre », US08) ou depuis le début.
  static String episodePlayer(int seriesId, int episodeId, {Duration? start}) =>
      '/series/$seriesId/episodes/$episodeId/play${_startQuery(start)}';

  /// Paramètre `start` du lecteur, en secondes.
  static String _startQuery(Duration? start) =>
      start == null || start <= Duration.zero
      ? ''
      : '?start=${start.inSeconds}';

  /// Position de départ lue dans le paramètre `start` ; `null` : le début.
  static Duration? startOf(GoRouterState state) {
    final seconds = int.tryParse(state.uri.queryParameters['start'] ?? '');
    return seconds == null || seconds <= 0 ? null : Duration(seconds: seconds);
  }

  /// Recherche globale (US16), ouverte par le bouton Rechercher de la
  /// navigation ; hors du cadre de la navigation (pas de barre d'onglets
  /// sur mobile, MO-13).
  static const String search = '/search';

  /// Réglages (US15), ouverts par le bouton Réglages de la navigation ;
  /// hors du cadre de la navigation, comme Recherche et Sources.
  static const String settings = '/settings';

  /// Rapports de plantage enregistrés (US15), sous Réglages.
  static const String crashReports = '/settings/crash-reports';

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

/// Redirection selon la présence de sources (US13), [hasSources] valant
/// `null` tant que la base n'a pas répondu.
///
/// - En attente : aucune redirection (`/` reste vide).
/// - Aucune source : l'écran Bienvenue, sauf pour l'ajout d'une source, les
///   Réglages (ouverts depuis l'écran Bienvenue, PC-01) et les outils de
///   développement. Supprimer la dernière source y ramène.
/// - Au moins une source : `/` et l'écran Bienvenue ouvrent l'Accueil.
String? redirectForSources(String path, {required bool? hasSources}) {
  if (hasSources == null) return null;
  if (hasSources) {
    return path == AppRoutes.boot || path == AppRoutes.welcome
        ? AppRoutes.home
        : null;
  }
  final open =
      path == AppRoutes.welcome ||
      path.startsWith('${AppRoutes.welcome}/') ||
      path == AppRoutes.addSource ||
      path == AppRoutes.settings ||
      path.startsWith('${AppRoutes.settings}/') ||
      path == AppRoutes.devTools ||
      path.startsWith('${AppRoutes.devTools}/');
  return open ? null : AppRoutes.welcome;
}

/// Présence de sources pour [redirectForSources], lue dans le
/// `ProviderScope` de l'app : `null` tant que la base n'a pas répondu, et une
/// erreur compte comme « aucune source ». `DastvApp` garde
/// `hasSourcesProvider` en vie et appelle `GoRouter.refresh` quand il
/// change.
bool? readHasSources(BuildContext context) {
  final sources = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(hasSourcesProvider);
  if (sources.hasValue) return sources.value;
  return sources.hasError ? false : null;
}

/// Reprend [entry] à sa position : carte de la rangée « Reprendre »
/// (US08, ADR 0029), sans repasser par la fiche.
void _resume(BuildContext context, ResumeEntry entry) {
  final start = entry.progress.position;
  final route = switch (entry) {
    ResumeMovie(:final movie) => AppRoutes.moviePlayer(movie.id, start: start),
    ResumeEpisode(:final episode) => AppRoutes.episodePlayer(
      episode.seriesId,
      episode.id,
      start: start,
    ),
  };
  unawaited(context.push<void>(route));
}

/// Routeur de l'application.
GoRouter buildRouter({bool enableDevRoutes = true}) {
  final devRoutes = devRoutesEnabled && enableDevRoutes;
  return GoRouter(
    initialLocation: AppRoutes.boot,
    redirect: (context, state) =>
        redirectForSources(state.uri.path, hasSources: readHasSources(context)),
    routes: [
      GoRoute(
        path: AppRoutes.boot,
        // Le temps de lire la base, avant l'Accueil ou l'écran Bienvenue.
        builder: (context, state) => const Scaffold(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => WelcomeScreen(
          onAddUrl: () => context.go(AppRoutes.welcomeAddSource),
          onAddXtream: () => context.go(AppRoutes.welcomeAddXtream),
          onAddFile: () => context.go(AppRoutes.welcomeAddFile),
          // TV (TV-01) : saisie à la télécommande, ou source reçue du
          // téléphone, qui ouvre l'Accueil (US09).
          onRemoteEntry: () => context.go(AppRoutes.welcomeAddRemote),
          onImported: () => context.go(AppRoutes.home),
          // Sans source, rien à chercher : pas de bouton Rechercher, mais
          // les Réglages (PC-01).
          actions: mainActions(
            context,
            mobile: FormFactor.of(context) == FormFactor.mobile,
            search: false,
          ),
        ),
        routes: [
          GoRoute(
            path: 'add',
            builder: (context, state) => AddSourceScreen(
              initialMode: switch (state.uri.queryParameters['mode']) {
                'file' => AddSourceMode.file,
                'xtream' => AddSourceMode.xtream,
                _ => AddSourceMode.url,
              },
              initialTvView: state.uri.queryParameters['view'] == 'remote'
                  ? AddSourceTvView.remote
                  : AddSourceTvView.pairing,
              // Première source : l'Accueil (US13).
              onImported: () => context.go(AppRoutes.home),
              onClose: () => context.go(AppRoutes.welcome),
            ),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.addSource,
        builder: (context, state) => AddSourceScreen(
          // Retour à l'écran d'où l'ajout a été ouvert (Direct, Sources).
          onImported: () =>
              context.canPop() ? context.pop() : context.go(AppRoutes.live),
          onClose: () =>
              context.canPop() ? context.pop() : context.go(AppRoutes.boot),
        ),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => SettingsScreen(
          topBar: const MainTopBar.settings(),
          onOpenSources: () => context.push(AppRoutes.sources),
          onOpenCrashReports: () => context.push(AppRoutes.crashReports),
          onClose: () =>
              context.canPop() ? context.pop() : context.go(AppRoutes.boot),
        ),
        routes: [
          GoRoute(
            path: 'crash-reports',
            builder: (context, state) => CrashReportsScreen(
              topBar: const MainTopBar.settings(),
              onClose: () => context.canPop()
                  ? context.pop()
                  : context.go(AppRoutes.settings),
            ),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.sources,
        builder: (context, state) => SourcesScreen(
          topBar: const MainTopBar.settings(),
          onAddSource: () => context.push(AppRoutes.addSource),
          onEditSource: (id) => context.push(AppRoutes.editSource(id)),
          // Fil d'Ariane PC et retour mobile : « Réglages » (PC-03, MO-03).
          onClose: () =>
              context.canPop() ? context.pop() : context.go(AppRoutes.settings),
        ),
        routes: [
          GoRoute(
            path: ':id/edit',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
              return EditSourceScreen(
                sourceId: id,
                onDone: () => context.canPop()
                    ? context.pop()
                    : context.go(AppRoutes.sources),
              );
            },
          ),
        ],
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
                // TV et PC : Direct commence par les catégories, « Tout
                // voir » ouvre donc directement les chaînes favorites.
                onShowFavorites: () =>
                    FormFactor.of(context) == FormFactor.mobile
                    ? context.go(AppRoutes.liveFavorites)
                    : context.push(
                        AppRoutes.liveChannels(const FavoriteChannels()),
                      ),
                onShowChannels: () => context.go(AppRoutes.live),
                onOpenGuide: () => context.go(AppRoutes.guide),
                onResume: (entry) => _resume(context, entry),
                onOpenMovie: (id) => context.push(AppRoutes.movie(id)),
                onOpenSeries: (id) => context.push(AppRoutes.seriesDetail(id)),
                onShowMovies: () => context.go(AppRoutes.movies),
                onShowSeries: () => context.go(AppRoutes.series),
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
                // Direct a son propre champ de recherche (MO-05).
                headerActions: mainActions(
                  context,
                  mobile: true,
                  search: false,
                ),
                onAddSource: () => context.push(AppRoutes.addSource),
                onOpenPlayer: () => context.push<void>(AppRoutes.livePlayer),
                onOpenGroup: (filter) =>
                    context.push(AppRoutes.liveChannels(filter)),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.guide,
            pageBuilder: (context, state) => NoTransitionPage(
              child: GuideScreen(
                topBar: const MainTopBar(current: MainSection.guide),
                onOpenPlayer: () => context.push<void>(AppRoutes.livePlayer),
                onManageSources: () => context.push(AppRoutes.sources),
                onBack: () => context.go(AppRoutes.home),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.movies,
            pageBuilder: (context, state) => NoTransitionPage(
              child: MoviesScreen(
                topBar: const MainTopBar(current: MainSection.movies),
                headerActions: mainActions(context, mobile: true),
                librarySwitch: const LibrarySwitch(current: MainSection.movies),
                onOpenMovie: (id) => context.push(AppRoutes.movie(id)),
                onResume: (entry) => _resume(context, entry),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.series,
            pageBuilder: (context, state) => NoTransitionPage(
              child: SeriesScreen(
                topBar: const MainTopBar(current: MainSection.series),
                headerActions: mainActions(context, mobile: true),
                librarySwitch: const LibrarySwitch(current: MainSection.series),
                onOpenSeries: (id) => context.push(AppRoutes.seriesDetail(id)),
                onResume: (entry) => _resume(context, entry),
              ),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '${AppRoutes.movies}/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
          void close() =>
              context.canPop() ? context.pop() : context.go(AppRoutes.movies);
          return MovieDetailScreen(
            // Une fiche par film : « Dans la même catégorie » en empile une
            // autre.
            key: ValueKey(id),
            movieId: id,
            topBar: MainTopBar(current: MainSection.movies, onBack: close),
            onPlay: (id, {start}) =>
                context.push(AppRoutes.moviePlayer(id, start: start)),
            onOpenMovie: (id) => context.push(AppRoutes.movie(id)),
            onClose: close,
          );
        },
        routes: [
          GoRoute(
            path: 'play',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
              return VodPlayerScreen(
                movieId: id,
                start: AppRoutes.startOf(state),
                onClose: () => context.canPop()
                    ? context.pop()
                    : context.go(AppRoutes.movie(id)),
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: '${AppRoutes.series}/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
          void close() =>
              context.canPop() ? context.pop() : context.go(AppRoutes.series);
          return SeriesDetailScreen(
            key: ValueKey(id),
            seriesId: id,
            topBar: MainTopBar(current: MainSection.series, onBack: close),
            onPlayEpisode: (episodeId, {start}) => context.push(
              AppRoutes.episodePlayer(id, episodeId, start: start),
            ),
            onClose: close,
          );
        },
        routes: [
          GoRoute(
            path: 'episodes/:episodeId/play',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
              final episodeId =
                  int.tryParse(state.pathParameters['episodeId'] ?? '') ?? -1;
              return VodPlayerScreen.episode(
                seriesId: id,
                episodeId: episodeId,
                start: AppRoutes.startOf(state),
                onClose: () => context.canPop()
                    ? context.pop()
                    : context.go(AppRoutes.seriesDetail(id)),
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.search,
        builder: (context, state) => SearchScreen(
          topBar: const MainTopBar.search(),
          onOpenPlayer: () => context.push<void>(AppRoutes.livePlayer),
          onCancel: () =>
              context.canPop() ? context.pop() : context.go(AppRoutes.home),
          onOpenGuide: () => context.go(AppRoutes.guide),
          onOpenMovie: (id) => context.push(AppRoutes.movie(id)),
          onOpenSeries: (id) => context.push(AppRoutes.seriesDetail(id)),
        ),
      ),
      GoRoute(
        path: AppRoutes.liveChannelsPath,
        builder: (context, state) => ChannelsScreen(
          key: ValueKey(state.uri.query),
          initialFilter: AppRoutes.channelFilterOf(state),
          onAddSource: () => context.push(AppRoutes.addSource),
          onOpenPlayer: () => context.push<void>(AppRoutes.livePlayer),
          onBack: () =>
              context.canPop() ? context.pop() : context.go(AppRoutes.live),
        ),
      ),
      GoRoute(
        path: AppRoutes.livePlayer,
        builder: (context, state) => LivePlayerScreen(
          onClose: () =>
              context.canPop() ? context.pop() : context.go(AppRoutes.live),
          onOpenGuide: () => context.go(AppRoutes.guide),
        ),
      ),
      if (devRoutes) ...[
        GoRoute(
          path: AppRoutes.devTools,
          builder: (context, state) => const DevToolsScreen(),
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
