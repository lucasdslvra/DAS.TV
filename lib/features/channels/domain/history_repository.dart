import 'channel.dart';

/// Nombre d'entrées gardées dans l'historique de lecture (US02).
const int maxHistoryEntries = 50;

/// Historique des chaînes live regardées (table `history`).
///
/// Une ligne par chaîne, sur la clé stable [ChannelKey] : regarder de nouveau
/// une chaîne met à jour sa date au lieu de la dupliquer. Au-delà de
/// [maxHistoryEntries], les plus anciennes sont retirées. L'affichage relève
/// de US12, l'Accueil (US14) et la TV (US10) s'en servent.
abstract interface class HistoryRepository {
  /// Note que [key] a été regardée à [at] (UTC).
  Future<void> recordView(ChannelKey key, {required DateTime at});

  /// Dernière chaîne regardée parmi les sources actives (hero de l'Accueil,
  /// US14) ; `null` si aucune. Une entrée dont la chaîne a disparu ou dont
  /// la source est désactivée est ignorée : la précédente prend sa place.
  Stream<Channel?> watchLastWatched();
}
