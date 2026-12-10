import 'dart:convert';

import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/features/channels/data/drift_favorites_repository.dart';
import 'package:dastv/features/sources/data/drift_playlist_importer.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:dastv/features/vod/data/drift_playback_progress_repository.dart';
import 'package:dastv/features/vod/data/drift_series_details_repository.dart';
import 'package:dastv/features/vod/data/drift_series_repository.dart';
import 'package:dastv/features/vod/data/series_entry.dart';
import 'package:dastv/features/vod/domain/series.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Deux séries : Kilomètre 0 (deux saisons, dans le désordre) et Les
/// Veilleurs (épisodes sans motif, rangés par leur groupe).
const _avant = '''
#EXTM3U
#EXTINF:-1 group-title="Séries",Kilomètre 0 S02E01 - Le retour
http://vod.example.test/series/u/p/903.mkv
#EXTINF:-1 group-title="Séries",Kilomètre 0 S01E02 - Le col
http://vod.example.test/series/u/p/902.mkv
#EXTINF:-1 group-title="Séries",Kilomètre 0 S01E01 - Le départ
http://vod.example.test/series/u/p/901.mkv
#EXTINF:-1 group-title="Séries | Les Veilleurs",Pilote
http://vod.example.test/series/u/p/950.mkv
#EXTINF:-1 group-title="Séries | Les Veilleurs",Retour
http://vod.example.test/series/u/p/951.mkv
''';

/// Après rafraîchissement : Les Veilleurs disparaît, un épisode arrive.
const _apres = '''
#EXTM3U
#EXTINF:-1 group-title="Séries",Kilomètre 0 S01E01 - Le départ
http://vod.example.test/series/u/p/901.mkv
#EXTINF:-1 group-title="Séries",Kilomètre 0 S01E02 - Le col
http://vod.example.test/series/u/p/902.mkv
#EXTINF:-1 group-title="Séries",Kilomètre 0 S01E03 - La frontière
http://vod.example.test/series/u/p/904.mkv
''';

final _importedAt = DateTime.utc(2026, 12, 5, 8);

void main() {
  late AppDatabase db;
  late DateTime now;
  late DriftPlaylistImporter importer;
  late DriftSeriesRepository repository;
  late DriftPlaybackProgressRepository progress;
  late int sourceId;

  Future<List<TvSeries>> allSeries([SeriesQuery query = const SeriesQuery()]) =>
      repository.seriesPage(query, offset: 0, limit: 50);

  Future<TvSeries> seriesNamed(String title) async =>
      (await allSeries()).firstWhere((s) => s.title == title);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    now = _importedAt;
    importer = DriftPlaylistImporter(db, clock: () => now);
    repository = DriftSeriesRepository(db, clock: () => now);
    progress = DriftPlaybackProgressRepository(db, clock: () => now);
    sourceId = (await importer.importNewSource(
      draft: const M3uSourceDraft(
        name: 'Maison',
        url: 'http://playlist.example.test/maison.m3u',
      ),
      bytes: utf8.encode(_avant),
      untitledName: 'Chaîne {n}',
    )).sourceId;
  });
  tearDown(() => db.close());

  group('Import M3U (US07, RG8)', () {
    test('séries, saisons et épisodes dans l\'ordre', () async {
      final series = await allSeries();
      expect(series.map((s) => s.title), ['Kilomètre 0', 'Les Veilleurs']);
      final km = series.first;
      expect(km.seasonCount, 2);
      expect(km.episodeCount, 3);
      expect(km.sourceName, 'Maison');
      final episodes = await repository.watchEpisodes(km.id).first;
      expect(episodes.map((e) => (e.season, e.number, e.title)), [
        (1, 1, 'Le départ'),
        (1, 2, 'Le col'),
        (2, 1, 'Le retour'),
      ]);
      expect(episodes.seasons, [1, 2]);
      expect(episodes.first.seriesTitle, 'Kilomètre 0');

      final veilleurs = await repository.watchEpisodes(series.last.id).first;
      expect(veilleurs.map((e) => (e.season, e.number, e.title)), [
        (1, 1, 'Pilote'),
        (1, 2, 'Retour'),
      ]);
    });

    test('recherche et catégorie', () async {
      final found = await allSeries(const SeriesQuery(search: 'veill'));
      expect(found.map((s) => s.title), ['Les Veilleurs']);
      final catalog = await repository.watchCatalog().first;
      expect(catalog.count, 2);
      expect(catalog.categories, contains('Séries'));
    });

    test('rafraîchir garde ids, favoris et progression ; une série disparue '
        'part avec ses épisodes', () async {
      final km = await seriesNamed('Kilomètre 0');
      final first = (await repository.watchEpisodes(km.id).first).first;
      await DriftFavoritesRepository(db).add(km.favoriteKey, at: _importedAt);
      await progress.save(
        first.key,
        position: const Duration(minutes: 44),
        duration: const Duration(minutes: 45),
      );

      now = _importedAt.add(const Duration(days: 1));
      await importer.refreshSource(
        sourceId: sourceId,
        bytes: utf8.encode(_apres),
        untitledName: 'Chaîne {n}',
      );

      final series = await allSeries();
      expect(series.map((s) => s.title), ['Kilomètre 0']);
      expect(series.single.id, km.id);
      expect(
        (await allSeries(const SeriesQuery(section: MovieSection.favorites)))
            .map((s) => s.id),
        [km.id],
      );
      final episodes = await repository.watchEpisodes(km.id).first;
      expect(episodes.map((e) => (e.number, e.seen)), [
        (1, true),
        (2, false),
        (3, false),
      ]);
      // Les épisodes des Veilleurs sont partis avec leur série.
      final remaining = await (db.select(
        db.vodItems,
      )..where((v) => v.type.equalsValue(VodKind.episode))).get();
      expect(remaining, hasLength(3));
    });
  });

  group('Progression (RG9)', () {
    late Episode episode;

    setUp(() async {
      final km = await seriesNamed('Kilomètre 0');
      episode = (await repository.watchEpisodes(km.id).first).first;
    });

    Future<PlaybackProgressRow> row() => (db.select(
      db.playbackProgress,
    )..where((p) => p.streamUrl.equals(episode.streamUrl))).getSingle();

    test('position enregistrée, vu à partir de 90 %', () async {
      await progress.save(
        episode.key,
        position: const Duration(minutes: 20),
        duration: const Duration(minutes: 45),
      );
      expect((await row()).positionS, 1200);
      expect((await row()).vu, isFalse);

      await progress.save(
        episode.key,
        position: const Duration(minutes: 41),
        duration: const Duration(minutes: 45),
      );
      expect((await row()).vu, isTrue);
      final episodes = await repository.watchEpisodes(episode.seriesId).first;
      expect(episodes.first.seen, isTrue);
    });

    test('« vu » reste acquis quand on revient au début', () async {
      await progress.save(
        episode.key,
        position: const Duration(minutes: 45),
        duration: const Duration(minutes: 45),
      );
      await progress.save(
        episode.key,
        position: const Duration(minutes: 2),
        duration: const Duration(minutes: 45),
      );
      expect((await row()).positionS, 120);
      expect((await row()).vu, isTrue);
    });

    test('« Vues récemment » : la dernière série regardée d\'abord', () async {
      expect((await repository.watchCatalog().first).watchedCount, 0);
      final watched = repository.watchCount(
        const SeriesQuery(section: MovieSection.watched),
      );
      expect(await watched.first, 0);

      await progress.save(episode.key, position: const Duration(minutes: 3));
      final veilleurs = await seriesNamed('Les Veilleurs');
      now = now.add(const Duration(hours: 1));
      final pilote = (await repository.watchEpisodes(veilleurs.id).first).first;
      await progress.save(pilote.key, position: const Duration(minutes: 1));

      expect((await repository.watchCatalog().first).watchedCount, 2);
      expect(await watched.first, 2);
      expect(
        (await allSeries(const SeriesQuery(section: MovieSection.watched)))
            .map((s) => s.title),
        ['Les Veilleurs', 'Kilomètre 0'],
      );

      // Revoir Kilomètre 0 la repasse devant.
      now = now.add(const Duration(hours: 1));
      await progress.save(episode.key, position: const Duration(minutes: 4));
      expect(
        (await allSeries(const SeriesQuery(section: MovieSection.watched)))
            .map((s) => s.title),
        ['Kilomètre 0', 'Les Veilleurs'],
      );
    });

    test('durée inconnue : la précédente est gardée', () async {
      await progress.save(
        episode.key,
        position: const Duration(minutes: 1),
        duration: const Duration(minutes: 45),
      );
      await progress.save(episode.key, position: const Duration(minutes: 3));
      expect((await row()).dureeS, 2700);
    });
  });

  group('Détails Xtream (RG10)', () {
    late int xtreamSource;
    late int fetches;
    late String body;

    DriftSeriesDetailsRepository details() => DriftSeriesDetailsRepository(
      db,
      fetchInfo: (_) async {
        fetches++;
        return body;
      },
      clock: () => now,
    );

    String info(List<Map<String, Object?>> episodes) => jsonEncode({
      'info': {'name': 'Atlas', 'plot': 'Un tour du monde.'},
      'episodes': {'1': episodes},
    });

    setUp(() async {
      fetches = 0;
      xtreamSource = await db
          .into(db.sources)
          .insert(
            SourcesCompanion.insert(
              nom: 'Compte',
              type: SourceKind.xtream,
              url: 'http://provider.example.test',
            ),
          );
      await writeSeries(db, xtreamSource, const [
        SeriesEntry(providerId: '70', title: 'Atlas'),
      ], importedAt: _importedAt);
      body = info([
        {'id': '801', 'episode_num': 1, 'title': 'Atlas S01E01 - Nord'},
        {
          'id': '802',
          'episode_num': 2,
          'title': 'Atlas S01E02 - Sud',
          'info': {'plot': 'Cap au sud.'},
        },
      ]);
    });

    Future<TvSeries> atlas() async =>
        (await allSeries()).firstWhere((s) => s.sourceId == xtreamSource);

    test('épisodes et synopsis lus, puis gardés 7 jours', () async {
      final repo = details();
      await repo.refresh(await atlas());
      expect(fetches, 1);
      final series = await atlas();
      expect(series.synopsis, 'Un tour du monde.');
      expect(series.xtreamId, '70');
      final episodes = await repository.watchEpisodes(series.id).first;
      expect(episodes.map((e) => (e.number, e.title, e.streamUrl)), [
        (1, 'Nord', '/series/801.mp4'),
        (2, 'Sud', '/series/802.mp4'),
      ]);
      expect(episodes.last.synopsis, 'Cap au sud.');

      now = now.add(const Duration(days: 6));
      await repo.refresh(await atlas());
      expect(fetches, 1);

      now = now.add(const Duration(days: 2));
      body = info([
        {'id': '801', 'episode_num': 1, 'title': 'Nord'},
      ]);
      await repo.refresh(await atlas());
      expect(fetches, 2);
      expect(await repository.watchEpisodes(series.id).first, hasLength(1));
    });

    test('réponse illisible : rien ne change, pas d\'exception', () async {
      body = 'pas du json';
      await details().refresh(await atlas());
      final series = await atlas();
      expect(series.detailsUpdatedAt, isNull);
      expect(await repository.watchEpisodes(series.id).first, isEmpty);
    });

    test('playlist M3U d\'un serveur Xtream : épisodes complétés', () async {
      final km = await seriesNamed('Kilomètre 0');
      await (db.update(db.series)..where((s) => s.id.equals(km.id))).write(
        const SeriesCompanion(idXtream: Value('71')),
      );
      body = jsonEncode({
        'info': {'name': 'Kilomètre 0'},
        'episodes': {
          '1': [
            {
              'id': '901',
              'episode_num': 1,
              'title': 'Le grand départ',
              'info': {'duration_secs': 2700, 'plot': 'On part.'},
            },
          ],
        },
      });
      await details().refresh(await seriesNamed('Kilomètre 0'));
      final episodes = await repository.watchEpisodes(km.id).first;
      expect(episodes, hasLength(3));
      final first = episodes.first;
      expect(first.title, 'Le grand départ');
      expect(first.duration, const Duration(minutes: 45));
      expect(first.synopsis, 'On part.');
      // L'URL de la playlist reste celle du fournisseur.
      expect(first.streamUrl, 'http://vod.example.test/series/u/p/901.mkv');
    });

    test('l\'affiche du fournisseur remplace le logo de la playlist', () async {
      final km = await seriesNamed('Kilomètre 0');
      await (db.update(db.series)..where((s) => s.id.equals(km.id))).write(
        const SeriesCompanion(
          idXtream: Value('71'),
          affiche: Value('http://images.example.test/episode-1.jpg'),
        ),
      );
      body = jsonEncode({
        'info': {
          'name': 'Kilomètre 0',
          'cover': 'http://images.example.test/km0-affiche.jpg',
        },
        'episodes': <String, Object>{},
      });
      await details().refresh(await seriesNamed('Kilomètre 0'));
      expect(
        (await seriesNamed('Kilomètre 0')).poster,
        'http://images.example.test/km0-affiche.jpg',
      );
    });
  });

  test('épisode suivant et premier non vu', () {
    Episode ep(int season, int number, {bool seen = false}) => Episode(
      id: season * 10 + number,
      sourceId: 1,
      streamUrl: '/series/$season$number.mp4',
      seriesId: 1,
      seriesTitle: 'Atlas',
      season: season,
      number: number,
      title: '',
      seen: seen,
    );
    final list = [ep(1, 1, seen: true), ep(1, 2), ep(2, 1)];
    expect(list.after(list[1]), list[2]);
    expect(list.after(list[2]), isNull);
    expect(list.firstUnseen, list[1]);
    expect(list.ofSeason(2), [list[2]]);
  });
}
