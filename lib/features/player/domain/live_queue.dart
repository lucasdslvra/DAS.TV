import '../../channels/domain/channel.dart';

/// File de zapping : la liste d'où une chaîne a été lancée (groupe, favoris,
/// résultats de recherche), dans l'ordre affiché, et la chaîne courante.
///
/// Le zapping boucle d'une extrémité à l'autre (décision US02 du
/// 30/11/2026). La liste est figée au lancement : un rafraîchissement de la
/// source pendant la lecture ne la change pas.
final class LiveQueue {
  LiveQueue(List<Channel> channels, {this.index = 0})
    : channels = List.unmodifiable(channels) {
    if (channels.isEmpty) {
      throw ArgumentError.value(channels, 'channels', 'liste vide');
    }
    RangeError.checkValidIndex(index, channels, 'index');
  }

  final List<Channel> channels;
  final int index;

  Channel get current => channels[index];

  /// Plus d'une chaîne : le zapping a un sens.
  bool get canZap => channels.length > 1;

  /// Chaîne suivante, la première après la dernière.
  Channel get nextChannel => channels[_wrap(index + 1)];

  /// Chaîne précédente, la dernière avant la première.
  Channel get previousChannel => channels[_wrap(index - 1)];

  LiveQueue next() => LiveQueue._(channels, _wrap(index + 1));
  LiveQueue previous() => LiveQueue._(channels, _wrap(index - 1));

  LiveQueue._(this.channels, this.index);

  int _wrap(int value) => value % channels.length;
}
