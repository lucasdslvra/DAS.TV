import 'dart:io';
import 'dart:isolate';

import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/database/app_database.dart';
import '../domain/playlist_importer.dart';
import 'drift_playlist_importer.dart';
import 'fake_playlist_generator.dart';

/// Un essai du prototype d'import (T07, route `/dev/import`).
///
/// Génère [entryCount] entrées fictives dans un isolate, puis les importe
/// dans une base neuve, sur disque et dans son propre isolate comme la base
/// de l'app, mais dans le dossier temporaire : `dastv.sqlite` n'est pas
/// touchée. La base est supprimée après l'essai. Seul l'import est mesuré :
/// génération, création du schéma et de la source restent hors du chrono.
Future<ImportReport> runImportPrototype(
  int entryCount,
  ImportProgress onProgress, {
  Future<Directory> Function() directory = getTemporaryDirectory,
}) async {
  final content = await Isolate.run(() => generateFakePlaylist(entryCount));
  final folder = await directory();
  final file = File(
    '${folder.path}${Platform.pathSeparator}'
    'dastv_import_${DateTime.now().microsecondsSinceEpoch}.sqlite',
  );
  final db = AppDatabase(NativeDatabase.createInBackground(file));
  try {
    final sourceId = await db
        .into(db.sources)
        .insert(
          SourcesCompanion.insert(
            nom: 'Prototype T07',
            type: SourceKind.m3u,
            url: 'http://playlist.example.test/prototype.m3u',
          ),
        );
    return await DriftPlaylistImporter(
      db,
    ).importM3u(sourceId: sourceId, content: content, onProgress: onProgress);
  } finally {
    await db.close();
    for (final suffix in ['', '-journal', '-wal', '-shm']) {
      final leftover = File('${file.path}$suffix');
      if (leftover.existsSync()) await leftover.delete();
    }
  }
}
