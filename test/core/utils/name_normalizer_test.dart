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
}
