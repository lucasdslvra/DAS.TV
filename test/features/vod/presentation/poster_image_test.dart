import 'package:dastv/core/network/image_disk_cache.dart';
import 'package:dastv/core/network/network_client.dart';
import 'package:dastv/core/network/network_provider.dart';
import 'package:dastv/core/utils/low_end_device.dart';
import 'package:dastv/features/vod/presentation/vod_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const backdrop = 'https://image.tmdb.org/t/p/original/fond.jpg';

  String? requested(bool lowEnd, {bool full = true}) {
    final client = NetworkClient(defaultHeaders: () => const SourceHeaders());
    addTearDown(client.close);
    final container = ProviderContainer(
      overrides: [
        posterCacheProvider.overrideWithValue(
          ImageDiskCache(
            client: client,
            directory: () => throw UnimplementedError(),
          ),
        ),
        lowEndDeviceProvider.overrideWithValue(lowEnd),
      ],
    );
    addTearDown(container.dispose);
    final image = container.read(posterImageProvider)(backdrop, full: full);
    return (image as CachedDiskImage?)?.url;
  }

  test('fond d\'une fiche : original, sauf sur un appareil faible (T11)', () {
    expect(requested(false), backdrop);
    expect(requested(true), 'https://image.tmdb.org/t/p/w1280/fond.jpg');
  });

  test('affiches des grilles : w500 partout', () {
    for (final lowEnd in [false, true]) {
      expect(
        requested(lowEnd, full: false),
        'https://image.tmdb.org/t/p/w500/fond.jpg',
      );
    }
  });
}
