import 'package:dastv/features/vod/domain/poster_url.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Affiches à la taille des grilles (US06)', () {
    test('TMDB en 600×900 ou en original : demandée en w500', () {
      expect(
        posterThumbnailUrl(
          'https://image.tmdb.org/t/p/w600_and_h900_bestv2/abc.jpg',
        ),
        'https://image.tmdb.org/t/p/w500/abc.jpg',
      );
      expect(
        posterThumbnailUrl('http://image.tmdb.org/t/p/original/abc.jpg'),
        'http://image.tmdb.org/t/p/w500/abc.jpg',
      );
    });

    test('TMDB déjà petite, autre serveur ou autre forme : inchangée', () {
      for (final url in [
        'https://image.tmdb.org/t/p/w185/abc.jpg',
        'https://image.tmdb.org/t/p/w500/abc.jpg',
        'http://images.example.test/t/p/original/abc.jpg',
        'http://images.example.test/phare.jpg',
        'https://image.tmdb.org/abc.jpg',
      ]) {
        expect(posterThumbnailUrl(url), url);
      }
    });
  });

  group('Images de fond sur un appareil faible (T11, ADR 0034)', () {
    test('TMDB d\'origine ou plus large : demandée en w1280', () {
      expect(
        backdropReducedUrl('https://image.tmdb.org/t/p/original/fond.jpg'),
        'https://image.tmdb.org/t/p/w1280/fond.jpg',
      );
    });

    test('TMDB déjà assez petite ou autre serveur : inchangée', () {
      for (final url in [
        'https://image.tmdb.org/t/p/w1280/fond.jpg',
        'https://image.tmdb.org/t/p/w780/fond.jpg',
        'http://images.example.test/t/p/original/fond.jpg',
      ]) {
        expect(backdropReducedUrl(url), url);
      }
    });
  });
}
