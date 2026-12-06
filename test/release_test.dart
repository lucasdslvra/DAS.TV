import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dastv/app/licenses.dart';
import 'package:dastv/core/design/theme/verre_metrics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../tool/gen_icons.dart' as icons;

/// Publication des releases (T05, ADR 0022) : le workflow ne se teste pas
/// dans `flutter test`, on vérifie ici ce qui peut l'être sans GitHub. Le
/// reste se vérifie sur le tag de prérelease (docs/us/T05-release-github.md).

final _workflow = File('.github/workflows/release.yml').readAsStringSync();
final _header = File('packaging/third_party_notices_header.txt')
    .readAsStringSync();

/// Blocs des jobs de release.yml, par nom (indentation de deux espaces sous
/// `jobs:`).
Map<String, String> _jobs() {
  final jobs = <String, StringBuffer>{};
  String? current;
  var inJobs = false;
  for (final line in _workflow.split('\n')) {
    if (line == 'jobs:') {
      inJobs = true;
      continue;
    }
    if (!inJobs) continue;
    final match = RegExp(r'^  ([a-z0-9-]+):$').firstMatch(line);
    if (match != null) {
      current = match.group(1);
      jobs[current!] = StringBuffer();
    } else if (current != null) {
      jobs[current]!.writeln(line);
    }
  }
  return jobs.map((name, body) => MapEntry(name, body.toString()));
}

final _jobsByName = _jobs();

/// Version d'un paquet dans pubspec.lock.
String _lockedVersion(String package) {
  final lock = File('pubspec.lock').readAsStringSync();
  final match = RegExp(
    '^  $package:\\n(?:    .*\\n)*?    version: "([^"]+)"',
    multiLine: true,
  ).firstMatch(lock);
  expect(match, isNotNull, reason: package);
  return match!.group(1)!;
}

void main() {
  group('release.yml', () {
    final jobs = _jobsByName;

    test('se déclenche sur un tag v* et à la main, sans publier à la main', () {
      expect(_workflow, contains("tags: ['v*']"));
      expect(_workflow, contains('workflow_dispatch:'));
      expect(jobs['publish'], contains("if: github.event_name == 'push'"));
    });

    test('construit les 4 plateformes en parallèle puis une release', () {
      const builds = [
        'android',
        'windows',
        'linux-appimage',
        'linux-tarball',
        'ios',
      ];
      expect(jobs.keys, containsAll([...builds, 'check', 'publish']));
      for (final build in builds) {
        expect(jobs[build], contains('needs: check'), reason: build);
      }
      expect(jobs['publish'], contains('needs: [check, ${builds.join(', ')}]'));
      expect(jobs['publish'], contains('gh release create'));
      expect(jobs['publish'], contains('--prerelease'));
      expect(jobs['linux-appimage'], contains('container: ubuntu:22.04'));
      expect(jobs['linux-tarball'], contains('runs-on: ubuntu-24.04'));
      expect(jobs['windows'], contains('runs-on: windows-latest'));
      expect(jobs['ios'], contains('runs-on: macos-latest'));
    });

    test('vérifie que le tag porte la version de pubspec.yaml', () {
      expect(jobs['check'], contains('pubspec.yaml'));
      expect(jobs['check'], contains(r'"${version%%-*}" != "$pubspec"'));
    });

    test('Android : APK par ABI et AAB signés, jamais avec la clé debug', () {
      final android = jobs['android']!;
      expect(android, contains('flutter build apk --release --split-per-abi'));
      expect(android, contains('flutter build appbundle --release'));
      expect(android, contains('apksigner'));
      expect(android, contains('CN=Android Debug'));
      for (final abi in ['arm64-v8a', 'armeabi-v7a', 'x86_64']) {
        expect(android, contains(abi));
      }
      final gradle = File('android/app/build.gradle.kts').readAsStringSync();
      for (final variable in [
        'DASTV_KEYSTORE_PATH',
        'DASTV_KEYSTORE_PASSWORD',
        'DASTV_KEY_ALIAS',
        'DASTV_KEY_PASSWORD',
      ]) {
        expect(gradle, contains(variable));
        expect(android, contains('$variable:'));
      }
    });

    test('Windows : installeur Inno Setup et ZIP, runtime Visual C++', () {
      final windows = jobs['windows']!;
      expect(windows, contains('packaging\\windows\\dastv.iss'));
      expect(windows, contains('Compress-Archive'));
      expect(windows, contains('vcruntime140.dll'));
      final iss = File('packaging/windows/dastv.iss').readAsStringSync();
      expect(iss, contains('AppId={{23000097-3933-45FD-B408-17698C4EDB44}'));
      expect(iss, contains('PrivilegesRequired=lowest'));
    });

    test('Linux : AppImage, tar.gz et sommes SHA-256', () {
      expect(jobs['linux-appimage'], contains('build_appimage.sh'));
      expect(jobs['linux-tarball'], contains('tar -C staging -czf'));
      expect(jobs['publish'], contains('sha256sum -- * >SHA256SUMS.txt'));
    });

    test('iOS : IPA non signée, dossier Payload zippé', () {
      expect(
        jobs['ios'],
        contains('flutter build ios --release --no-codesign'),
      );
      expect(jobs['ios'], contains('Payload'));
    });

    test('aucun secret hors du job android, ni dans un journal', () {
      jobs.forEach((name, body) {
        if (name != 'android') {
          expect(body, isNot(contains('secrets.')), reason: name);
        }
      });
      // Le code seulement : l'en-tête du workflow cite `set -x` pour
      // l'interdire.
      final code = _workflow
          .split('\n')
          .where((line) => !line.trimLeft().startsWith('#'))
          .join('\n');
      expect(code, isNot(contains('set -x')));
      expect(code, isNot(matches(RegExp(r'echo .*\$\{?(DASTV_)?KEY'))));
      expect(code, isNot(contains('cat "\$RUNNER_TEMP/dastv-release')));
      expect(
        jobs['android'],
        contains('rm -f "\$RUNNER_TEMP/dastv-release.jks"'),
      );
      // Seul le job de publication peut écrire dans le dépôt.
      expect(_workflow, contains('permissions:\n  contents: read'));
      expect('contents: write'.allMatches(_workflow), hasLength(1));
      expect(jobs['publish'], contains('contents: write'));
      final gitignore = File('android/.gitignore').readAsStringSync();
      expect(gitignore, contains('key.properties'));
      expect(gitignore, contains('**/*.jks'));
    });

    test('les fichiers annoncés dans les notes sont ceux produits', () {
      final notes = File('packaging/release_notes.md').readAsStringSync();
      final iss = File('packaging/windows/dastv.iss').readAsStringSync();
      final appImage = File('packaging/linux/build_appimage.sh')
          .readAsStringSync();
      final sources = File('packaging/linux/collect_sources.sh')
          .readAsStringSync();
      // Nom annoncé dans les notes → nom produit, et où.
      final files = {
        'android-arm64-v8a.apk': (
          _workflow,
          r'dastv-$VERSION-android-$abi.apk',
        ),
        'windows-x64-setup.exe': (iss, 'dastv-{#AppVersion}-windows-x64-setup'),
        'windows-x64.zip': (_workflow, r'dastv-$env:VERSION-windows-x64'),
        'linux-x86_64.AppImage': (
          appImage,
          r'dastv-$version-linux-x86_64.AppImage',
        ),
        'linux-x86_64.tar.gz': (_workflow, r'dastv-$VERSION-linux-x86_64'),
        'ios-unsigned.ipa': (_workflow, r'dastv-$VERSION-ios-unsigned.ipa'),
        'linux-sources.tar.gz': (sources, r'dastv-$version-linux-sources'),
      };
      files.forEach((announced, produced) {
        expect(notes, contains('dastv-@VERSION@-$announced'));
        expect(produced.$1, contains(produced.$2), reason: announced);
      });
      expect(_workflow, contains(r'dastv-$VERSION-android.aab'));
    });
  });

  group('mentions tierces', () {
    test('citent des textes de licence qui existent', () {
      final cited = RegExp(r'([a-z0-9.-]+\.txt)')
          .allMatches(_header)
          .map((m) => m.group(1)!)
          .toSet();
      cited.removeAll(['bundled-libraries.txt']);
      expect(cited, isNotEmpty);
      for (final text in cited) {
        final exists =
            File('assets/licenses/$text').existsSync() ||
            File('assets/fonts/$text').existsSync();
        expect(exists, isTrue, reason: text);
      }
      for (final library in nativeLibraries) {
        expect(_header, contains(library.name), reason: library.name);
        for (final asset in library.assets) {
          expect(_header, contains(asset), reason: asset);
        }
      }
    });

    test('citent les versions des binaires libmpv de pubspec.lock', () {
      // Une montée de version fait échouer ce test : refaire le relevé de
      // l'ADR 0010 sur les nouveaux binaires, puis mettre à jour l'en-tête
      // des mentions et lib/app/licenses.dart.
      for (final package in [
        'media_kit_libs_video',
        'media_kit_libs_android_video',
        'media_kit_libs_ios_video',
        'media_kit_libs_windows_video',
      ]) {
        final version = _lockedVersion(package);
        expect(_header, contains('$package $version'), reason: package);
      }
      final licenses = File('lib/app/licenses.dart').readAsStringSync();
      expect(
        licenses,
        contains(
          'media_kit_libs_video ${_lockedVersion('media_kit_libs_video')}',
        ),
      );
      for (final source in [
        'libmpv-android-video-build/releases/tag/v1.1.7',
        'libmpv-darwin-build/releases/tag/v0.6.0',
        'libmpv-win32-video-build/releases/tag/2023-09-24',
      ]) {
        expect(_header, contains(source));
      }
    });

    test(
      'notices.sh assemble l\'en-tête et tous les textes de licence',
      () async {
        final out = File(
          '${Directory.systemTemp.createTempSync('dastv_notices').path}'
          '/THIRD_PARTY_NOTICES.txt',
        );
        final result = await Process.run('bash', [
          'packaging/notices.sh',
          out.path,
        ]);
        expect(result.exitCode, 0, reason: '${result.stderr}');
        final notices = out.readAsStringSync();
        expect(notices, startsWith(_header));
        final texts = [
          ...Directory('assets/licenses').listSync().whereType<File>(),
          File('assets/fonts/OFL.txt'),
        ];
        for (final text in texts) {
          expect(notices, contains(text.readAsStringSync()), reason: text.path);
        }
        expect(notices, contains('GNU LESSER GENERAL PUBLIC LICENSE'));
        expect(notices, contains('Version 2.1, February 1999'));
        expect(notices, contains('Version 3, 29 June 2007'));
      },
      skip: Platform.isWindows ? 'bash absent' : false,
    );
  });

  group('AppImage', () {
    test('joint le texte GPL-2.0 et les sources des bibliothèques', () {
      final gpl2 = File('assets/licenses/gpl-2.0.txt').readAsStringSync();
      expect(gpl2, contains('GNU GENERAL PUBLIC LICENSE'));
      expect(gpl2, contains('Version 2, June 1991'));
      expect(_header, contains('GPL-2.0-or-later'));
      expect(_header, contains('linux-sources.tar.gz'));
      final script = File('packaging/linux/build_appimage.sh')
          .readAsStringSync();
      expect(script, contains('Version 2, June 1991'));
      expect(script, contains('bundled-libraries.txt'));
      expect(script, contains('check_native_licenses.sh" gpl'));
      expect(_jobsByName['linux-appimage'], contains('collect_sources.sh'));
    });

    Set<String> libraries(String file) =>
        File(file)
            .readAsLinesSync()
            .map((line) => line.split('#').first.trim())
            .where((line) => line.isNotEmpty)
            .toSet();

    test('n\'embarque ni glibc, ni pilotes graphiques, ni libstdc++', () {
      final excluded = libraries('packaging/linux/excludelist');
      expect(
        excluded,
        containsAll([
          'libc.so.6',
          'libstdc++.so.6',
          'libGL.so.1',
          'libEGL.so.1',
          'libva.so.2',
        ]),
      );
      // Chargeurs requis au démarrage par FFmpeg et libplacebo : embarqués.
      for (final loader in ['libvdpau.so.1', 'libvulkan.so.1']) {
        expect(excluded, isNot(contains(loader)));
      }
    });

    test('embarque libjpeg.so.8, absente de Fedora et Debian', () {
      final included = libraries('packaging/linux/includelist');
      expect(included, contains('libjpeg.so.8'));
      expect(
        included.intersection(libraries('packaging/linux/excludelist')),
        isEmpty,
      );
    });
  });

  test('le relevé de licence couvre Android, iOS et Windows', () {
    final publish = _jobsByName['publish']!;
    expect(publish, contains(r'"$check" lgpl "Android $abi"'));
    expect(publish, contains(r'"$check" lgpl Windows'));
    expect(publish, contains(r'"$check" lgpl iOS'));
    final check = File('packaging/check_native_licenses.sh').readAsStringSync();
    expect(check, contains('-Dgpl=false'));
    expect(check, contains('--enable-nonfree'));
  });

  test('le README donne la licence MIT et renvoie aux licences LGPL', () {
    final readme = File('README.md').readAsStringSync();
    final licence = readme.substring(readme.indexOf('## Licence'));
    expect(licence, contains('licence MIT'));
    expect(licence, contains('LGPL'));
    expect(licence, contains('AppImage'));
    expect(licence, contains('GPL-2.0'));
    expect(licence, contains('THIRD_PARTY_NOTICES.txt'));
  });

  group('icône de l\'application', () {
    const res = 'android/app/src/main/res';
    const ios = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';

    test('reprend les proportions du logo VBrand', () {
      expect(icons.markSize, VerreMetrics.brandMarkSize);
      expect(icons.markRadius, VerreMetrics.brandMarkRadius);
      expect(icons.markGlyph, VerreMetrics.iconSm);
      final play = File('assets/icons/play.svg').readAsStringSync();
      expect(play, contains('d="${icons.playPath}"'));
    });

    test('prend ses couleurs dans le thème sombre', () {
      final tokens = jsonDecode(
        File('docs/design/tokens.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      String dark(String name) {
        final color = tokens['color'] as Map<String, dynamic>;
        final token = (color['tokens'] as List)
            .cast<Map<String, dynamic>>()
            .firstWhere((t) => t['name'] == name);
        return (token['value'] as Map<String, dynamic>)['dark'] as String;
      }

      final full = File('packaging/icon/icon-full.svg').readAsStringSync();
      expect(full, contains('fill="${dark('bg')}"'));
      expect(full, contains('fill="${dark('inverse-bg')}"'));
      expect(full, contains('fill="${dark('inverse-text')}"'));
      final background = File('$res/values/ic_launcher_background.xml')
          .readAsStringSync();
      expect(background, contains('>${dark('bg')}<'));
    });

    testWidgets('remplace l\'icône Flutter par défaut', (tester) async {
      // Icône iOS 1024 : fond `bg` au coin, pastille `inverse-bg`, icône
      // lecture `inverse-text` au centre.
      final pixels = await tester.runAsync(() async {
        final codec = await ui.instantiateImageCodec(
          File('$ios/Icon-App-1024x1024@1x.png').readAsBytesSync(),
        );
        final image = (await codec.getNextFrame()).image;
        return image.toByteData(format: ui.ImageByteFormat.rawRgba);
      });
      String hex(int x, int y) {
        final offset = (y * 1024 + x) * 4;
        return '#${[for (var i = 0; i < 3; i++) pixels!.getUint8(offset + i)].map((c) => c.toRadixString(16).padLeft(2, '0')).join()}';
      }

      expect(hex(8, 8), '#0a0a0c');
      expect(hex(300, 512), '#f5f5f7');
      expect(hex(512, 512), '#0a0a0c');
    });

    test('Android : icône classique, adaptative et monochrome', () {
      const densities = {
        'mdpi': 1,
        'hdpi': 1.5,
        'xhdpi': 2,
        'xxhdpi': 3,
        'xxxhdpi': 4,
      };
      densities.forEach((density, factor) {
        final dir = '$res/mipmap-$density';
        expect(_pngSize('$dir/ic_launcher.png'), (48 * factor).round());
        for (final layer in ['foreground', 'monochrome']) {
          expect(
            _pngSize('$dir/ic_launcher_$layer.png'),
            (108 * factor).round(),
          );
        }
      });
      final adaptive = File('$res/mipmap-anydpi-v26/ic_launcher.xml')
          .readAsStringSync();
      expect(adaptive, contains('@color/ic_launcher_background'));
      expect(adaptive, contains('@mipmap/ic_launcher_foreground'));
      expect(adaptive, contains('@mipmap/ic_launcher_monochrome'));
    });

    test('iOS : toutes les tailles, sans transparence', () {
      final contents = jsonDecode(
        File('$ios/Contents.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      for (final image in (contents['images'] as List).cast<Map>()) {
        final points = double.parse((image['size'] as String).split('x')[0]);
        final scale = int.parse((image['scale'] as String)[0]);
        final file = '$ios/${image['filename']}';
        expect(_pngSize(file), (points * scale).round(), reason: file);
        // Type de couleur PNG 2 : RVB sans alpha (refusé par iOS sinon).
        expect(File(file).readAsBytesSync()[25], 2, reason: file);
      }
    });

    test('Windows et Linux : .ico et PNG de l\'AppImage', () {
      final ico = File('windows/runner/resources/app_icon.ico');
      final bytes = ico.readAsBytesSync();
      expect(bytes.sublist(0, 4), [0, 0, 1, 0]);
      expect(bytes[4], 8, reason: '16 à 256 px');
      expect(_pngSize('packaging/linux/dastv.png'), 512);
      expect(
        File('packaging/linux/build_appimage.sh').readAsStringSync(),
        contains(r'cp "$here/dastv.png"'),
      );
    });
  });
}

/// Côté d'une image PNG carrée (en-tête IHDR).
int _pngSize(String path) {
  final bytes = File(path).readAsBytesSync();
  final data = ByteData.sublistView(bytes);
  final width = data.getUint32(16);
  expect(data.getUint32(20), width, reason: '$path non carré');
  return width;
}
