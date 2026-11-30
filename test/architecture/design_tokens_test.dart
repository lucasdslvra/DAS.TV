import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Seuls ces dossiers déclarent des valeurs de design brutes : les tokens
/// générés, le thème et les dimensions des composants (ADR 0006).
const _allowed = [
  'lib/core/design/tokens/',
  'lib/core/design/theme/',
  'lib/core/l10n/generated/',
];

/// Valeurs en dur interdites ailleurs (CLAUDE.md, « Règles design »).
final _forbidden = <String, RegExp>{
  'couleur littérale': RegExp(r'\bColor\(\s*0x|\bColor\.from(?:ARGB|RGBO)\('),
  'palette Material': RegExp(r'\bColors\.'),
  'taille de texte littérale': RegExp(r'\bfontSize:\s*\d'),
  'rayon littéral': RegExp(r'\b(?:BorderRadius|Radius)\.circular\(\s*\d'),
  'flou littéral': RegExp(r'\b(?:blurRadius|sigmaX|sigmaY):\s*\d'),
};

/// Renvoie les infractions de [source] (une par ligne fautive).
List<String> hardcodedDesignValues(String source) => [
  for (final (index, line) in source.split('\n').indexed)
    for (final MapEntry(key: label, value: pattern) in _forbidden.entries)
      if (!line.trimLeft().startsWith('//') && pattern.hasMatch(line))
        '${index + 1}: $label : ${line.trim()}',
];

void main() {
  group('Aucune valeur de design en dur (T02)', () {
    test('détecte couleurs, tailles, rayons et flous littéraux', () {
      const source = '''
final a = Color(0xFF0A0A0C);
final b = Colors.white;
final c = TextStyle(fontSize: 17);
final d = BorderRadius.circular(16);
final e = BoxShadow(blurRadius: 30);
final f = Color.fromRGBO(0, 0, 0, 1);
// Color(0xFF000000) en commentaire : toléré.
final g = verre.colors.bg;
''';
      expect(hardcodedDesignValues(source), hasLength(6));
    });

    test('lib/ passe par context.verre hors tokens et thème', () {
      final offenders = <String>[];
      for (final file in Directory('lib').listSync(recursive: true)) {
        if (file is! File || !file.path.endsWith('.dart')) continue;
        final path = file.path.replaceAll(r'\', '/');
        if (_allowed.any(path.startsWith)) continue;
        for (final hit in hardcodedDesignValues(file.readAsStringSync())) {
          offenders.add('$path:$hit');
        }
      }
      expect(offenders, isEmpty, reason: offenders.join('\n'));
    });
  });
}
