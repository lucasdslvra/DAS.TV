import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:xml/xml.dart';

/// Manifeste Android : lanceur TV, bannière, matériel facultatif (T09).
void main() {
  final manifest = XmlDocument.parse(
    File('android/app/src/main/AndroidManifest.xml').readAsStringSync(),
  );
  String? attr(XmlElement element, String name) => element.getAttribute(
    name,
    namespaceUri: 'http://schemas.android.com/apk/res/android',
  );

  test('l\'activité apparaît dans le lanceur Android TV et Fire TV', () {
    final categories = manifest
        .findAllElements('category')
        .map((c) => attr(c, 'name'))
        .toList();
    expect(categories, contains('android.intent.category.LAUNCHER'));
    expect(categories, contains('android.intent.category.LEANBACK_LAUNCHER'));
  });

  test('l\'application a une bannière TV', () {
    final application = manifest.findAllElements('application').single;
    expect(attr(application, 'banner'), '@drawable/tv_banner');
    expect(
      File('android/app/src/main/res/drawable/tv_banner.xml').existsSync(),
      isTrue,
    );
  });

  test('leanback et écran tactile facultatifs : un seul APK', () {
    final features = {
      for (final feature in manifest.findAllElements('uses-feature'))
        attr(feature, 'name'): attr(feature, 'required'),
    };
    expect(features['android.software.leanback'], 'false');
    expect(features['android.hardware.touchscreen'], 'false');
  });
}
