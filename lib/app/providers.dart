import 'dart:io';

import 'package:flutter/painting.dart' show PaintingBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/database/database_provider.dart';
import '../core/network/network_provider.dart';
import '../core/security/vault_provider.dart';
import '../core/utils/low_end_device.dart';
import '../features/channels/data/drift_channel_repository.dart';
import '../features/channels/data/drift_favorites_repository.dart';
import '../features/channels/data/drift_history_repository.dart';
import '../features/channels/presentation/channels_providers.dart';
import '../features/epg/data/connectivity_network_check.dart';
import '../features/epg/data/drift_default_guide_store.dart';
import '../features/epg/data/drift_epg_importer.dart';
import '../features/epg/data/drift_epg_repository.dart';
import '../features/epg/data/file_guide_picker.dart';
import '../features/epg/presentation/epg_providers.dart';
import '../features/player/data/android_picture_in_picture.dart';
import '../features/player/data/media_kit_player_service.dart';
import '../features/player/data/media_kit_video_view.dart';
import '../features/player/data/native_screen_mode.dart';
import '../features/player/data/tv_player_service.dart';
import '../features/player/data/tv_video_view.dart';
import '../features/player/presentation/player_providers.dart';
import '../features/settings/data/directory_image_cache.dart';
import '../features/settings/data/drift_settings_repository.dart';
import '../features/settings/data/file_crash_report_store.dart';
import '../features/settings/data/github_release_source.dart';
import '../features/settings/presentation/settings_providers.dart';
import '../features/sources/data/drift_playlist_importer.dart';
import '../features/sources/data/drift_source_repository.dart';
import '../features/sources/data/drift_xtream_importer.dart';
import '../features/sources/data/file_playlist_picker.dart';
import '../features/sources/data/network_playlist_loader.dart';
import '../features/sources/data/source_stream_locator.dart';
import '../features/sources/data/xtream_api.dart';
import '../features/sources/presentation/sources_providers.dart';
import '../features/tv_pairing/data/network_local_address_finder.dart';
import '../features/tv_pairing/data/shelf_pairing_server.dart';
import '../features/tv_pairing/presentation/pairing_providers.dart';
import '../features/vod/data/drift_playback_progress_repository.dart';
import '../features/vod/data/drift_series_details_repository.dart';
import '../features/vod/data/drift_series_repository.dart';
import '../features/vod/data/drift_vod_details_repository.dart';
import '../features/vod/data/drift_vod_repository.dart';
import '../features/vod/data/xtream_m3u_movie_enricher.dart';
import '../features/vod/data/xtream_vod_info_fetcher.dart';
import '../features/vod/presentation/vod_providers.dart';

/// Implémentations des dépôts du domaine (drift, réseau, sélecteur de
/// fichiers), branchées sur les providers de la présentation : celle-ci ne
/// dépend que du domaine (`presentation → domain ← data`).
final List<Override> appProviderOverrides = [
  sourceRepositoryProvider.overrideWith(
    (ref) => DriftSourceRepository(
      ref.watch(appDatabaseProvider),
      ref.watch(secureVaultProvider),
    ),
  ),
  epgImporterProvider.overrideWith(
    (ref) => DriftEpgImporter(
      ref.watch(appDatabaseProvider),
      ref.watch(networkClientProvider),
    ),
  ),
  guideFilePickerProvider.overrideWithValue(pickGuideFile),
  defaultGuideStoreProvider.overrideWith(
    (ref) => DriftDefaultGuideStore(ref.watch(appDatabaseProvider)),
  ),
  unmeteredNetworkCheckProvider.overrideWithValue(isOnUnmeteredNetwork),
  playlistImporterProvider.overrideWith(
    (ref) => DriftPlaylistImporter(
      ref.watch(appDatabaseProvider),
      epg: ref.watch(epgImporterProvider),
      // Playlist d'un serveur Xtream : dates d'ajout, notes, années (US06).
      enrichMovies: XtreamM3uMovieEnricher(
        ref.watch(appDatabaseProvider),
        XtreamApi(ref.watch(networkClientProvider)),
      ).call,
      // Playlist d'un serveur Xtream : affiches, synopsis et `series_id`
      // des séries (US07).
      enrichSeries: XtreamM3uSeriesEnricher(
        ref.watch(appDatabaseProvider),
        XtreamApi(ref.watch(networkClientProvider)),
      ).call,
      // Préfixes des films et séries (RG7, Réglages › Contenu, US06).
      vodGroupPrefixes: ref.watch(
        settingsControllerProvider.select((s) => s.vodGroupPrefixes),
      ),
    ),
  ),
  vodRepositoryProvider.overrideWith(
    (ref) => DriftVodRepository(ref.watch(appDatabaseProvider)),
  ),
  vodDetailsRepositoryProvider.overrideWith(
    (ref) => DriftVodDetailsRepository(
      ref.watch(appDatabaseProvider),
      fetchInfo: XtreamVodInfoFetcher(
        ref.watch(appDatabaseProvider),
        XtreamApi(ref.watch(networkClientProvider)),
        ref.watch(secureVaultProvider),
      ).call,
    ),
  ),
  seriesRepositoryProvider.overrideWith(
    (ref) => DriftSeriesRepository(ref.watch(appDatabaseProvider)),
  ),
  seriesDetailsRepositoryProvider.overrideWith(
    (ref) => DriftSeriesDetailsRepository(
      ref.watch(appDatabaseProvider),
      fetchInfo: XtreamSeriesInfoFetcher(
        ref.watch(appDatabaseProvider),
        XtreamApi(ref.watch(networkClientProvider)),
        ref.watch(secureVaultProvider),
      ).call,
    ),
  ),
  playbackProgressRepositoryProvider.overrideWith(
    (ref) => DriftPlaybackProgressRepository(ref.watch(appDatabaseProvider)),
  ),
  xtreamImporterProvider.overrideWith(
    (ref) => DriftXtreamImporter(
      ref.watch(appDatabaseProvider),
      XtreamApi(ref.watch(networkClientProvider)),
      ref.watch(secureVaultProvider),
      ref.watch(epgImporterProvider),
    ),
  ),
  streamLocatorProvider.overrideWith(
    (ref) => SourceStreamLocator(
      ref.watch(appDatabaseProvider),
      ref.watch(secureVaultProvider),
    ),
  ),
  playlistLoaderProvider.overrideWith(
    (ref) => NetworkPlaylistLoader(ref.watch(networkClientProvider)),
  ),
  playlistFilePickerProvider.overrideWithValue(pickPlaylistFile),
  channelRepositoryProvider.overrideWith(
    (ref) => DriftChannelRepository(ref.watch(appDatabaseProvider)),
  ),
  favoritesRepositoryProvider.overrideWith(
    (ref) => DriftFavoritesRepository(ref.watch(appDatabaseProvider)),
  ),
  historyRepositoryProvider.overrideWith(
    (ref) => DriftHistoryRepository(ref.watch(appDatabaseProvider)),
  ),
  epgRepositoryProvider.overrideWith(
    (ref) => DriftEpgRepository(ref.watch(appDatabaseProvider)),
  ),
  settingsRepositoryProvider.overrideWith(
    (ref) => DriftSettingsRepository(ref.watch(appDatabaseProvider)),
  ),
  defaultHeadersFromSettings,
  imageCacheLimitFromSettings,
  imageCacheStoreProvider.overrideWith(
    (ref) => DirectoryImageCache(
      directories: imageCacheDirectories,
      // Images en mémoire et images en échec oubliées : relues sur le
      // réseau ; place du cache mesurée de nouveau.
      onCleared: () {
        PaintingBinding.instance.imageCache
          ..clear()
          ..clearLiveImages();
        ref.read(logoCacheProvider).forgetFailures();
        ref.read(posterCacheProvider).forgetFailures();
        ref.read(imageCacheBudgetProvider).reset();
      },
    ),
  ),
  crashReportRepositoryProvider.overrideWith(
    (ref) => FileCrashReportStore(
      directory: () async {
        final support = await getApplicationSupportDirectory();
        return Directory(
          '${support.path}${Platform.pathSeparator}crash_reports',
        );
      },
    ),
  ),
  releaseSourceProvider.overrideWith(
    (ref) => GitHubReleaseSource(ref.watch(networkClientProvider)),
  ),
  urlOpenerProvider.overrideWithValue(
    (url) => launchUrl(url, mode: LaunchMode.externalApplication),
  ),
  // Lecteur media_kit unique, créé à la première lecture.
  // Version d'essai TV : ExoPlayer, avec mpv en secours (T12, ADR 0035).
  playerServiceProvider.overrideWith((ref) {
    final lowEnd = ref.watch(lowEndDeviceProvider);
    final service = tvPlayerTrial
        ? createTvPlayerService(lowEnd: lowEnd)
        : createMediaKitPlayerService(lowEnd: lowEnd);
    ref.onDispose(service.dispose);
    return service;
  }),
  playerVideoViewProvider.overrideWithValue(
    (context, service) => service is TvPlayerService
        ? TvVideoView(service: service)
        : MediaKitVideoView(service: service),
  ),
  screenModeProvider.overrideWithValue(const NativeScreenMode()),
  // Vignette pendant la lecture : Android seulement (T10).
  if (Platform.isAndroid)
    pictureInPictureProvider.overrideWith((ref) {
      final pip = AndroidPictureInPicture();
      ref.onDispose(pip.dispose);
      return pip;
    }),
  // Jumelage TV (US09).
  pairingServerHostProvider.overrideWithValue(const ShelfPairingServerHost()),
  localAddressFinderProvider.overrideWith((ref) => NetworkLocalAddressFinder()),
];
