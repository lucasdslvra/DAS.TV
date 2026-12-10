import 'dart:convert';
import 'dart:io';

import 'package:dastv/features/vod/data/xtream_vod_catalog.dart';
import 'package:dastv/features/vod/domain/vod_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

Uint8List _bytes(String text) => Uint8List.fromList(utf8.encode(text));
Uint8List _fixture(String name) =>
    File('test/fixtures/xtream/$name').readAsBytesSync();

void main() {
  final fetchedAt = DateTime.utc(2026, 12, 8);

  group('get_vod_streams (US06)', () {
    test('URL sans identifiants, catégorie, affiche, genres, qualité', () {
      final movies = prepareXtreamMovies(
        streams: _fixture('vod_streams.json'),
        categories: _fixture('vod_categories.json'),
      )!;
      expect(movies.map((m) => m.url), ['/movie/501.mkv', '/movie/502.mp4']);
      final phare = movies.first;
      expect(phare.category, 'Drame');
      expect(phare.poster, 'http://images.example.test/phare.jpg');
      expect(phare.year, 2024);
      expect(phare.rating, 7.4);
      expect(phare.genres, {MovieGenre.drama});
      final basse = movies.last;
      expect(basse.poster, isNull);
      expect(basse.rating, isNull);
      expect(basse.quality, VideoQuality.uhd);
      expect(basse.genres, {MovieGenre.comedy});
    });

    test('réponse qui n\'est pas une liste : null', () {
      expect(
        prepareXtreamMovies(
          streams: _bytes('{"user_info":{}}'),
          categories: _bytes('[]'),
        ),
        isNull,
      );
      expect(
        prepareXtreamMovies(
          streams: _bytes('<html>'),
          categories: _bytes('[]'),
        ),
        isNull,
      );
    });

    test('date d\'ajout en secondes, en millisecondes ou en texte', () {
      final movies = prepareXtreamMovies(
        streams: _bytes(
          '[{"stream_id": 1, "name": "Aube", "added": 1733097600},'
          '{"stream_id": 2, "name": "Brume", "added": "1733097600"},'
          '{"stream_id": 3, "name": "Cendre", "added": 1733097600000},'
          '{"stream_id": 4, "name": "Dune", "added": "2024-12-02 08:30:00"},'
          '{"stream_id": 5, "name": "Écume", "added": ""}]',
        ),
        categories: _bytes('[]'),
      )!;
      final day = DateTime.utc(2024, 12, 2);
      expect(movies.map((m) => m.addedAt), [day, day, day, day, null]);
    });

    test('extension douteuse : mp4', () {
      final movies = prepareXtreamMovies(
        streams: _bytes(
          '[{"stream_id": 9, "name": "Bleu nuit", '
          '"container_extension": "../x"}]',
        ),
        categories: _bytes('[]'),
      )!;
      expect(movies.single.url, '/movie/9.mp4');
    });
  });

  group('get_vod_info (RG10)', () {
    test('détails complets', () {
      final details = parseVodInfo(
        File('test/fixtures/xtream/vod_info.json').readAsStringSync(),
        fetchedAt: fetchedAt,
      )!;
      expect(details.director, 'Maëlle Kerjean');
      expect(details.duration, const Duration(minutes: 104));
      expect(details.updatedAt, fetchedAt);
    });

    test('durée en hh:mm:ss, fond en texte, image non http ignorée', () {
      final details = parseVodInfo(
        jsonEncode({
          'info': {
            'duration': '01:30:00',
            'backdrop_path': 'http://images.example.test/fond.jpg',
            'cover_big': 'file:///etc/passwd',
            'rating': '11',
          },
        }),
        fetchedAt: fetchedAt,
      )!;
      expect(details.duration, const Duration(minutes: 90));
      expect(details.backdrop, 'http://images.example.test/fond.jpg');
      expect(details.rating, isNull);
    });

    test('« info » vide : détails vides, datés ; réponse illisible : null', () {
      final empty = parseVodInfo('{"info": []}', fetchedAt: fetchedAt);
      expect(empty?.synopsis, isNull);
      expect(empty?.updatedAt, fetchedAt);
      expect(parseVodInfo('[]', fetchedAt: fetchedAt), isNull);
      expect(parseVodInfo('pas du JSON', fetchedAt: fetchedAt), isNull);
    });
  });
}
