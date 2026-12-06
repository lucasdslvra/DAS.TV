import 'package:dastv/app/licenses.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Licences des bibliothèques natives (ADR 0010)', () {
    late List<LicenseEntry> entries;

    setUpAll(() async {
      LicenseRegistry.reset();
      registerNativeLicenses();
      entries = await LicenseRegistry.licenses.toList();
    });

    tearDownAll(LicenseRegistry.reset);

    String textOf(String package) => entries
        .firstWhere((entry) => entry.packages.contains(package))
        .paragraphs
        .map((paragraph) => paragraph.text)
        .join('\n');

    test('mpv, FFmpeg et leurs dépendances sont enregistrés', () {
      expect(entries.expand((entry) => entry.packages).toSet(), {
        'mpv',
        'FFmpeg',
        'libass',
        'freetype',
        'fribidi',
        'harfbuzz',
        'libpng',
        'uchardet',
        'mbedtls',
        'dav1d',
        'libxml2',
      });
    });

    test('mpv sous LGPL-2.1, FFmpeg sous LGPL-3.0', () {
      final mpv = textOf('mpv');
      expect(mpv, contains('SPDX-License-Identifier: LGPL-2.1-or-later'));
      expect(mpv, contains('GNU LESSER GENERAL PUBLIC LICENSE'));
      expect(mpv, contains('Version 2.1, February 1999'));

      final ffmpeg = textOf('FFmpeg');
      expect(ffmpeg, contains('SPDX-License-Identifier: LGPL-3.0-or-later'));
      expect(ffmpeg, contains('Version 3, 29 June 2007'));
    });

    test('chaque texte cite les sources exactes des binaires', () {
      for (final library in nativeLibraries) {
        final text = textOf(library.name);
        expect(text, contains('libmpv-android-video-build (v1.1.7)'));
        expect(text, contains('libmpv-darwin-build (v0.6.0)'));
        expect(text, contains('libmpv-win32-video-build (2023-09-24)'));
      }
    });

    test('textes des dépendances', () {
      expect(textOf('libass'), contains('ISC License'));
      expect(textOf('freetype'), contains('The FreeType Project LICENSE'));
      expect(textOf('harfbuzz'), contains('Old MIT'));
      expect(textOf('libpng'), contains('PNG Reference Library License'));
      expect(textOf('uchardet'), contains('MOZILLA PUBLIC LICENSE'));
      expect(textOf('mbedtls'), contains('Apache'));
      expect(textOf('dav1d'), contains('VideoLAN and dav1d authors'));
    });
  });
}
