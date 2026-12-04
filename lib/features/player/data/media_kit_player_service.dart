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
      super(engine: engine, wakelock: const WakelockPlusWakelock());

  final VideoController videoController;
}

/// Crée un lecteur media_kit.
PlayerService createMediaKitPlayerService() =>
    MediaKitPlayerService._(MediaKitEngine());
