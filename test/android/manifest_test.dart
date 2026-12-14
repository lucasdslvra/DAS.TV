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

  test('l\'application a une bannière TV en PNG de 320 × 180 px (T11)', () {
    final application = manifest.findAllElements('application').single;
    expect(attr(application, 'banner'), '@drawable/tv_banner');
    // Le lanceur Fire TV attend une image : plus de bannière vectorielle.
    expect(
      File('android/app/src/main/res/drawable/tv_banner.xml').existsSync(),
      isFalse,
    );
    final png = File('android/app/src/main/res/drawable-xhdpi/tv_banner.png')
        .readAsBytesSync();
    // En-tête IHDR : largeur et hauteur en gros-boutiste.
    int read32(int offset) =>
        (png[offset] << 24) |
        (png[offset + 1] << 16) |
        (png[offset + 2] << 8) |
        png[offset + 3];
    expect(png.sublist(1, 4), 'PNG'.codeUnits);
    expect((read32(16), read32(20)), (320, 180));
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
