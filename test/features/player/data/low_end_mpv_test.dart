import 'package:dastv/features/player/data/media_kit_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('appareil faible (T11) : mémoire tampon plafonnée, profil rapide', () {
    // mpv garde par défaut jusqu'à 150 Mio devant et 50 Mio derrière.
    expect(lowEndMpvProperties['demuxer-max-bytes'], '32MiB');
    expect(lowEndMpvProperties['demuxer-max-back-bytes'], '8MiB');
    // Profil `fast` de mpv : mise à l'échelle bilinéaire, sans dithering.
    expect(lowEndMpvProperties['scale'], 'bilinear');
    expect(lowEndMpvProperties['dscale'], 'bilinear');
    expect(lowEndMpvProperties['dither'], 'no');
  });
}
