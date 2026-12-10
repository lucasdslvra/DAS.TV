import 'dart:convert';

import 'package:dastv/features/sources/domain/m3u_classifier.dart';
import 'package:dastv/features/sources/domain/playlist_entry.dart';
import 'package:dastv/features/vod/data/series_entry.dart';
import 'package:dastv/features/vod/data/xtream_vod_catalog.dart';
import 'package:dastv/features/vod/domain/movie_metadata.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

Uint8List _bytes(String text) => Uint8List.fromList(utf8.encode(text));

PlaylistEntry _entry(String name, {String? group, String? logo, int? id}) =>
    PlaylistEntry(
      name: name,
      url: 'http://vod.example.test/series/${id ?? name.hashCode.abs()}.mkv',
      kind: PlaylistEntryKind.episode,
      group: group,
      logo: logo,
    );

void main() {
  group('splitEpisodeName (RG8)', () {
    test('motif S01E02 : série, saison, épisode, titre', () {
      final split = splitEpisodeName('Kilomètre 0 S01E04 - La frontière')!;
      expect(split.series, 'Kilomètre 0');
      expect(split.season, 1);
      expect(split.episode, 4);
      expect(split.title, 'La frontière');
    });

    test('motif 1x02, titre absent', () {
      final split = splitEpisodeName('Les Veilleurs 2x10')!;
      expect(split.series, 'Les Veilleurs');
      expect(split.season, 2);
      expect(split.episode, 10);
      expect(split.title, isEmpty);
    });

    test('sans motif : null', () {
      expect(splitEpisodeName('Les Veilleurs - Pilote'), isNull);
    });
  });

  group('groupPlaylistEpisodes (US07)', () {
    test('épisodes à motif regroupés par série, accents ignorés', () {
      final grouped = groupPlaylistEpisodes([
        _entry('Kilomètre 0 S01E01', group: 'Séries', logo: 'http://a/k.jpg'),
        _entry('Kilometre 0 S01E02 - Le col', group: 'Séries'),
        _entry('Atlas S02E01', group: 'Séries'),
      ]);
      expect(grouped.series.map((s) => s.title), ['Kilomètre 0', 'Atlas']);
      expect(grouped.series.first.poster, 'http://a/k.jpg');
      expect(grouped.series.first.category, 'Séries');
      expect(grouped.series.first.providerId, startsWith(m3uSeriesPrefix));
      final km = grouped.episodes.where(
        (e) => e.seriesId == grouped.series.first.providerId,
      );
      expect(km.map((e) => (e.season, e.number, e.title)), [
        (1, 1, ''),
        (1, 2, 'Le col'),
      ]);
    });

    test('sans motif : série du même nom, puis groupe, puis le nom', () {
      final grouped = groupPlaylistEpisodes([
        _entry('Kilomètre 0 S01E01', group: 'Séries', id: 1),
        _entry('Kilomètre 0', group: 'Séries', id: 2),
        _entry('Pilote', group: 'Séries | Les Veilleurs', id: 3),
        _entry('Retour', group: 'Séries | Les Veilleurs', id: 4),
        _entry('Atlas Info hors-série', id: 5),
      ]);
      expect(grouped.series.map((s) => s.title), [
        'Kilomètre 0',
        'Les Veilleurs',
        'Atlas Info hors-série',
      ]);
      final veilleurs = grouped.episodes.where(
        (e) => e.seriesId == grouped.series[1].providerId,
      );
      // Saison 1, numérotés dans l'ordre de la playlist.
      expect(veilleurs.map((e) => (e.season, e.number, e.title)), [
        (1, 1, 'Pilote'),
        (1, 2, 'Retour'),
      ]);
      expect(
        grouped.episodes
            .where((e) => e.seriesId == grouped.series.first.providerId)
            .length,
        2,
      );
    });
  });

  group('get_series (US07)', () {
    test('affiche, fond, catégorie, date d\'ajout, détails', () {
      final series = prepareXtreamSeries(
        series: _bytes(
          jsonEncode([
            {
              'series_id': 70,
              'name': 'Kilomètre 0',
              'cover': 'http://images.example.test/km0.jpg',
              'backdrop_path': ['http://images.example.test/km0-fond.jpg'],
              'category_id': '30',
              'plot': 'Une route, des vies.',
              'genre': 'Drame',
              'rating': '7.5',
              'releaseDate': '2025-03-01',
              'last_modified': '1765000000',
            },
            {'series_id': 'abc', 'name': 'Invalide'},
          ]),
        ),
        categories: _bytes(
          jsonEncode([
            {'category_id': '30', 'category_name': 'Fiction'},
          ]),
        ),
      )!;
      expect(series, hasLength(1));
      final km = series.single;
      expect(km.providerId, '70');
      expect(km.poster, 'http://images.example.test/km0.jpg');
      expect(km.backdrop, 'http://images.example.test/km0-fond.jpg');
      expect(km.category, 'Fiction');
      expect(km.synopsis, 'Une route, des vies.');
      expect(km.year, 2025);
      expect(km.rating, 7.5);
      expect(km.addedAt, isNotNull);
    });

    test('réponse qui n\'est pas une liste : null', () {
      expect(
        prepareXtreamSeries(series: _bytes('{}'), categories: _bytes('[]')),
        isNull,
      );
    });
  });

  group('get_series_info (RG10)', () {
    test('saisons en objet : URL sans identifiants, tri, titres nettoyés', () {
      final info = parseSeriesInfo(
        jsonEncode({
          'info': {'name': 'Kilomètre 0', 'plot': 'Une route.'},
          'episodes': {
            '2': [
              {
                'id': '903',
                'episode_num': 1,
                'title': 'Kilomètre 0 - S02E01 - Le retour',
                'container_extension': 'mkv',
                'season': 2,
              },
            ],
            '1': [
              {
                'id': '902',
                'episode_num': 2,
                'title': 'Kilomètre 0 S01E02',
                'info': {'duration_secs': 2700, 'plot': 'Le col.'},
              },
              {
                'id': '901',
                'episode_num': 1,
                'title': 'Le départ',
                'container_extension': 'mp4',
                'info': {'duration': '00:45:00'},
              },
              {'id': '901', 'episode_num': 1, 'title': 'Doublon'},
            ],
          },
        }),
        seriesId: '70',
      )!;
      expect(info.series.title, 'Kilomètre 0');
      expect(info.series.providerId, '70');
      expect(info.episodes.map((e) => (e.season, e.number, e.url)), [
        (1, 1, '/series/901.mp4'),
        (1, 2, '/series/902.mp4'),
        (2, 1, '/series/903.mkv'),
      ]);
      expect(info.episodes.map((e) => e.title), ['Le départ', '', 'Le retour']);
      expect(info.episodes[0].durationSeconds, 2700);
      expect(info.episodes[1].durationSeconds, 2700);
      expect(info.episodes[1].synopsis, 'Le col.');
    });

    test('saisons en liste de listes', () {
      final info = parseSeriesInfo(
        jsonEncode({
          'info': {'name': 'Atlas'},
          'episodes': [
            [
              {'id': '1', 'title': 'Atlas S01E01'},
              {'id': '2', 'title': 'Atlas S01E02'},
            ],
          ],
        }),
        seriesId: '9',
      )!;
      expect(info.episodes.map((e) => (e.season, e.number)), [(1, 1), (1, 2)]);
    });

    test('réponse illisible : null', () {
      expect(parseSeriesInfo('[]', seriesId: '1'), isNull);
      expect(parseSeriesInfo('pas du json', seriesId: '1'), isNull);
    });
  });
}
