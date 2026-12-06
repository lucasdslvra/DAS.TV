import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Déclare la licence d'Inter (SIL OFL 1.1), embarquée dans assets/fonts/,
/// pour la page des licences.
void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(const ['Inter'], text);
  });
}

/// Bibliothèque native embarquée par media_kit, que `showLicensePage` ne
/// voit pas (ADR 0010).
@immutable
final class NativeLibrary {
  const NativeLibrary(this.name, this.license, this.assets);

  /// Nom affiché dans la page des licences.
  final String name;

  /// Identifiant SPDX de la licence.
  final String license;

  /// Textes de licence, dans `assets/licenses/`.
  final List<String> assets;
}

/// Sources exactes des binaires livrés par `media_kit_libs_video` 1.0.7
/// (relevé de l'ADR 0010).
const String _binarySources = '''
Binaries supplied by media_kit (media_kit_libs_video 1.0.7). Corresponding sources and build scripts:
- Android: https://github.com/media-kit/libmpv-android-video-build (v1.1.7)
- iOS: https://github.com/media-kit/libmpv-darwin-build (v0.6.0)
- Windows: https://github.com/media-kit/libmpv-win32-video-build (2023-09-24)
- Linux: the system libmpv is used, under the licence of the distribution package.
libmpv is a separate, replaceable library: it is never linked statically into dastv.''';

/// mpv, FFmpeg et les dépendances des variantes « default » (ADR 0010).
const List<NativeLibrary> nativeLibraries = [
  NativeLibrary('mpv', 'LGPL-2.1-or-later', ['lgpl-2.1.txt']),
  NativeLibrary('FFmpeg', 'LGPL-3.0-or-later', ['lgpl-3.0.txt', 'gpl-3.0.txt']),
  NativeLibrary('libass', 'ISC', ['libass.txt']),
  NativeLibrary('freetype', 'FTL', ['freetype.txt']),
  NativeLibrary('fribidi', 'LGPL-2.1-or-later', ['lgpl-2.1.txt']),
  NativeLibrary('harfbuzz', 'MIT', ['harfbuzz.txt']),
  NativeLibrary('libpng', 'Libpng-2.0', ['libpng.txt']),
  NativeLibrary('uchardet', 'MPL-1.1', ['uchardet.txt']),
  NativeLibrary('mbedtls', 'Apache-2.0', ['mbedtls.txt']),
  NativeLibrary('dav1d', 'BSD-2-Clause', ['dav1d.txt']),
  NativeLibrary('libxml2', 'MIT', ['libxml2.txt']),
];

/// Enregistre dans [LicenseRegistry] les licences de [nativeLibraries],
/// précédées de la licence retenue et des liens vers les sources des
/// binaires.
void registerNativeLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final library in nativeLibraries) {
      final texts = [
        for (final asset in library.assets)
          await rootBundle.loadString('assets/licenses/$asset'),
      ];
      yield LicenseEntryWithLineBreaks(
        [library.name],
        [
          'SPDX-License-Identifier: ${library.license}',
          _binarySources,
          ...texts,
        ].join('\n\n'),
      );
    }
  });
}
