import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _read(String path) => File(path).readAsStringSync();

void main() {
  group('Android : HTTP en clair (T03)', () {
    final manifest = _read('android/app/src/main/AndroidManifest.xml');

    test('permission INTERNET dans le manifeste principal', () {
      expect(
        manifest,
        contains(
          '<uses-permission android:name="android.permission.INTERNET" />',
        ),
      );
    });

    test('network_security_config autorise le HTTP en clair', () {
      expect(
        manifest,
        contains(
          'android:networkSecurityConfig="@xml/network_security_config"',
        ),
      );
      final config = _read(
        'android/app/src/main/res/xml/network_security_config.xml',
      );
      expect(
        config,
        matches(RegExp(r'<base-config\s+cleartextTrafficPermitted="true"')),
      );
    });

    test('pas de sauvegarde ni de transfert des données de l\'app (T04)', () {
      expect(manifest, contains('android:allowBackup="false"'));
      expect(manifest, contains('android:fullBackupContent="false"'));
      expect(
        manifest,
        contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
      );
      final rules = _read(
        'android/app/src/main/res/xml/data_extraction_rules.xml',
      );
      for (final section in ['cloud-backup', 'device-transfer']) {
        final body = RegExp(
          '<$section>(.*?)</$section>',
          dotAll: true,
        ).firstMatch(rules)!.group(1)!;
        for (final domain in ['root', 'file', 'database', 'sharedpref']) {
          expect(
            body,
            contains('<exclude domain="$domain" />'),
            reason: '$section : $domain',
          );
        }
      }
    });

    test('minSdk : celui de Flutter (24), au-dessus du minimum media_kit', () {
      final gradle = _read('android/app/build.gradle.kts');
      expect(gradle, contains('minSdk = flutter.minSdkVersion'));
    });
  });

  test('iOS : exception ATS dans Info.plist (T03)', () {
    final plist = _read('ios/Runner/Info.plist').replaceAll(RegExp(r'\s'), '');
    expect(
      plist,
      contains(
        '<key>NSAppTransportSecurity</key><dict>'
        '<key>NSAllowsArbitraryLoads</key><true/></dict>',
      ),
    );
  });
}
