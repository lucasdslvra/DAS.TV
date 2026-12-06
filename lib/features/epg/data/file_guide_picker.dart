import 'dart:io' show Platform;

import 'package:file_selector/file_selector.dart';

import '../domain/epg_importer.dart';

/// Extensions proposées pour un guide local (US04).
const List<String> guideFileExtensions = ['xml', 'xmltv', 'gz'];

/// Ouvre le sélecteur de fichiers du système pour un guide XMLTV
/// (`file_selector`, ADR 0004).
///
/// Sur PC, seuls les `.xml`, `.xmltv` et `.gz` sont proposés. Sur Android
/// et iOS, comme pour les playlists, tout fichier est proposé : l'import
/// refuse un contenu qui n'est pas du XMLTV. `null` si l'utilisateur ferme
/// le sélecteur ou si le système ne donne pas de chemin.
Future<PickedGuideFile?> pickGuideFile() async {
  final mobile = Platform.isAndroid || Platform.isIOS;
  final file = await openFile(
    acceptedTypeGroups: [
      if (!mobile)
        const XTypeGroup(label: 'XMLTV', extensions: guideFileExtensions),
    ],
  );
  if (file == null || file.path.isEmpty) return null;
  return PickedGuideFile(name: file.name, path: file.path);
}
