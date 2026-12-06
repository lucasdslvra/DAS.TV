import 'package:dastv/core/utils/name_normalizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('normalizeName', () {
    test('minuscules, sans accents, espaces regroupés (T07)', () {
      expect(normalizeName('  Découverte   HD '), 'decouverte hd');
      expect(normalizeName('ÉTÉ Ça Œuvre Straße'), 'ete ca oeuvre strasse');
      expect(normalizeName('Canal Nord 42'), 'canal nord 42');
    });

    test('insensible à la casse : majuscules et minuscules se rejoignent '
        '(US03)', () {
      expect(normalizeName('CANAL NORD'), normalizeName('canal nord'));
      expect(normalizeName('AtLaS InFo'), 'atlas info');
    });

    test(
      'lettres latines d\'Europe centrale, du Nord et de Turquie (US03)',
      () {
        expect(normalizeName('Kanal Güneş'), 'kanal gunes');
        expect(normalizeName('Știri Țară Ţ'), 'stiri tara t');
        expect(normalizeName('Hőség Űr'), 'hoseg ur');
        expect(normalizeName('Řeka Ůvoz Ěčko'), 'reka uvoz ecko');
        expect(normalizeName('Đakovo Ðor Þing'), 'dakovo dor thing');
        expect(normalizeName('Ilık İstanbul'), 'ilik istanbul');
      },
    );

    test('accents combinants retirés (noms décomposés, US03)', () {
      // « e » + U+0301 : forme décomposée de « é ».
      expect(normalizeName('Te\u0301le\u0301'), 'tele');
      expect(normalizeName('Te\u0301le\u0301'), normalizeName('Télé'));
    });

    test('ponctuation, chiffres et autres écritures conservés', () {
      expect(normalizeName('Ciné Club+'), 'cine club+');
      expect(normalizeName('Μουσική 24'), 'μουσική 24');
    });
  });

  group('findNormalizedMatch (US16)', () {
    String? found(String name, String query) {
      final match = findNormalizedMatch(name, query);
      return match == null ? null : name.substring(match.$1, match.$2);
    }

    test('partie trouvée, casse et accents ignorés', () {
      expect(found('Canal Nord HD', 'nord'), 'Nord');
      expect(found('Découverte HD', 'DECOU'), 'Décou');
      expect(found('ÉTÉ SPORT', 'ete'), 'ÉTÉ');
      expect(found('Eurosport', 'sport'), 'sport');
    });

    test('longueur changée par la normalisation', () {
      expect(found('Straße Nord', 'sse n'), 'ße N');
      expect(found('Straße Nord', 'as'), 'aß');
      expect(found('Œuvre TV', 'oeu'), 'Œu');
      expect(found('Œuvre TV', 'eu'), 'Œu');
    });

    test('accents combinants gardés avec leur lettre', () {
      const name = 'Télé Atlas';
      expect(found(name, 'tele'), 'Télé');
      expect(found(name, 'te'), 'Té');
      expect(found(name, 'atlas'), 'Atlas');
    });

    test('espaces regroupés et espaces de bord', () {
      expect(found('  Horizon    Sport ', 'horizon sport'), 'Horizon    Sport');
      expect(found('Horizon Sport', '  horizon   '), 'Horizon');
    });

    test('rien de trouvé, saisie vide', () {
      expect(findNormalizedMatch('Canal Nord', 'sud'), isNull);
      expect(findNormalizedMatch('Canal Nord', '   '), isNull);
    });

    test('même texte que normalizeName', () {
      for (final name in [
        'Kanal Güneş',
        'Ilık İstanbul',
        'Straße  Œuvre',
        'Télé Atlas',
      ]) {
        expect(found(name, normalizeName(name)), isNotNull, reason: name);
      }
    });
  });
}
