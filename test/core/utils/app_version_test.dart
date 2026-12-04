import 'dart:io';

import 'package:dastv/core/utils/app_version.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('appVersion suit la version de pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version:\s*([0-9.]+)',
      multiLine: true,
    ).firstMatch(pubspec)!.group(1);
    expect(appVersion, version);
  });

  test('User-Agent par défaut « dastv/<version> »', () {
    expect(defaultUserAgent, 'dastv/$appVersion');
  });
}
