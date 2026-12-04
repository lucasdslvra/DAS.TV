import 'package:flutter/widgets.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../domain/player_service.dart';
import 'media_kit_player_service.dart';

/// Surface vidéo media_kit d'un [PlayerService] créé par
/// [createMediaKitPlayerService].
///
/// Sans contrôles (les écrans dessinent les leurs) et sans wakelock propre :
/// `PlayerService` le gère.
class MediaKitVideoView extends StatelessWidget {
  const MediaKitVideoView({required this.service, super.key});

  final PlayerService service;

  @override
  Widget build(BuildContext context) {
    final controller = (service as MediaKitPlayerService).videoController;
    return Video(
      controller: controller,
      controls: NoVideoControls,
      wakelock: false,
    );
  }
}
