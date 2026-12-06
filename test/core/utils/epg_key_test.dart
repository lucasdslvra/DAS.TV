import 'package:dastv/core/utils/epg_key.dart';
import 'package:flutter_test/flutter_test.dart';

/// Clé de rapprochement RG3 (US04, décision du 30/11/2026).
void main() {
  test('minuscules, sans accents, sans ponctuation ni espaces', () {
    expect(epgNameKey('Canal Nord'), 'canalnord');
    expect(epgNameKey('  CANAL   NORD '), 'canalnord');
    expect(epgNameKey('Canal-Nord'), 'canalnord');
    expect(epgNameKey('Découverte'), 'decouverte');
    expect(epgNameKey('Atlas Info.'), 'atlasinfo');
  });

  test('mentions de qualité retirées : HD, FHD, SD, UHD, 4K, 1080p, 720p, '
      'HEVC', () {
    for (final name in [
      'Canal Nord HD',
      'Canal Nord FHD',
      'Canal Nord SD',
      'Canal Nord UHD',
      'Canal Nord 4K',
      'Canal Nord 1080p',
      'Canal Nord 720P',
      'Canal Nord HEVC',
      'Canal Nord (HD)',
      'Canal Nord HD 1080p',
    ]) {
      expect(epgNameKey(name), 'canalnord', reason: name);
    }
  });

  test('une mention dans un mot n\'est pas retirée', () {
    expect(epgNameKey('Shdtv'), 'shdtv');
    expect(epgNameKey('Méridien SD2'), 'meridiensd2');
  });

  test('« + » gardé : chaîne décalée distincte', () {
    expect(epgNameKey('Canal Nord +1'), 'canalnord+1');
    expect(epgNameKey('Ciné Club+'), 'cineclub+');
    expect(epgNameKey('Canal Nord +1'), isNot(epgNameKey('Canal Nord')));
  });

  test('nom vide ou fait de mentions de qualité : pas de clé', () {
    expect(epgNameKey(''), isNull);
    expect(epgNameKey('  '), isNull);
    expect(epgNameKey('HD'), isNull);
    expect(epgNameKey('- 4K -'), isNull);
  });
}
