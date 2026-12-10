import 'package:dastv/features/sources/data/m3u_parser.dart';
import 'package:dastv/features/sources/domain/m3u_classifier.dart';
import 'package:flutter_test/flutter_test.dart';

import 'm3u_fixtures.dart';

void main() {
  PlaylistEntryKind kind(String url, [String? group]) {
    final kind = classifyM3uEntry(url: url, group: group);
    // RG7 seul : film et épisode comptent tous deux comme VOD.
    return kind.isVod ? PlaylistEntryKind.movie : kind;
  }

  group('Films et épisodes (US06, RG8)', () {
    PlaylistEntryKind vod(String url, {String? group, String name = ''}) =>
        classifyM3uEntry(url: url, group: group, name: name);

    test('URL /series/ : épisode ; /movie/ : film', () {
      expect(
        vod('http://h.example.test/series/u/p/2.mkv'),
        PlaylistEntryKind.episode,
      );
      expect(
        vod('http://h.example.test/movie/u/p/1.mkv'),
        PlaylistEntryKind.movie,
      );
    });

    test('nom au motif S01E02 ou 1x02 : épisode', () {
      expect(
        vod('http://h.example.test/a.mp4', name: 'Kilomètre 0 S01E04'),
        PlaylistEntryKind.episode,
      );
      expect(
        vod('http://h.example.test/a.mp4', name: 'Kilomètre 0 1x04'),
        PlaylistEntryKind.episode,
      );
      expect(
        vod('http://h.example.test/a.mp4', name: 'Le Dernier Phare (2024)'),
        PlaylistEntryKind.movie,
      );
    });

    test('groupe Séries ou Series : épisode ; VOD ou Films : film', () {
      expect(
        vod('http://h.example.test/1', group: 'Séries jeunesse'),
        PlaylistEntryKind.episode,
      );
      expect(
        vod('http://h.example.test/1', group: 'SERIES'),
        PlaylistEntryKind.episode,
      );
      expect(
        vod('http://h.example.test/1', group: 'VOD'),
        PlaylistEntryKind.movie,
      );
      expect(
        vod('http://h.example.test/1', group: 'Films 2026'),
        PlaylistEntryKind.movie,
      );
    });
  });

  group('Classement RG7 (US01 : films et séries masqués)', () {
    test('URL contenant /movie/ ou /series/', () {
      expect(
        kind('http://h.example.test/movie/u/p/1.ts'),
        PlaylistEntryKind.movie,
      );
      expect(
        kind('http://h.example.test/series/u/p/2'),
        PlaylistEntryKind.movie,
      );
      expect(kind('http://h.example.test/SERIES/3'), PlaylistEntryKind.movie);
    });

    test('URL terminée par .mp4, .mkv ou .avi, requête comprise', () {
      expect(kind('http://h.example.test/a.mp4'), PlaylistEntryKind.movie);
      expect(kind('http://h.example.test/a.MKV'), PlaylistEntryKind.movie);
      expect(
        kind('http://h.example.test/a.avi?token=x'),
        PlaylistEntryKind.movie,
      );
      expect(kind('http://h.example.test/a.mp4#t=10'), PlaylistEntryKind.movie);
    });

    test(
      'groupe commençant par VOD, Films ou Séries, sans casse ni accents',
      () {
        expect(
          kind('http://h.example.test/1', 'VOD Action'),
          PlaylistEntryKind.movie,
        );
        expect(
          kind('http://h.example.test/1', 'films 2026'),
          PlaylistEntryKind.movie,
        );
        expect(
          kind('http://h.example.test/1', 'Series jeunesse'),
          PlaylistEntryKind.movie,
        );
        expect(
          kind('http://h.example.test/1', 'Séries'),
          PlaylistEntryKind.movie,
        );
      },
    );

    test('le reste est live', () {
      expect(
        kind('http://h.example.test/live/u/p/1.ts', 'Info'),
        PlaylistEntryKind.live,
      );
      expect(
        kind('http://h.example.test/2.m3u8', 'Sport'),
        PlaylistEntryKind.live,
      );
      expect(
        kind('http://h.example.test/3', 'Ciné Club'),
        PlaylistEntryKind.live,
      );
      expect(
        kind('http://h.example.test/3', 'Le film du soir'),
        PlaylistEntryKind.live,
        reason: 'préfixe, pas sous-chaîne',
      );
      expect(kind('http://h.example.test/4'), PlaylistEntryKind.live);
    });

    test('préfixes configurables (réglage v1.2)', () {
      expect(kind('http://h.example.test/1', 'Cinéma'), PlaylistEntryKind.live);
      expect(
        classifyM3uEntry(
          url: 'http://h.example.test/1',
          group: 'Cinéma',
          vodGroupPrefixes: const ['Cinema'],
        ),
        PlaylistEntryKind.movie,
      );
      expect(
        classifyM3uEntry(
          url: 'http://h.example.test/1',
          group: 'VOD',
          vodGroupPrefixes: const [],
        ),
        PlaylistEntryKind.live,
      );
    });

    test('playlist mixte : 3 chaînes live, 4 films, 2 épisodes', () {
      final entries = parseM3u(fixture('mixte.m3u')).entries;
      expect(
        entries
            .where((e) => e.kind == PlaylistEntryKind.movie)
            .map((e) => e.name),
        ['Marée basse', 'Planète océan', 'Course de nuit', 'Docs de minuit'],
      );
      expect(
        entries
            .where((e) => e.kind == PlaylistEntryKind.episode)
            .map((e) => e.name),
        ['Les Sommets du monde S01E02', "Les P'tits Explorateurs"],
      );
      expect(
        entries
            .where((e) => e.kind == PlaylistEntryKind.live)
            .map((e) => e.name),
        ['Atlas Info', 'Horizon Sport', 'Kids Planète'],
      );
    });
  });
}
