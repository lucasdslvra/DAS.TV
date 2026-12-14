import 'package:dastv/core/design/layout/tv_detection.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  /// `MainActivity` simulée : répond [answer] à `isTelevision`.
  void answer(Object? Function() answer) {
    messenger.setMockMethodCallHandler(deviceChannel, (call) async {
      expect(call.method, 'isTelevision');
      return answer();
    });
    addTearDown(() => messenger.setMockMethodCallHandler(deviceChannel, null));
  }

  group('Détection Android TV et Fire TV (T09)', () {
    test('Android TV ou Fire TV : TV', () async {
      answer(() => true);
      expect(
        await detectTelevision(platform: TargetPlatform.android, forced: ''),
        isTrue,
      );
    });

    test('téléphone ou tablette Android : pas une TV', () async {
      answer(() => false);
      expect(
        await detectTelevision(platform: TargetPlatform.android, forced: ''),
        isFalse,
      );
    });

    test('canal absent ou en erreur : pas une TV', () async {
      answer(() => throw PlatformException(code: 'boom'));
      expect(
        await detectTelevision(platform: TargetPlatform.android, forced: ''),
        isFalse,
      );
      messenger.setMockMethodCallHandler(deviceChannel, null);
      expect(
        await detectTelevision(platform: TargetPlatform.android, forced: ''),
        isFalse,
      );
    });

    test('PC et iOS : jamais une TV, sans appeler le canal', () async {
      answer(() => fail('canal appelé hors Android'));
      for (final platform in [
        TargetPlatform.linux,
        TargetPlatform.windows,
        TargetPlatform.iOS,
      ]) {
        expect(await detectTelevision(platform: platform, forced: ''), isFalse);
      }
    });

    test('DASTV_FORM_FACTOR=tv force la TV sur PC', () async {
      expect(
        await detectTelevision(platform: TargetPlatform.linux, forced: 'tv'),
        isTrue,
      );
    });
  });

  group('Appareil faible (T11, ADR 0034)', () {
    void answerLowEnd(Object? Function() answer) {
      messenger.setMockMethodCallHandler(deviceChannel, (call) async {
        expect(call.method, 'isLowEndDevice');
        return answer();
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(deviceChannel, null),
      );
    }

    test('Fire TV Stick à 1 Go : faible', () async {
      answerLowEnd(() => true);
      expect(
        await detectLowEndDevice(
          platform: TargetPlatform.android,
          forced: false,
        ),
        isTrue,
      );
    });

    test('appareil Android ordinaire : pas faible', () async {
      answerLowEnd(() => false);
      expect(
        await detectLowEndDevice(
          platform: TargetPlatform.android,
          forced: false,
        ),
        isFalse,
      );
    });

    test('canal en erreur ou absent : pas faible', () async {
      answerLowEnd(() => throw PlatformException(code: 'boom'));
      expect(
        await detectLowEndDevice(
          platform: TargetPlatform.android,
          forced: false,
        ),
        isFalse,
      );
      messenger.setMockMethodCallHandler(deviceChannel, null);
      expect(
        await detectLowEndDevice(
          platform: TargetPlatform.android,
          forced: false,
        ),
        isFalse,
      );
    });

    test('PC et iOS : jamais faibles, sauf DASTV_LOW_END=true', () async {
      answerLowEnd(() => fail('canal appelé hors Android'));
      for (final platform in [TargetPlatform.linux, TargetPlatform.iOS]) {
        expect(
          await detectLowEndDevice(platform: platform, forced: false),
          isFalse,
        );
      }
      expect(
        await detectLowEndDevice(platform: TargetPlatform.linux, forced: true),
        isTrue,
      );
    });
  });
}
