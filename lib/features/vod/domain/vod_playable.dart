import '../../channels/domain/channel.dart';

/// Ce que le lecteur des films et épisodes lit (US06, US07) : un film ou un
/// épisode, identifié par la clé stable source + URL de flux.
///
/// [streamUrl] peut contenir des identifiants (M3U, ADR 0002) : jamais
/// affichée ni journalisée.
abstract interface class VodPlayable {
  /// Id interne, valable jusqu'au prochain rafraîchissement de la source.
  int get id;
  int get sourceId;
  String get streamUrl;
  String get title;

  /// Durée connue avant la lecture ; `null` sinon.
  Duration? get duration;

  /// En-têtes de la source.
  String? get userAgent;
  String? get referer;

  ChannelKey get key;
}
