import 'package:dastv/core/utils/app_version.dart';
import 'package:dastv/features/settings/domain/app_release.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppVersion (US17)', () {
    test('lit X.Y.Z, avec ou sans « v », suffixe et build', () {
      expect(AppVersion.parse('1.2.3'), const AppVersion(1, 2, 3));
      expect(AppVersion.parse('v1.2.3'), const AppVersion(1, 2, 3));
      expect(AppVersion.parse(' v10.0.42 ').toString(), '10.0.42');
      expect(AppVersion.parse('v1.0.0-rc3').prerelease, ['rc3']);
      expect(AppVersion.parse('1.0.0-rc.1').prerelease, ['rc', '1']);
      expect(AppVersion.parse('1.0.0+2'), const AppVersion(1, 0, 0));
      expect(AppVersion.parse('v1.0.0-rc3').toString(), '1.0.0-rc3');
    });

    test('version de l\'app lisible', () {
      expect(AppVersion.tryParse(appVersion), isNotNull);
    });

    test('refuse ce qui n\'est pas une version', () {
      for (final text in [
        '',
        'v1',
        '1.2',
        '1.2.3.4',
        'version-1.2.3',
        '01.2.3',
        '1.2.3-',
        '1.2.3-rc..1',
        '1.2.3/../../evil',
        'latest',
      ]) {
        expect(AppVersion.tryParse(text), isNull, reason: text);
      }
      expect(() => AppVersion.parse('nightly'), throwsFormatException);
    });

    test('ordre semver', () {
      final ordered = [
        '0.9.9',
        '1.0.0-alpha',
        '1.0.0-alpha.1',
        '1.0.0-alpha.beta',
        '1.0.0-beta.2',
        '1.0.0-beta.11',
        '1.0.0-rc1',
        '1.0.0-rc3',
        '1.0.0',
        '1.0.1',
        '1.1.0',
        '1.10.0',
        '2.0.0',
      ].map(AppVersion.parse).toList();
      for (var i = 0; i < ordered.length - 1; i++) {
        expect(ordered[i + 1] > ordered[i], isTrue, reason: '${ordered[i]}');
        expect(ordered[i] > ordered[i + 1], isFalse, reason: '${ordered[i]}');
      }
      expect(
        AppVersion.parse('1.0.0').compareTo(AppVersion.parse('v1.0.0+9')),
        0,
      );
      expect(AppVersion.parse('1.0.0') > AppVersion.parse('1.0.0-rc3'), isTrue);
    });
  });
}
