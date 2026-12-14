import 'package:media_kit/media_kit.dart' as mk;
import 'package:media_kit_video/media_kit_video.dart';

import '../domain/player_service.dart';
import 'engine_player_service.dart';
import 'media_kit_engine.dart';
import 'wakelock.dart';

/// Charge libmpv. À appeler une fois au démarrage, avant tout lecteur.
void initPlayerEngine() => mk.MediaKit.ensureInitialized();

/// [PlayerService] media_kit, avec reconnexion et wakelock.
final class MediaKitPlayerService extends EnginePlayerService {
  MediaKitPlayerService._(MediaKitEngine engine)
    : videoController = engine.videoController,
      diagnostics = engine.diagnostics,
      super(engine: engine, wakelock: const WakelockPlusWakelock());

  final VideoController videoController;

  /// Journal mpv masqué, pour le diagnostic des tests d'intégration.
  final Stream<String> diagnostics;
}

/// Crée un lecteur media_kit. [verboseLog] et [lowEnd] : voir
/// [MediaKitEngine].
MediaKitPlayerService createMediaKitPlayerService({
  bool verboseLog = false,
  bool lowEnd = false,
}) => MediaKitPlayerService._(
  MediaKitEngine(verboseLog: verboseLog, lowEnd: lowEnd),
);
