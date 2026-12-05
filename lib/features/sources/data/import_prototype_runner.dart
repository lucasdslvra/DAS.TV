import 'dart:convert';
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
/// génération et création du schéma restent hors du chrono.
Future<ImportReport> runImportPrototype(
  int entryCount,
  void Function(int inserted, int total) onProgress, {
  Future<Directory> Function() directory = getTemporaryDirectory,
}) async {
  final bytes = await Isolate.run(
    () => utf8.encode(generateFakePlaylist(entryCount)),
  );
  final folder = await directory();
  final file = File(
    '${folder.path}${Platform.pathSeparator}'
    'dastv_import_${DateTime.now().microsecondsSinceEpoch}.sqlite',
  );
  final db = AppDatabase(NativeDatabase.createInBackground(file));
  try {
    return await DriftPlaylistImporter(db).importNewSource(
      draft: const M3uSourceDraft(
        name: 'Prototype T07',
        url: 'http://playlist.example.test/prototype.m3u',
      ),
      bytes: bytes,
      untitledName: 'Chaîne {n}',
      onProgress: (progress) {
        if (progress case ImportInserted(:final inserted, :final total)) {
          onProgress(inserted, total);
        }
      },
    );
  } finally {
    await db.close();
    for (final suffix in ['', '-journal', '-wal', '-shm']) {
      final leftover = File('${file.path}$suffix');
      if (leftover.existsSync()) await leftover.delete();
    }
  }
}
