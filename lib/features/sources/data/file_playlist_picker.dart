import 'dart:io' show Platform;
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';

import '../../../core/utils/app_log.dart';
import '../domain/playlist_importer.dart';
import '../domain/playlist_loader.dart';

/// Extensions proposées par le sélecteur de fichiers (US01).
const List<String> playlistFileExtensions = ['m3u', 'm3u8'];

/// Ouvre le sélecteur de fichiers du système (`file_selector`, ADR 0004).
///
/// Sur PC, seuls les `.m3u` et `.m3u8` sont proposés. Sur Android et iOS,
/// les types MIME et UTI des playlists varient d'un appareil à l'autre :
/// tout fichier est proposé, et l'import refuse un contenu non M3U.
/// `null` si l'utilisateur ferme le sélecteur.
Future<PickedPlaylistFile?> pickPlaylistFile() async {
  final mobile = Platform.isAndroid || Platform.isIOS;
  final file = await openFile(
    acceptedTypeGroups: [
      if (!mobile)
        const XTypeGroup(label: 'M3U', extensions: playlistFileExtensions),
    ],
  );
  if (file == null) return null;
  return PickedPlaylistFile(
    name: file.name,
    readBytes: () => readPlaylistFile(file.readAsBytes),
  );
}

/// Lit un fichier choisi ; toute erreur devient
/// [PlaylistImportFailure.unreadableFile].
Future<Uint8List> readPlaylistFile(Future<Uint8List> Function() read) async {
  try {
    return await read();
  } catch (error) {
    AppLog.warning('Lecture du fichier de playlist : échec', error: error);
    throw const PlaylistImportException(PlaylistImportFailure.unreadableFile);
  }
}
