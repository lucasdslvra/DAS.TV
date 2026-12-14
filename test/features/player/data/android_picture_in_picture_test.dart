import 'package:dastv/features/player/data/android_picture_in_picture.dart';
import 'package:dastv/features/player/domain/picture_in_picture.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('dastv/pip-test');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  Future<void> fromActivity(Map<String, Object> args) =>
      messenger.handlePlatformMessage(
        channel.name,
        const StandardMethodCodec().encodeMethodCall(
          MethodCall('changed', args),
        ),
        (_) {},
      );

  test('setAutoEnter passe l\'état armé à l\'activité', () async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return null;
    });
    final pip = AndroidPictureInPicture(channel);
    addTearDown(pip.dispose);
    await pip.setAutoEnter(true);
    await pip.setAutoEnter(false);
    expect(calls.map((c) => c.method), ['setAutoEnter', 'setAutoEnter']);
    expect(calls.map((c) => (c.arguments as Map)['enabled']), [true, false]);
  });

  test('sans canal côté Android : aucune erreur', () async {
    final pip = AndroidPictureInPicture(channel);
    addTearDown(pip.dispose);
    await expectLater(pip.setAutoEnter(true), completes);
  });

  test('entrée, sortie et fermeture de la vignette', () async {
    final pip = AndroidPictureInPicture(channel);
    addTearDown(pip.dispose);
    final events = <PictureInPictureEvent>[];
    pip.events.listen(events.add);

    await fromActivity({'active': true, 'dismissed': false});
    await fromActivity({'active': false, 'dismissed': false});
    await fromActivity({'active': true, 'dismissed': false});
    await fromActivity({'active': false, 'dismissed': true});
    await Future<void>.delayed(Duration.zero);
    expect(events, [
      PictureInPictureEvent.entered,
      PictureInPictureEvent.exited,
      PictureInPictureEvent.entered,
      PictureInPictureEvent.dismissed,
    ]);
  });
}
