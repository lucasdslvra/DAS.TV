/// Média à lire : une URL de flux et les en-têtes HTTP propres à la chaîne.
///
/// L'URL peut contenir des identifiants (ADR 0002) : [toString] ne l'affiche
/// jamais.
final class PlayableMedia {
  const PlayableMedia({
    required this.url,
    this.userAgent,
    this.referer,
    this.isLive = true,
    this.buffer,
  });

  final Uri url;

  /// En-tête `User-Agent` imposé par la source ou la chaîne (`#EXTVLCOPT`).
  final String? userAgent;

  /// En-tête `Referer` imposé par la source ou la chaîne (`#EXTVLCOPT`).
  final String? referer;

  /// Direct (chaîne) ou contenu à la demande (film, épisode).
  ///
  /// Sur un direct, une fin de flux est une coupure ; sur un contenu à la
  /// demande, c'est la fin normale de la lecture.
  final bool isLive;

  /// Mémoire tampon demandée (Réglages › Lecture, US15) ; `null` : celle du
  /// moteur.
  final Duration? buffer;

  @override
  String toString() => 'PlayableMedia(${url.scheme}://…, live: $isLive)';
}
