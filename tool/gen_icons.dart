// Génère l'icône de l'application pour les 4 plateformes (T05).
//
// L'icône reprend le logo de l'app (VBrand) : pastille `inverse-bg` aux coins
// arrondis, icône lecture `inverse-text`, posée sur le fond `bg` du thème
// sombre. Couleurs lues dans docs/design/tokens.json, proportions de
// VerreMetrics (pastille 28 px, rayon 8 px, icône 16 px).
//
// Les SVG sources sont écrits dans packaging/icon/, puis convertis par
// ImageMagick (`magick`, avec le rendu SVG librsvg). Les fichiers produits
// sont versionnés : la CI ne régénère rien.
//
//   dart run tool/gen_icons.dart
import 'dart:convert';
import 'dart:io';

/// Proportions de VBrand (VerreMetrics.brandMarkSize, brandMarkRadius,
/// VIcon.sm).
const double markSize = 28;
const double markRadius = 8;
const double markGlyph = 16;

/// Part de l'icône visible occupée par la pastille.
const double markShare = 0.55;

/// Icône lecture (assets/icons/play.svg), dans une boîte de 24.
const String playPath = 'M7 5l12 7-12 7z';

/// Canevas des SVG sources.
const double canvas = 1024;

/// Plaque arrondie des variantes Windows, Linux et Android avant 8.0 :
/// marge, rayon (proportion de la plaque) et liseré `glass-border`.
const double plateInset = 48;
const double plateRadiusShare = 0.2237;
const double plateBorder = 6;

/// Variante des petites tailles Windows (24 px et moins) : plaque sans marge
/// ni liseré, pastille agrandie, pour que l'icône lecture reste lisible.
const double smallMaxSize = 24;
const double smallMarkShare = 0.74;

/// Icône adaptative Android : canevas de 108 dp dont 72 dp visibles.
const double adaptiveVisibleShare = 72 / 108;

/// Bannière Android TV et Fire TV (T11) : 320 × 180 px en xhdpi (160 × 90
/// dp), image PNG que le lanceur Fire TV attend. Pastille sur 44 % de la
/// hauteur, comme l'avant-plan de l'icône adaptative dans l'ancienne
/// bannière vectorielle.
const int bannerWidth = 320;
const int bannerHeight = 180;
const double bannerMarkShare = 0.44;

Future<void> main() async {
  final colors = _darkColors();
  final bg = colors['bg']!;
  final markBg = colors['inverse-bg']!;
  final markFg = colors['inverse-text']!;
  final border = colors['glass-border']!;

  final out = Directory('packaging/icon')..createSync(recursive: true);

  // Plein cadre, sans transparence : iOS applique son propre masque.
  final full = _svg([
    '<rect width="$canvas" height="$canvas" fill="$bg"/>',
    _mark(canvas * markShare, markBg, markFg),
  ]);

  // Plaque arrondie sur fond transparent : Windows, Linux, Android 7.
  final plate = canvas - 2 * plateInset;
  final rounded = _svg([
    '<rect x="$plateInset" y="$plateInset" width="$plate" height="$plate" '
        'rx="${plate * plateRadiusShare}" fill="$bg" '
        'stroke="$border" stroke-width="$plateBorder"/>',
    _mark(plate * markShare, markBg, markFg),
  ]);

  final small = _svg([
    '<rect width="$canvas" height="$canvas" '
        'rx="${canvas * plateRadiusShare}" fill="$bg"/>',
    _mark(canvas * smallMarkShare, markBg, markFg),
  ]);

  // Icône adaptative Android 8+ : avant-plan transparent (le fond est une
  // couleur), et version monochrome (Android 13, icônes à thème).
  final adaptiveMark = canvas * adaptiveVisibleShare * markShare;
  final foreground = _svg([_mark(adaptiveMark, markBg, markFg)]);
  final monochrome = _svg([_mark(adaptiveMark, '#ffffff', null)]);

  final sources = {
    'icon-full.svg': full,
    'icon-rounded.svg': rounded,
    'icon-small.svg': small,
    'icon-android-foreground.svg': foreground,
    'icon-android-monochrome.svg': monochrome,
  };
  sources.forEach((name, svg) {
    File('${out.path}/$name').writeAsStringSync(svg);
  });

  // iOS : chaque entrée de Contents.json, sans canal alpha.
  const ios = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
  final contents = jsonDecode(
    File('$ios/Contents.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final iosFiles = <String, int>{};
  for (final image in (contents['images'] as List).cast<Map>()) {
    final points = double.parse((image['size'] as String).split('x').first);
    final scale = int.parse((image['scale'] as String).replaceAll('x', ''));
    iosFiles[image['filename'] as String] = (points * scale).round();
  }
  for (final MapEntry(key: file, value: size) in iosFiles.entries) {
    await _png('${out.path}/icon-full.svg', '$ios/$file', size, flatten: bg);
  }

  // Android.
  const res = 'android/app/src/main/res';
  const densities = {
    'mdpi': 1.0,
    'hdpi': 1.5,
    'xhdpi': 2.0,
    'xxhdpi': 3.0,
    'xxxhdpi': 4.0,
  };
  for (final MapEntry(key: density, value: factor) in densities.entries) {
    final dir = '$res/mipmap-$density';
    await _png(
      '${out.path}/icon-rounded.svg',
      '$dir/ic_launcher.png',
      (48 * factor).round(),
    );
    for (final layer in ['foreground', 'monochrome']) {
      await _png(
        '${out.path}/icon-android-$layer.svg',
        '$dir/ic_launcher_$layer.png',
        (108 * factor).round(),
      );
    }
  }
  // Bannière TV : pastille centrée sur le fond `bg`, sans texte (T09).
  const bannerCanvasHeight = canvas * bannerHeight / bannerWidth;
  final banner =
      '<svg xmlns="http://www.w3.org/2000/svg" '
      'viewBox="0 0 $canvas $bannerCanvasHeight">\n'
      '<!-- Généré par tool/gen_icons.dart (T11). -->\n'
      '<rect width="$canvas" height="$bannerCanvasHeight" fill="$bg"/>\n'
      '<g transform="translate(0 ${(bannerCanvasHeight - canvas) / 2})">'
      '${_mark(bannerCanvasHeight * bannerMarkShare, markBg, markFg)}</g>\n'
      '</svg>\n';
  File('${out.path}/icon-tv-banner.svg').writeAsStringSync(banner);
  Directory('$res/drawable-xhdpi').createSync(recursive: true);
  await _magick([
    '-background',
    bg,
    '-density',
    '${(72 * bannerWidth / canvas * 4).ceil()}',
    '${out.path}/icon-tv-banner.svg',
    '-resize',
    '${bannerWidth}x$bannerHeight!',
    '-alpha',
    'remove',
    '-alpha',
    'off',
    '-depth',
    '8',
    '-strip',
    '-define',
    'png:exclude-chunks=date,time',
    'PNG24:$res/drawable-xhdpi/tv_banner.png',
  ]);

  Directory('$res/mipmap-anydpi-v26').createSync(recursive: true);
  File('$res/mipmap-anydpi-v26/ic_launcher.xml').writeAsStringSync('''
<?xml version="1.0" encoding="utf-8"?>
<!-- Généré par tool/gen_icons.dart (T05). -->
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />
</adaptive-icon>
''');
  File('$res/values/ic_launcher_background.xml').writeAsStringSync('''
<?xml version="1.0" encoding="utf-8"?>
<!-- Généré par tool/gen_icons.dart (T05) : token `bg` du thème sombre. -->
<resources>
    <color name="ic_launcher_background">$bg</color>
</resources>
''');

  // Windows : un .ico à plusieurs tailles.
  final tmp = Directory.systemTemp.createTempSync('dastv_icons');
  final icoSizes = [16, 20, 24, 32, 40, 48, 64, 256];
  final icoPngs = <String>[];
  for (final size in icoSizes) {
    final png = '${tmp.path}/$size.png';
    final source = size <= smallMaxSize ? 'icon-small.svg' : 'icon-rounded.svg';
    await _png('${out.path}/$source', png, size);
    icoPngs.add(png);
  }
  await _magick([...icoPngs, 'windows/runner/resources/app_icon.ico']);
  tmp.deleteSync(recursive: true);

  // Linux : AppImage et fichier .desktop.
  await _png('${out.path}/icon-rounded.svg', 'packaging/linux/dastv.png', 512);

  stdout.writeln(
    'Icônes générées : ${iosFiles.length} iOS, '
    '${densities.length * 3} Android et la bannière TV, Windows (${icoSizes.length} tailles), '
    'Linux.',
  );
}

/// Couleurs du thème sombre, d'après docs/design/tokens.json.
Map<String, String> _darkColors() {
  final tokens = jsonDecode(
    File('docs/design/tokens.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final colors = <String, String>{};
  final color = tokens['color'] as Map<String, dynamic>;
  for (final token in (color['tokens'] as List).cast<Map>()) {
    final value = token['value'];
    colors[token['name'] as String] = value is Map
        ? value['dark'] as String
        : value as String;
  }
  return colors;
}

/// Pastille de VBrand, de côté [size], centrée sur le canevas. Sans
/// [glyphColor], l'icône lecture est découpée dans la pastille (monochrome).
String _mark(double size, String fill, String? glyphColor) {
  final origin = (canvas - size) / 2;
  final radius = size * markRadius / markSize;
  final glyph = size * markGlyph / markSize;
  final glyphOrigin = origin + (size - glyph) / 2;
  final scale = glyph / 24;
  final play = 'transform="translate($glyphOrigin $glyphOrigin) scale($scale)"';
  if (glyphColor == null) {
    return '<mask id="cut"><rect width="$canvas" height="$canvas" '
        'fill="#fff"/><path d="$playPath" fill="#000" $play/></mask>'
        '<rect x="$origin" y="$origin" width="$size" height="$size" '
        'rx="$radius" fill="$fill" mask="url(#cut)"/>';
  }
  return '<rect x="$origin" y="$origin" width="$size" height="$size" '
      'rx="$radius" fill="$fill"/>'
      '<path d="$playPath" fill="$glyphColor" $play/>';
}

String _svg(List<String> elements) =>
    '<svg xmlns="http://www.w3.org/2000/svg" '
    'viewBox="0 0 $canvas $canvas">\n'
    '<!-- Généré par tool/gen_icons.dart (T05). -->\n'
    '${elements.join('\n')}\n'
    '</svg>\n';

/// Convertit [svg] en PNG carré de [size] px, sans métadonnées (sortie
/// reproductible). Avec [flatten], le canal alpha est retiré sur ce fond.
Future<void> _png(String svg, String png, int size, {String? flatten}) =>
    _magick([
      '-background',
      flatten ?? 'none',
      '-density',
      '${(72 * size / canvas * 4).ceil()}',
      svg,
      '-resize',
      '${size}x$size',
      if (flatten != null) ...['-alpha', 'remove', '-alpha', 'off'],
      '-depth',
      '8',
      '-strip',
      '-define',
      'png:exclude-chunks=date,time',
      // Sans alpha : RVB 8 bits (iOS), jamais une palette.
      if (flatten != null) 'PNG24:$png' else png,
    ]);

Future<void> _magick(List<String> args) async {
  final result = await Process.run('magick', args);
  if (result.exitCode != 0) {
    stderr.writeln(result.stderr);
    exit(result.exitCode);
  }
}
