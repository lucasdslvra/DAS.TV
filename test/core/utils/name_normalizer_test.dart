import 'package:dastv/core/utils/name_normalizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('normalizeName (T07)', () {
    test('minuscules, sans accents, espaces regroupés', () {
      expect(normalizeName('  Découverte   HD '), 'decouverte hd');
      expect(normalizeName('ÉTÉ Ça Œuvre Straße'), 'ete ca oeuvre strasse');
      expect(normalizeName('Canal Nord 42'), 'canal nord 42');
    });
  });
}
