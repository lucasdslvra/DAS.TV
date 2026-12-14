import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/layout/form_factor.dart';
import '../domain/picture_in_picture.dart';
import 'player_providers.dart';

/// Vignette (picture in picture) d'un écran de lecteur (T10).
///
/// L'écran arme la vignette pendant la lecture, hors TV : quitter l'app
/// réduit alors la vidéo dans une vignette du système. Dans la vignette,
/// l'écran n'affiche que la vidéo ([inPictureInPicture]). Fermer la vignette
/// appelle [onPictureInPictureDismissed].
mixin PlayerPictureInPicture<T extends ConsumerStatefulWidget>
    on ConsumerState<T> {
  late final PictureInPicture _pip;
  StreamSubscription<PictureInPictureEvent>? _pipEvents;
  bool _pipArmed = false;

  /// La lecture est dans la vignette : seule la vidéo s'affiche.
  bool inPictureInPicture = false;

  /// La vignette a été fermée par l'utilisateur.
  void onPictureInPictureDismissed();

  /// À appeler dans `initState`.
  void initPictureInPicture() {
    _pip = ref.read(pictureInPictureProvider);
    _pipEvents = _pip.events.listen(_onPictureInPictureEvent);
  }

  /// Arme la vignette si [playing], hors TV ; la désarme sinon. Sans effet
  /// si rien ne change.
  void armPictureInPicture({required bool playing}) {
    final enabled = playing && FormFactor.of(context) != FormFactor.tv;
    if (enabled == _pipArmed) return;
    _pipArmed = enabled;
    unawaited(_pip.setAutoEnter(enabled));
  }

  void _onPictureInPictureEvent(PictureInPictureEvent event) {
    if (!mounted) return;
    setState(() => inPictureInPicture = event == PictureInPictureEvent.entered);
    if (event == PictureInPictureEvent.dismissed) {
      onPictureInPictureDismissed();
    }
  }

  /// À appeler dans `dispose`.
  void disposePictureInPicture() {
    unawaited(_pipEvents?.cancel());
    if (_pipArmed) unawaited(_pip.setAutoEnter(false));
  }
}
