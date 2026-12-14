import 'dart:async';

import 'package:flutter/services.dart';

import '../domain/picture_in_picture.dart';

/// Canal de `MainActivity` pour la vignette (T10).
const MethodChannel pictureInPictureChannel = MethodChannel('dastv/pip');

/// [PictureInPicture] d'Android 8 et plus, par le canal `dastv/pip` de
/// `MainActivity` : `setAutoEnter` arme la vignette, l'activité renvoie
/// `changed` (`active`, `dismissed`) à chaque entrée ou sortie.
final class AndroidPictureInPicture implements PictureInPicture {
  AndroidPictureInPicture([this._channel = pictureInPictureChannel]) {
    _channel.setMethodCallHandler(_onCall);
  }

  final MethodChannel _channel;
  final _events = StreamController<PictureInPictureEvent>.broadcast();

  Future<void> _onCall(MethodCall call) async {
    if (call.method != 'changed') return;
    final args = (call.arguments as Map?) ?? const {};
    final active = args['active'] == true;
    final dismissed = args['dismissed'] == true;
    _events.add(
      active
          ? PictureInPictureEvent.entered
          : dismissed
          ? PictureInPictureEvent.dismissed
          : PictureInPictureEvent.exited,
    );
  }

  @override
  Stream<PictureInPictureEvent> get events => _events.stream;

  @override
  Future<void> setAutoEnter(bool enabled) async {
    try {
      await _channel.invokeMethod<void>('setAutoEnter', {'enabled': enabled});
    } on PlatformException {
      // Vignette refusée par le système : la lecture continue sans.
    } on MissingPluginException {
      // Activité sans le canal (tests, ancienne version).
    }
  }

  /// Libère le flux d'événements.
  Future<void> dispose() {
    _channel.setMethodCallHandler(null);
    return _events.close();
  }
}
