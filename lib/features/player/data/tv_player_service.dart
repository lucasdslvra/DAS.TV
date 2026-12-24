import 'engine_player_service.dart';
import 'exo_engine.dart';
import 'fallback_engine.dart';
import 'media_kit_engine.dart';
import 'media_kit_player_service.dart';
import 'player_stats.dart';
import 'wakelock.dart';

/// Version d'essai TV (T12, ADR 0035), compilée avec
/// `DASTV_ESSAI=true flutter build apk --dart-define=DASTV_ESSAI=true`.
const bool tvPlayerTrial = bool.fromEnvironment('DASTV_ESSAI');

/// Lecteur de la version d'essai TV : ExoPlayer, et mpv pour les formats
/// qu'ExoPlayer ne lit pas sur l'appareil.
final class TvPlayerService extends EnginePlayerService {
  TvPlayerService._(this.engine, this.exo)
    : super(engine: engine, wakelock: const WakelockPlusWakelock());

  final FallbackEngine engine;
  final ExoEngine exo;

  /// Mesures du moteur en cours.
  Future<PlayerStats> stats() async {
    final exoStats = await exo.stats();
    return switch (engine.active.value) {
      final MediaKitEngine mpv => (await mpv.stats()).withMemory(
        exoStats.memoryMb,
      ),
      _ => exoStats,
    };
  }
}

/// Crée le lecteur de la version d'essai TV. libmpv n'est chargée que si un
/// flux en a besoin.
TvPlayerService createTvPlayerService({bool lowEnd = false}) {
  final exo = ExoEngine(lowEnd: lowEnd);
  return TvPlayerService._(
    FallbackEngine(
      primary: exo,
      createSecondary: () {
        initPlayerEngine();
        return MediaKitEngine(lowEnd: lowEnd);
      },
    ),
    exo,
  );
}
