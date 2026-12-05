import 'dart:typed_data';

/// Avancement d'un téléchargement : [total] est `null` si le serveur ne
/// l'annonce pas.
typedef DownloadProgressListener = void Function(int received, int? total);

/// Téléchargement de playlist en cours, annulable.
abstract interface class PlaylistDownload {
  /// Contenu brut. Lève `PlaylistImportException` en cas d'échec (sans
  /// URL).
  Future<Uint8List> get bytes;

  /// Interrompt le téléchargement : [bytes] échoue avec
  /// `PlaylistImportFailure.cancelled`.
  void cancel();
}

/// Récupère le contenu d'une playlist en ligne.
abstract interface class PlaylistLoader {
  /// Lance le téléchargement de [url] avec les en-têtes de la source.
  PlaylistDownload download(
    Uri url, {
    String? userAgent,
    String? referer,
    DownloadProgressListener? onProgress,
  });
}

/// Fichier de playlist choisi par l'utilisateur.
final class PickedPlaylistFile {
  const PickedPlaylistFile({required this.name, required this.readBytes});

  /// Nom du fichier, sans le chemin.
  final String name;

  /// Lit le contenu. Lève `PlaylistImportException` (`unreadableFile`).
  final Future<Uint8List> Function() readBytes;
}
