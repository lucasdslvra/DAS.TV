import 'package:dastv/features/vod/domain/vod_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Qualité (badges 4K, FHD, HD, SD)', () {
    test('lue dans le titre ou la catégorie', () {
      expect(VideoQuality.fromText('Basse saison 4K'), VideoQuality.uhd);
      expect(VideoQuality.fromText('Quai Ouest [UHD]'), VideoQuality.uhd);
      expect(VideoQuality.fromText('FILMS FHD'), VideoQuality.fhd);
      expect(VideoQuality.fromText('Le Dernier Phare 1080p'), VideoQuality.fhd);
      expect(VideoQuality.fromText('Bleu nuit HD'), VideoQuality.hd);
      expect(VideoQuality.fromText('Bleu nuit'), isNull);
      // Un mot qui contient « hd » n'est pas un badge.
      expect(VideoQuality.fromText('Shdow'), isNull);
    });

    test('déduite de la hauteur de la vidéo', () {
      expect(VideoQuality.fromHeight(2160), VideoQuality.uhd);
      expect(VideoQuality.fromHeight(1080), VideoQuality.fhd);
      expect(VideoQuality.fromHeight(720), VideoQuality.hd);
      expect(VideoQuality.fromHeight(480), VideoQuality.sd);
      expect(VideoQuality.fromHeight(null), isNull);
    });

    test('libellés', () {
      expect(VideoQuality.values.map((q) => q.label), [
        '4K',
        'FHD',
        'HD',
        'SD',
      ]);
    });
  });

  group('Genres (filtre Genre)', () {
    test('mots-clés français et anglais, accents ignorés', () {
      expect(MovieGenre.parse('Drame, Comédie'), {
        MovieGenre.drama,
        MovieGenre.comedy,
      });
      expect(MovieGenre.parse('Science-Fiction / Thriller'), {
        MovieGenre.scienceFiction,
        MovieGenre.thriller,
      });
      expect(MovieGenre.parse('VOD | Horror'), {MovieGenre.horror});
      expect(MovieGenre.parse(null), isEmpty);
    });

    test('encodés pour le filtre LIKE, puis relus', () {
      final stored = MovieGenre.encode([MovieGenre.drama, MovieGenre.war]);
      expect(stored, ',drama,war,');
      expect(MovieGenre.decode(stored), {MovieGenre.drama, MovieGenre.war});
      expect(MovieGenre.encode(const []), isNull);
    });
  });

  test('année en fin de titre', () {
    expect(yearFromTitle('Le Dernier Phare (2024)'), 2024);
    expect(yearFromTitle('Quai Ouest - 2019'), 2019);
    expect(yearFromTitle('Remise 1000'), isNull);
    expect(yearFromTitle('2046'), isNull);
  });

  test('badge Nouveau : sorti depuis un mois au plus', () {
    final now = DateTime.utc(2026, 12, 8);
    Movie released(DateTime? at) => Movie(
      id: 1,
      sourceId: 1,
      streamUrl: 'http://vod.example.test/movie/1.mp4',
      title: 'Le Dernier Phare',
      releasedAt: at,
    );
    expect(released(DateTime.utc(2026, 11, 20)).isNewAt(now), isTrue);
    expect(released(DateTime.utc(2026, 11, 7)).isNewAt(now), isTrue);
    expect(released(DateTime.utc(2026, 11, 6)).isNewAt(now), isFalse);
    expect(released(DateTime.utc(2027)).isNewAt(now), isFalse);
    expect(released(null).isNewAt(now), isFalse);
  });

  test('requête : recherche dès le 2e caractère, égalité', () {
    expect(const MovieQuery(search: 'e').isSearching, isFalse);
    expect(const MovieQuery(search: 'ét').isSearching, isTrue);
    expect(
      const MovieQuery(genre: MovieGenre.drama),
      const MovieQuery().copyWith(genre: () => MovieGenre.drama),
    );
  });
}
