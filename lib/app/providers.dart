import 'package:flutter_riverpod/misc.dart' show Override;

import '../core/database/database_provider.dart';
import '../core/network/network_provider.dart';
import '../core/security/vault_provider.dart';
import '../features/channels/data/drift_channel_repository.dart';
import '../features/channels/data/drift_favorites_repository.dart';
import '../features/channels/data/drift_history_repository.dart';
import '../features/channels/presentation/channels_providers.dart';
import '../features/player/data/media_kit_player_service.dart';
import '../features/player/data/media_kit_video_view.dart';
import '../features/player/data/native_screen_mode.dart';
import '../features/player/presentation/player_providers.dart';
import '../features/settings/data/drift_settings_repository.dart';
import '../features/settings/presentation/settings_providers.dart';
import '../features/sources/data/drift_playlist_importer.dart';
import '../features/sources/data/drift_source_repository.dart';
import '../features/sources/data/file_playlist_picker.dart';
import '../features/sources/data/network_playlist_loader.dart';
import '../features/sources/presentation/sources_providers.dart';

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
  playlistImporterProvider.overrideWith(
    (ref) => DriftPlaylistImporter(ref.watch(appDatabaseProvider)),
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
  settingsRepositoryProvider.overrideWith(
    (ref) => DriftSettingsRepository(ref.watch(appDatabaseProvider)),
  ),
  // Lecteur media_kit unique, créé à la première lecture.
  playerServiceProvider.overrideWith((ref) {
    final service = createMediaKitPlayerService();
    ref.onDispose(service.dispose);
    return service;
  }),
  playerVideoViewProvider.overrideWithValue(
    (context, service) => MediaKitVideoView(service: service),
  ),
  screenModeProvider.overrideWithValue(const NativeScreenMode()),
];
