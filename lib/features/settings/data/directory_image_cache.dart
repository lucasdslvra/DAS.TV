import 'dart:io';

import '../domain/image_cache_store.dart';

/// [ImageCacheStore] sur des dossiers du cache de l'app (`<cache>/logos`,
/// `<cache>/posters`).
///
/// Vider supprime les fichiers mais garde les dossiers, que `ImageDiskCache`
/// garde ouverts. Un fichier impossible à supprimer (ouvert ailleurs sous
/// Windows) reste et n'est pas compté. [onCleared] oublie ensuite les
/// images gardées en mémoire, pour qu'elles soient relues sur le réseau.
final class DirectoryImageCache implements ImageCacheStore {
  DirectoryImageCache({required this._directories, this._onCleared});

  final Future<List<Directory>> Function() _directories;
  final void Function()? _onCleared;

  @override
  Future<int> size() async {
    var total = 0;
    await for (final file in _files()) {
      try {
        total += await file.length();
      } on FileSystemException {
        // Supprimé entre-temps : ne compte pas.
      }
    }
    return total;
  }

  @override
  Future<int> clear() async {
    var freed = 0;
    await for (final file in _files()) {
      try {
        final length = await file.length();
        await file.delete();
        freed += length;
      } on FileSystemException {
        // Fichier ouvert ou déjà supprimé : on passe au suivant.
      }
    }
    _onCleared?.call();
    return freed;
  }

  Stream<File> _files() async* {
    for (final directory in await _directories()) {
      if (!await directory.exists()) continue;
      yield* directory
          .list(recursive: true, followLinks: false)
          .where((entity) => entity is File)
          .cast<File>();
    }
  }
}
