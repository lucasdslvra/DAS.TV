import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/playlist_importer.dart';
import '../domain/playlist_loader.dart';
import '../domain/source.dart';
import '../domain/source_repository.dart';
import '../domain/xtream_importer.dart';

/// La présentation ne dépend que du domaine : les implémentations (drift,
/// réseau, sélecteur de fichiers) sont fournies par `app/providers.dart`,
/// ou par des doublures dans les tests.
Never _notWired(String name) => throw UnimplementedError(
  '$name : fourni par appProviderOverrides (app/providers.dart).',
);

final sourceRepositoryProvider = Provider<SourceRepository>(
  (ref) => _notWired('sourceRepositoryProvider'),
);

final playlistImporterProvider = Provider<PlaylistImporter>(
  (ref) => _notWired('playlistImporterProvider'),
);

/// Connexion aux comptes Xtream (US05).
final xtreamImporterProvider = Provider<XtreamImporter>(
  (ref) => _notWired('xtreamImporterProvider'),
);

final playlistLoaderProvider = Provider<PlaylistLoader>(
  (ref) => _notWired('playlistLoaderProvider'),
);

/// Ouvre le sélecteur de fichiers ; `null` si l'utilisateur le ferme.
typedef PlaylistFilePicker = Future<PickedPlaylistFile?> Function();

final playlistFilePickerProvider = Provider<PlaylistFilePicker>(
  (ref) => _notWired('playlistFilePickerProvider'),
);

/// Vrai dès qu'au moins une source existe.
final hasSourcesProvider = StreamProvider.autoDispose<bool>(
  (ref) => ref.watch(sourceRepositoryProvider).watchHasSources(),
);

/// Nombre de sources actives (US16).
final activeSourceCountProvider = StreamProvider.autoDispose<int>(
  (ref) => ref.watch(sourceRepositoryProvider).watchActiveCount(),
);

/// Toutes les sources, actives ou non, avec leur nombre de chaînes (US11).
final sourcesProvider = StreamProvider.autoDispose<List<Source>>(
  (ref) => ref.watch(sourceRepositoryProvider).watchSources(),
);
