import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/gen_tokens.dart';

/// Supprime ce que `dart format` peut changer : espaces et virgules finales.
String _normalize(String code) => code
    .replaceAll(RegExp(r'\s+'), '')
    .replaceAllMapped(RegExp(r',([)\]}])'), (m) => m.group(1)!);

void main() {
  final fixture = File('test/fixtures/tokens_min.json').readAsStringSync();

  group('Génération des tokens (T02)', () {
    test('la même entrée donne toujours la même sortie', () {
      expect(generateVerreTokens(fixture), generateVerreTokens(fixture));
    });

    test('convertit #hex et rgba() en Color ARGB', () {
      final code = generateVerreTokens(fixture);
      expect(code, contains('bg: Color(0xFF0A0A0C)'));
      expect(code, contains('bg: Color(0xFFF5F5F7)'));
      // 0.12 × 255 = 30.6 → 31 = 0x1F
      expect(code, contains('glassBorder: Color(0x1FFFFFFF)'));
      // Valeur unique : identique dans les deux thèmes.
      expect('onMedia: Color(0xFFFFFFFF)'.allMatches(code), hasLength(2));
    });

    test('résout les références {token} dans chaque thème', () {
      final code = generateVerreTokens(fixture);
      expect(code, contains('progressFill: Color(0xFF0A0A0C)'));
      expect(code, contains('progressFill: Color(0xFFF5F5F7)'));
    });

    test('traduit taille, interligne, graisse et espacement en em', () {
      final code = _normalize(generateVerreTokens(fixture));
      expect(
        code,
        contains(
          "title1:TextStyle(fontFamily:'Inter',fontSize:34.0,"
          'height:1.1765,fontWeight:FontWeight.w800,letterSpacing:-1.02)',
        ),
      );
      expect(
        code,
        contains(
          "body:TextStyle(fontFamily:'Inter',fontSize:17.0,"
          'height:1.5294,fontWeight:FontWeight.w400)',
        ),
      );
      expect(code, contains("staticconstStringfontSans='Inter';"));
    });

    test('nomme espacements et rayons sans préfixe', () {
      final code = _normalize(generateVerreTokens(fixture));
      expect(code, contains('s1:4.0'));
      expect(code, contains('tv:96.0'));
      expect(code, contains('full:999.0'));
    });

    test('traduit les ombres CSS, anneau compris', () {
      final code = _normalize(generateVerreTokens(fixture));
      expect(
        code,
        contains(
          'BoxShadow(color:Color(0x8C000000),offset:Offset(0.0,24.0),'
          'blurRadius:48.0,spreadRadius:0.0)',
        ),
      );
      expect(
        code,
        contains(
          'BoxShadow(color:Color(0x2EFFFFFF),offset:Offset(0.0,0.0),'
          'blurRadius:0.0,spreadRadius:1.0)',
        ),
      );
    });

    test('traduit flous, échelle et durées', () {
      final code = _normalize(generateVerreTokens(fixture));
      expect(code, contains('blurGlass:24.0'));
      expect(code, contains('focusScale:1.05'));
      expect(code, contains('durationFocus:Duration(milliseconds:200)'));
    });

    test('refuse une couleur inconnue', () {
      final broken = fixture.replaceFirst('#0a0a0c', 'bleu');
      expect(() => generateVerreTokens(broken), throwsFormatException);
    });

    test('le fichier généré correspond à docs/design/tokens.json', () {
      final tokens = File(tokensPath).readAsStringSync();
      final generated = File(outputPath).readAsStringSync();
      expect(
        _normalize(generated),
        _normalize(generateVerreTokens(tokens)),
        reason: 'Lancer dart run tool/gen_tokens.dart',
      );
    });
  });
}
