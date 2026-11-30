// Génère lib/core/design/tokens/verre_tokens.g.dart depuis
// docs/design/tokens.json (thème « Verre », T02).
//
//   dart run tool/gen_tokens.dart          # écrit le fichier
//   dart run tool/gen_tokens.dart --check  # échoue s'il n'est pas à jour
import 'dart:convert';
import 'dart:io';

const tokensPath = 'docs/design/tokens.json';
const outputPath = 'lib/core/design/tokens/verre_tokens.g.dart';

Future<void> main(List<String> args) async {
  final check = args.contains('--check');
  final source = File(tokensPath).readAsStringSync();
  final generated = await formatDart(generateVerreTokens(source));
  final output = File(outputPath);

  if (check) {
    final current = output.existsSync() ? output.readAsStringSync() : '';
    if (current != generated) {
      stderr.writeln(
        '$outputPath n\'est pas à jour : lancer dart run tool/gen_tokens.dart',
      );
      exitCode = 1;
      return;
    }
    stdout.writeln('$outputPath est à jour.');
    return;
  }

  output.parent.createSync(recursive: true);
  output.writeAsStringSync(generated);
  stdout.writeln('$outputPath généré.');
}

/// Formate [code] avec `dart format` (entrée standard).
Future<String> formatDart(String code) async {
  final process = await Process.start(Platform.resolvedExecutable, ['format']);
  process.stdin.write(code);
  await process.stdin.close();
  final out = process.stdout.transform(utf8.decoder).join();
  final err = process.stderr.transform(utf8.decoder).join();
  if (await process.exitCode != 0) {
    throw StateError('dart format a échoué : ${await err}');
  }
  return out;
}

/// Traduit le contenu de `tokens.json` en code Dart (non formaté).
///
/// Fonction pure : la même entrée donne toujours la même sortie.
String generateVerreTokens(String jsonSource) {
  final json = jsonDecode(jsonSource) as Map<String, dynamic>;
  final out = StringBuffer()
    ..writeln('// GÉNÉRÉ par tool/gen_tokens.dart depuis $tokensPath.')
    ..writeln(
      '// Ne pas modifier à la main : modifier tokens.json puis relancer',
    )
    ..writeln('// `dart run tool/gen_tokens.dart`.')
    ..writeln()
    ..writeln("import 'dart:ui' show Color, FontWeight, Offset;")
    ..writeln()
    ..writeln(
      "import 'package:flutter/painting.dart' show BoxShadow, TextStyle;",
    )
    ..writeln();

  _writeColors(out, json['color'] as Map<String, dynamic>);
  _writeTextStyles(out, json['type'] as Map<String, dynamic>);
  _writeLengths(
    out,
    className: 'VerreSpacing',
    doc: 'Espacements (grille de 4 px).',
    tokens: _tokens(json['spacing']),
    prefix: 'space-',
  );
  _writeLengths(
    out,
    className: 'VerreRadii',
    doc: 'Rayons des coins.',
    tokens: _tokens(json['radius']),
    prefix: 'radius-',
  );
  _writeShadows(out, _tokens(json['shadow']));
  _writeEffects(out, _tokens(json['effect']));
  return out.toString();
}

List<Map<String, dynamic>> _tokens(Object? group) =>
    ((group as Map<String, dynamic>)['tokens'] as List)
        .cast<Map<String, dynamic>>();

// ---------------------------------------------------------------- couleurs

void _writeColors(StringBuffer out, Map<String, dynamic> group) {
  final tokens = _tokens(group);
  final themes = [
    for (final theme in (group['themes'] as List).cast<Map<String, dynamic>>())
      theme['id'] as String,
  ];
  final raw = {for (final t in tokens) t['name'] as String: t['value']};

  String valueFor(String name, String theme, [Set<String> seen = const {}]) {
    if (seen.contains(name)) {
      throw FormatException('Référence circulaire sur la couleur $name');
    }
    final value = raw[name];
    if (value == null) throw FormatException('Couleur inconnue : $name');
    final text = value is Map ? value[theme] as String : value as String;
    final ref = RegExp(r'^\{([a-z0-9-]+)\}$').firstMatch(text.trim());
    if (ref != null) return valueFor(ref.group(1)!, theme, {...seen, name});
    return text;
  }

  final fields = [for (final t in tokens) t['name'] as String];
  out
    ..writeln('/// Couleurs, une instance par thème.')
    ..writeln('class VerreColors {')
    ..writeln('const VerreColors({');
  for (final f in fields) {
    out.writeln('required this.${_camel(f)},');
  }
  out.writeln('});');
  for (final t in tokens) {
    out
      ..writeln()
      ..writeln('/// ${t['usage']}')
      ..writeln('final Color ${_camel(t['name'] as String)};');
  }
  for (final theme in themes) {
    out
      ..writeln()
      ..writeln('static const VerreColors $theme = VerreColors(');
    for (final f in fields) {
      out.writeln('${_camel(f)}: ${_color(valueFor(f, theme))},');
    }
    out.writeln(');');
  }
  out
    ..writeln()
    ..writeln('/// Couleurs par nom de token (galerie, tests).')
    ..writeln('Map<String, Color> get byName => {');
  for (final f in fields) {
    out.writeln("'$f': ${_camel(f)},");
  }
  out
    ..writeln('};')
    ..writeln()
    ..writeln(
      'static VerreColors lerp(VerreColors a, VerreColors b, double t) =>',
    )
    ..writeln('VerreColors(');
  for (final f in fields) {
    final c = _camel(f);
    out.writeln('$c: Color.lerp(a.$c, b.$c, t)!,');
  }
  out
    ..writeln(');')
    ..writeln('}')
    ..writeln();
}

/// `#rrggbb` ou `rgba(r,g,b,a)` → `Color(0xAARRGGBB)`.
String _color(String css) {
  final value = css.trim();
  final hex = RegExp(r'^#([0-9a-fA-F]{6})$').firstMatch(value);
  if (hex != null) return 'Color(0xFF${hex.group(1)!.toUpperCase()})';
  final rgba = RegExp(
    r'^rgba\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*,\s*([\d.]+)\s*\)$',
  ).firstMatch(value);
  if (rgba != null) {
    final a = (double.parse(rgba.group(4)!) * 255).round();
    final parts = [
      a,
      for (var i = 1; i <= 3; i++) int.parse(rgba.group(i)!),
    ].map((v) => v.toRadixString(16).padLeft(2, '0').toUpperCase());
    return 'Color(0x${parts.join()})';
  }
  throw FormatException('Couleur non reconnue : $css');
}

// ------------------------------------------------------------ typographie

void _writeTextStyles(StringBuffer out, Map<String, dynamic> type) {
  final families = (type['families'] as Map).cast<String, String>();
  final styles = [
    for (final group in (type['groups'] as List).cast<Map<String, dynamic>>())
      for (final style
          in (group['styles'] as List).cast<Map<String, dynamic>>())
        {...style, 'family': group['family']},
  ];
  final familyNames = {
    for (final entry in families.entries)
      entry.key: entry.value.split(',').first.trim().replaceAll('"', ''),
  };

  out
    ..writeln('/// Styles de texte, communs aux deux thèmes (sans couleur).')
    ..writeln('class VerreTextStyles {')
    ..writeln('const VerreTextStyles({');
  for (final s in styles) {
    out.writeln('required this.${_camel(s['name'] as String)},');
  }
  out.writeln('});');
  for (final entry in familyNames.entries) {
    out
      ..writeln()
      ..writeln('/// Famille `${entry.key}`, embarquée dans assets/fonts/.')
      ..writeln(
        "static const String ${_camel('font-${entry.key}')} = '${entry.value}';",
      );
  }
  for (final s in styles) {
    out
      ..writeln()
      ..writeln('/// ${s['usage']}')
      ..writeln('final TextStyle ${_camel(s['name'] as String)};');
  }
  out
    ..writeln()
    ..writeln('static const VerreTextStyles standard = VerreTextStyles(');
  for (final s in styles) {
    final size = _px(s['fontSize'] as String);
    final lineHeight = _px(s['lineHeight'] as String);
    final spacing = s['letterSpacing'] as String?;
    out
      ..writeln('${_camel(s['name'] as String)}: TextStyle(')
      ..writeln("fontFamily: '${familyNames[s['family']]}',")
      ..writeln('fontSize: ${_num(size)},')
      ..writeln('height: ${_num(lineHeight / size)},')
      ..writeln('fontWeight: FontWeight.w${s['fontWeight']},');
    if (spacing != null) {
      out.writeln('letterSpacing: ${_num(_em(spacing) * size)},');
    }
    out.writeln('),');
  }
  out
    ..writeln(');')
    ..writeln()
    ..writeln('/// Styles par nom de token (galerie, tests).')
    ..writeln('Map<String, TextStyle> get byName => {');
  for (final s in styles) {
    out.writeln("'${s['name']}': ${_camel(s['name'] as String)},");
  }
  out
    ..writeln('};')
    ..writeln()
    ..writeln(
      'static VerreTextStyles lerp(VerreTextStyles a, VerreTextStyles b, double t) =>',
    )
    ..writeln('VerreTextStyles(');
  for (final s in styles) {
    final c = _camel(s['name'] as String);
    out.writeln('$c: TextStyle.lerp(a.$c, b.$c, t)!,');
  }
  out
    ..writeln(');')
    ..writeln('}')
    ..writeln();
}

// ------------------------------------------------- espacements et rayons

void _writeLengths(
  StringBuffer out, {
  required String className,
  required String doc,
  required List<Map<String, dynamic>> tokens,
  required String prefix,
}) {
  _writeConstClass(
    out,
    className: className,
    doc: doc,
    fields: [
      for (final t in tokens)
        (
          type: 'double',
          name: _short(t['name'] as String, prefix),
          usage: t['usage'] as String,
          value: _num(_px(t['value'] as String)),
        ),
    ],
  );
}

typedef _Field = ({String type, String name, String usage, String value});

/// Classe à champs finaux et instance unique `standard`, commune aux thèmes.
void _writeConstClass(
  StringBuffer out, {
  required String className,
  required String doc,
  required List<_Field> fields,
}) {
  out
    ..writeln('/// $doc')
    ..writeln('class $className {')
    ..writeln('const $className({');
  for (final f in fields) {
    out.writeln('required this.${f.name},');
  }
  out.writeln('});');
  for (final f in fields) {
    out
      ..writeln()
      ..writeln('/// ${f.usage}')
      ..writeln('final ${f.type} ${f.name};');
  }
  out
    ..writeln()
    ..writeln('static const $className standard = $className(');
  for (final f in fields) {
    out.writeln('${f.name}: ${f.value},');
  }
  out
    ..writeln(');')
    ..writeln('}')
    ..writeln();
}

// ---------------------------------------------------------------- ombres

void _writeShadows(StringBuffer out, List<Map<String, dynamic>> tokens) {
  final themes = <String>{
    for (final t in tokens)
      if (t['value'] is Map) ...(t['value'] as Map).keys.cast<String>(),
  }.toList();
  out
    ..writeln('/// Ombres, une instance par thème.')
    ..writeln('class VerreShadows {')
    ..writeln('const VerreShadows({');
  for (final t in tokens) {
    out.writeln('required this.${_short(t['name'] as String, 'shadow-')},');
  }
  out.writeln('});');
  for (final t in tokens) {
    out
      ..writeln()
      ..writeln('/// ${t['usage']}')
      ..writeln(
        'final List<BoxShadow> ${_short(t['name'] as String, 'shadow-')};',
      );
  }
  for (final theme in themes) {
    out
      ..writeln()
      ..writeln('static const VerreShadows $theme = VerreShadows(');
    for (final t in tokens) {
      final value = t['value'];
      final css = value is Map ? value[theme] as String : value as String;
      out.writeln(
        '${_short(t['name'] as String, 'shadow-')}: ${_shadowList(css)},',
      );
    }
    out.writeln(');');
  }
  out
    ..writeln()
    ..writeln(
      'static VerreShadows lerp(VerreShadows a, VerreShadows b, double t) =>',
    )
    ..writeln('VerreShadows(');
  for (final t in tokens) {
    final c = _short(t['name'] as String, 'shadow-');
    out.writeln('$c: BoxShadow.lerpList(a.$c, b.$c, t)!,');
  }
  out
    ..writeln(');')
    ..writeln('}')
    ..writeln();
}

/// `x y blur [spread] couleur, …` → `<BoxShadow>[…]`.
///
/// Le flou CSS est repris tel quel comme `blurRadius`.
String _shadowList(String css) {
  final shadows = <String>[];
  for (final part in _splitTopLevel(css)) {
    final colorStart = part.indexOf(RegExp(r'rgba\(|#'));
    if (colorStart < 0) throw FormatException('Ombre sans couleur : $part');
    final lengths = part
        .substring(0, colorStart)
        .trim()
        .split(RegExp(r'\s+'))
        .map(_px)
        .toList();
    if (lengths.length < 3 || lengths.length > 4) {
      throw FormatException('Ombre non reconnue : $part');
    }
    final spread = lengths.length == 4 ? lengths[3] : 0.0;
    shadows.add(
      'BoxShadow(color: ${_color(part.substring(colorStart))}, '
      'offset: Offset(${_num(lengths[0])}, ${_num(lengths[1])}), '
      'blurRadius: ${_num(lengths[2])}, spreadRadius: ${_num(spread)})',
    );
  }
  return '<BoxShadow>[${shadows.join(', ')}]';
}

/// Découpe sur les virgules hors parenthèses.
List<String> _splitTopLevel(String value) {
  final parts = <String>[];
  var depth = 0;
  var start = 0;
  for (var i = 0; i < value.length; i++) {
    final char = value[i];
    if (char == '(') depth++;
    if (char == ')') depth--;
    if (char == ',' && depth == 0) {
      parts.add(value.substring(start, i).trim());
      start = i + 1;
    }
  }
  parts.add(value.substring(start).trim());
  return parts;
}

// ---------------------------------------------------------------- effets

void _writeEffects(StringBuffer out, List<Map<String, dynamic>> tokens) {
  _Field field(Map<String, dynamic> t) {
    final name = _camel(t['name'] as String);
    final usage = t['usage'] as String;
    final value = (t['value'] as String).trim();
    if (value.endsWith('ms')) {
      final ms = int.parse(value.substring(0, value.length - 2));
      return (
        type: 'Duration',
        name: name,
        usage: usage,
        value: 'Duration(milliseconds: $ms)',
      );
    }
    final number = value.endsWith('px') ? _px(value) : double.parse(value);
    return (type: 'double', name: name, usage: usage, value: _num(number));
  }

  _writeConstClass(
    out,
    className: 'VerreEffects',
    doc: 'Flous, agrandissement et durée du focus.',
    fields: [for (final t in tokens) field(t)],
  );
}

// -------------------------------------------------------------- utilitaires

double _px(String value) {
  final v = value.trim();
  if (v == '0') return 0;
  if (!v.endsWith('px')) {
    throw FormatException('Longueur non reconnue : $value');
  }
  return double.parse(v.substring(0, v.length - 2));
}

double _em(String value) {
  final v = value.trim();
  if (!v.endsWith('em')) throw FormatException('Valeur em attendue : $value');
  return double.parse(v.substring(0, v.length - 2));
}

/// Écrit un double sans bruit : `24.0`, `1.1765`, `-1.19`.
String _num(double value) {
  final rounded = (value * 10000).round() / 10000;
  final text = rounded.toString();
  return text.contains('.') || text.contains('e') ? text : '$text.0';
}

/// `text-primary` → `textPrimary`.
String _camel(String name) {
  final parts = name.split('-');
  return parts.first +
      parts.skip(1).map((p) => p[0].toUpperCase() + p.substring(1)).join();
}

/// Retire le préfixe du groupe ; préfixe `s` si le nom commence par un chiffre.
String _short(String name, String prefix) {
  final rest = name.startsWith(prefix) ? name.substring(prefix.length) : name;
  final camel = _camel(rest);
  return RegExp(r'^\d').hasMatch(camel) ? 's$camel' : camel;
}
