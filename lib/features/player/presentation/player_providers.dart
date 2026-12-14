import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/picture_in_picture.dart';
import '../domain/player_service.dart';
import '../domain/screen_mode.dart';

/// Surface vidéo d'un lecteur, fournie par `app/` (la présentation
/// n'importe pas `data/`).
typedef PlayerVideoViewBuilder = Widget Function(
  BuildContext context,
  PlayerService service,
);

Never _notWired(String name) => throw UnimplementedError(
  '$name : fourni par appProviderOverrides (app/providers.dart).',
);

/// Lecteur unique de l'app : l'aperçu PC et le plein écran le partagent,
/// la lecture continue d'un mode à l'autre. Libéré avec le provider.
final playerServiceProvider = Provider<PlayerService>(
  (ref) => _notWired('playerServiceProvider'),
);

/// Surface vidéo du [playerServiceProvider].
final playerVideoViewProvider = Provider<PlayerVideoViewBuilder>(
  (ref) => _notWired('playerVideoViewProvider'),
);

/// Plein écran du système (fenêtre PC, paysage forcé sur mobile).
final screenModeProvider = Provider<ScreenMode>(
  (ref) => _notWired('screenModeProvider'),
);

/// Vignette du système pendant la lecture (Android, T10). Aucune ailleurs.
final pictureInPictureProvider = Provider<PictureInPicture>(
  (ref) => const NoPictureInPicture(),
);
