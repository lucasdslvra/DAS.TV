import '../../channels/domain/channel.dart';
import 'programme.dart';

/// Programme trouvé par la recherche, avec sa chaîne (US04, US16).
final class ProgrammeMatch {
  const ProgrammeMatch({required this.channel, required this.programme});

  final Channel channel;
  final Programme programme;
}

/// Guide des programmes en base (US04).
///
/// Une chaîne est reliée à son guide par [Channel.guideId], recalculé à
/// chaque import (RG3, ADR 0025). Tous les horaires sont en UTC.
abstract interface class EpgRepository {
  /// Programmes de la chaîne du guide [guideId] qui chevauchent
  /// [`from`, `to`[, triés par début.
  Stream<List<Programme>> watchProgrammes(
    int guideId, {
    required DateTime from,
    required DateTime to,
  });

  /// Programme en cours à [now] et suivants, au plus [limit], triés par
  /// début.
  Stream<List<Programme>> watchUpcoming(
    int guideId, {
    required DateTime now,
    int limit = 3,
  });

  /// Vrai si au moins une chaîne d'une source active a un guide.
  Stream<bool> watchHasGuide();

  /// Programmes en cours ou à venir à [now] dont le titre contient
  /// [query] (sans tenir compte de la casse ni des accents), des chaînes
  /// des sources actives, par début puis ordre des playlists ; au plus
  /// [limit].
  Stream<List<ProgrammeMatch>> watchSearch(
    String query, {
    required DateTime now,
    int limit = 30,
  });

  /// Purge RG5 : retire les programmes hors de la veille, du jour et des
  /// 2 jours suivants, vus à [now].
  Future<void> purge(DateTime now);
}
