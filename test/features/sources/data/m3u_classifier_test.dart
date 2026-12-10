import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/features/channels/data/drift_channel_repository.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/sources/data/drift_playlist_importer.dart';
import 'package:dastv/features/sources/data/m3u_parser.dart';
import 'package:dastv/features/sources/domain/m3u_classifier.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:dastv/features/vod/data/drift_series_repository.dart';
import 'package:dastv/features/vod/data/drift_vod_repository.dart';
import 'package:dastv/features/vod/domain/series.dart';
import 'package:drift/native.dart';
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

  group('Playlist mixte importée (US08, RG7)', () {
    test('sans aucune configuration : chaînes dans Direct, films dans Films, '
        'épisodes dans Séries', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      // Préfixes par défaut (« VOD », « Films », « Séries ») : aucun
      // réglage n'est touché.
      await DriftPlaylistImporter(db).importNewSource(
        draft: const M3uSourceDraft(
          name: 'Maison',
          url: 'http://playlist.example.test/mixte.m3u',
        ),
        bytes: fixtureBytes('mixte.m3u'),
        untitledName: 'Chaîne {n}',
      );

      final channels = await DriftChannelRepository(db)
          .watchChannels(const AllChannels())
          .first;
      expect(channels.map((c) => c.name), [
        'Atlas Info',
        'Horizon Sport',
        'Kids Planète',
      ]);

      final movies = await DriftVodRepository(db)
          .moviesPage(const MovieQuery(), offset: 0, limit: 50);
      expect(
        movies.map((m) => m.title),
        unorderedEquals([
          'Marée basse',
          'Planète océan',
          'Course de nuit',
          'Docs de minuit',
        ]),
      );

      final seriesRepository = DriftSeriesRepository(db);
      final series = await seriesRepository.seriesPage(
        const SeriesQuery(),
        offset: 0,
        limit: 50,
      );
      // Épisode sans motif : rangé dans la série de son groupe, préfixe
      // retiré (ADR 0028).
      final episodes = [
        for (final s in series)
          ...await seriesRepository.watchEpisodes(s.id).first,
      ];
      expect(
        episodes.map((e) => (e.seriesTitle, e.title)),
        unorderedEquals([
          ('Les Sommets du monde', ''),
          ('jeunesse', "Les P'tits Explorateurs"),
        ]),
      );
    });
  });
}
