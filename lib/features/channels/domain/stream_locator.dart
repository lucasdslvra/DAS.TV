import 'channel.dart';

/// URL de lecture d'une chaîne ou d'un film, et les secrets à masquer dans
/// les journaux qui la concernent.
final class LocatedStream {
  const LocatedStream(this.url, {this.secrets = const []});

  /// Peut contenir des identifiants (ADR 0002) : jamais journalisée ni
  /// affichée.
  final Uri url;
  final List<String> secrets;

  @override
  String toString() => 'LocatedStream(${url.scheme}://…)';
}

/// Pourquoi une chaîne ne peut pas être lancée.
enum StreamLocateFailure {
  /// URL illisible ou format non pris en charge.
  unsupported,

  /// Source Xtream sans identifiants dans le coffre : à ressaisir dans
  /// « Modifier » (US05).
  credentialsMissing,
}

final class StreamLocateException implements Exception {
  const StreamLocateException(this.failure);

  final StreamLocateFailure failure;

  @override
  String toString() => 'StreamLocateException(${failure.name})';
}

/// Trouve l'URL à lire pour une chaîne ou un film, d'après sa clé stable
/// source + URL. Une URL M3U est lue telle quelle ; une URL Xtream, stockée
/// sans identifiants (`/live/{id}.ts`, `/movie/{id}.mkv`), est reconstruite
/// avec le serveur de la source et les identifiants du coffre (ADR 0002).
abstract interface class StreamLocator {
  /// Lève [StreamLocateException].
  Future<LocatedStream> locate(ChannelKey key);
}

/// URL lue telle quelle : suffit aux sources M3U (et aux tests).
final class DirectStreamLocator implements StreamLocator {
  const DirectStreamLocator();

  @override
  Future<LocatedStream> locate(ChannelKey key) async {
    final url = Uri.tryParse(key.streamUrl);
    if (url == null || !url.hasScheme) {
      throw const StreamLocateException(StreamLocateFailure.unsupported);
    }
    return LocatedStream(url);
  }
}
