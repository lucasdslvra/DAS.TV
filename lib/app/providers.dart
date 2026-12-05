import 'package:flutter_riverpod/misc.dart' show Override;

import '../core/database/database_provider.dart';
import '../core/network/network_provider.dart';
import '../features/channels/data/drift_channel_repository.dart';
import '../features/channels/presentation/channels_providers.dart';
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
    (ref) => DriftSourceRepository(ref.watch(appDatabaseProvider)),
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
];
