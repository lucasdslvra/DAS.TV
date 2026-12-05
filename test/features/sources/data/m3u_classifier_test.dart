import 'package:dastv/features/sources/data/m3u_parser.dart';
import 'package:dastv/features/sources/domain/m3u_classifier.dart';
import 'package:flutter_test/flutter_test.dart';

import 'm3u_fixtures.dart';

void main() {
  PlaylistEntryKind kind(String url, [String? group]) =>
      classifyM3uEntry(url: url, group: group);

  group('Classement RG7 (US01 : films et séries masqués)', () {
    test('URL contenant /movie/ ou /series/', () {
      expect(
        kind('http://h.example.test/movie/u/p/1.ts'),
        PlaylistEntryKind.vod,
      );
      expect(kind('http://h.example.test/series/u/p/2'), PlaylistEntryKind.vod);
      expect(kind('http://h.example.test/SERIES/3'), PlaylistEntryKind.vod);
    });

    test('URL terminée par .mp4, .mkv ou .avi, requête comprise', () {
      expect(kind('http://h.example.test/a.mp4'), PlaylistEntryKind.vod);
      expect(kind('http://h.example.test/a.MKV'), PlaylistEntryKind.vod);
      expect(
        kind('http://h.example.test/a.avi?token=x'),
        PlaylistEntryKind.vod,
      );
      expect(kind('http://h.example.test/a.mp4#t=10'), PlaylistEntryKind.vod);
    });

    test(
      'groupe commençant par VOD, Films ou Séries, sans casse ni accents',
      () {
        expect(
          kind('http://h.example.test/1', 'VOD Action'),
          PlaylistEntryKind.vod,
        );
        expect(
          kind('http://h.example.test/1', 'films 2026'),
          PlaylistEntryKind.vod,
        );
        expect(
          kind('http://h.example.test/1', 'Series jeunesse'),
          PlaylistEntryKind.vod,
        );
        expect(
          kind('http://h.example.test/1', 'Séries'),
          PlaylistEntryKind.vod,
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
      expect(
        classifyM3uEntry(
          url: 'http://h.example.test/1',
          group: 'Cinéma',
          vodGroupPrefixes: const ['Cinema'],
        ),
        PlaylistEntryKind.vod,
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

    test('playlist mixte : 3 chaînes live, 6 films et séries', () {
      final entries = parseM3u(fixture('mixte.m3u')).entries;
      expect(
        entries
            .where((e) => e.kind == PlaylistEntryKind.live)
            .map((e) => e.name),
        ['Atlas Info', 'Horizon Sport', 'Kids Planète'],
      );
    });
  });
}
