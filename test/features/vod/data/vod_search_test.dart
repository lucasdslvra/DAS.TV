import 'dart:convert';

import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/sources/data/drift_playlist_importer.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:dastv/features/vod/data/drift_vod_repository.dart';
import 'package:dastv/features/vod/domain/vod_repository.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Films de test : titres fictifs, accents, casse, jokers SQL ; une chaîne
/// live pour vérifier qu'elle n'apparaît pas.
const _playlist = '''
#EXTM3U
#EXTINF:-1 group-title="Généralistes",Canal Nord HD
http://stream.example.test/live/1.ts
#EXTINF:6240 tvg-logo="http://images.example.test/phare.jpg" group-title="VOD Drame",Le Dernier Phare (2024)
http://vod.example.test/movie/1.mkv
#EXTINF:-1 group-title="VOD Drame",L'ÉTÉ INDIEN (2019)
http://vod.example.test/movie/2.mp4
#EXTINF:-1 group-title="VOD Comédie",Basse saison 4K (2022)
http://vod.example.test/movie/3.mp4
#EXTINF:-1 group-title="VOD Comédie",Remise 100%
http://vod.example.test/movie/4.mp4
#EXTINF:-1 group-title="VOD Comédie",Remise 1000
http://vod.example.test/movie/5.mp4
#EXTINF:-1,Quai_Ouest
http://vod.example.test/movie/6.avi
#EXTINF:-1 group-title="Séries",Kilomètre 0 S01E04
http://vod.example.test/series/7.mkv
''';

void main() {
  late AppDatabase db;
  late DriftVodRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = DriftVodRepository(db);
  });
  tearDown(() => db.close());

  Future<int> import(String name, String playlist) async =>
      (await DriftPlaylistImporter(db).importNewSource(
        draft: M3uSourceDraft(
          name: name,
          url: 'http://playlist.example.test/$name.m3u',
        ),
        bytes: Uint8List.fromList(utf8.encode(playlist)),
        untitledName: 'Chaîne {n}',
      )).sourceId;

  Future<List<String>> titles(MovieQuery query) async => [
    for (final movie in await repository.moviesPage(
      query,
      offset: 0,
      limit: 100,
    ))
      movie.title,
  ];

  Future<List<String>> search(String text) => titles(MovieQuery(search: text));

  group('Recherche de films (US06)', () {
    setUp(() => import('Maison', _playlist));

    test('rien avant le 2e caractère : la rubrique entière', () async {
      expect(MovieQuery(search: 'p').isSearching, isFalse);
      expect(await search('p'), hasLength(6));
    });

    test('dans le titre, sans accents ni casse', () async {
      expect(await search('phare'), ['Le Dernier Phare (2024)']);
      expect(await search('PHARE'), ['Le Dernier Phare (2024)']);
      expect(await search('ete'), ["L'ÉTÉ INDIEN (2019)"]);
      expect(await search('Été'), ["L'ÉTÉ INDIEN (2019)"]);
      expect(await search('indien'), ["L'ÉTÉ INDIEN (2019)"]);
    });

    test('% et _ cherchés tels quels, pas en jokers', () async {
      expect(await search('100%'), ['Remise 100%']);
      // En joker, « e_s » trouverait « Basse saison ».
      expect(await search('e_s'), isEmpty);
      expect(await search('quai_'), ['Quai_Ouest']);
    });

    test('ni chaîne live ni épisode', () async {
      expect(await search('canal'), isEmpty);
      expect(await search('kilometre'), isEmpty);
    });

    test('la recherche porte sur tous les films, quelle que soit la '
        'catégorie', () async {
      expect(
        await titles(
          const MovieQuery(
            section: MovieSection.category,
            category: 'VOD Comédie',
            search: 'phare',
          ),
        ),
        ['Le Dernier Phare (2024)'],
      );
    });

    test('compteur à jour de la requête', () async {
      expect(await repository.watchCount(const MovieQuery()).first, 6);
      expect(
        await repository.watchCount(const MovieQuery(search: 'remise')).first,
        2,
      );
    });
  });

  group('Catalogue et filtres (US06)', () {
    late int source;
    setUp(() async => source = await import('Maison', _playlist));

    test('catégories dans l\'ordre du fournisseur, sans catégorie en '
        'dernier ; genres et années', () async {
      final catalog = await repository.watchCatalog().first;
      expect(catalog.count, 6);
      expect(catalog.categories, ['VOD Drame', 'VOD Comédie', null]);
      expect(catalog.genres, [MovieGenre.comedy, MovieGenre.drama]);
      expect(catalog.years, [2024, 2022, 2019]);
    });

    test('affiche, année et durée lues dans la playlist', () async {
      final movie = (await repository.moviesPage(
        const MovieQuery(search: 'phare'),
        offset: 0,
        limit: 1,
      )).single;
      expect(movie.poster, 'http://images.example.test/phare.jpg');
      expect(movie.year, 2024);
      expect(movie.duration, const Duration(seconds: 6240));
      expect(movie.category, 'VOD Drame');
    });

    test('catégorie, sans catégorie, genre, année', () async {
      expect(
        await titles(
          const MovieQuery(
            section: MovieSection.category,
            category: 'VOD Drame',
          ),
        ),
        ['Le Dernier Phare (2024)', "L'ÉTÉ INDIEN (2019)"],
      );
      expect(await titles(const MovieQuery(section: MovieSection.category)), [
        'Quai_Ouest',
      ]);
      expect(
        await titles(const MovieQuery(genre: MovieGenre.comedy)),
        unorderedEquals([
          'Basse saison 4K (2022)',
          'Remise 100%',
          'Remise 1000',
        ]),
      );
      expect(await titles(const MovieQuery(year: 2022)), [
        'Basse saison 4K (2022)',
      ]);
    });

    test('Tous : films sans date (catalogue du premier import) dans l\'ordre '
        'du fournisseur, rien de récent', () async {
      await import('xtream', '''
#EXTM3U
#EXTINF:-1 group-title="Films",Aube
http://vod.example.test/movie/demo/secret/10.mkv
#EXTINF:-1 group-title="Films",Brume
http://vod.example.test/movie/demo/secret/300.mp4
''');
      expect((await titles(const MovieQuery())).take(2), [
        'Le Dernier Phare (2024)',
        'L\'ÉTÉ INDIEN (2019)',
      ]);
      expect((await titles(const MovieQuery())).skip(6), ['Aube', 'Brume']);
      expect(
        await titles(const MovieQuery(section: MovieSection.recent)),
        isEmpty,
      );
      expect((await repository.watchCatalog().first).recentCount, 0);
    });

    test('qualité lue dans le titre', () async {
      final movie = (await repository.moviesPage(
        const MovieQuery(search: 'basse'),
        offset: 0,
        limit: 1,
      )).single;
      expect(movie.quality, VideoQuality.uhd);
    });

    test('favoris : chip Favoris, les plus récents d\'abord', () async {
      final favorites = db.favorites;
      Future<void> favorite(String url, DateTime at) => db
          .into(favorites)
          .insert(
            FavoritesCompanion.insert(
              sourceId: source,
              streamUrl: url,
              ajouteLe: at,
            ),
          );
      await favorite(
        'http://vod.example.test/movie/2.mp4',
        DateTime.utc(2026, 12),
      );
      await favorite(
        'http://vod.example.test/movie/1.mkv',
        DateTime.utc(2026, 12, 2),
      );
      expect(await titles(const MovieQuery(section: MovieSection.favorites)), [
        'Le Dernier Phare (2024)',
        "L'ÉTÉ INDIEN (2019)",
      ]);
      final count = repository.watchCount(
        const MovieQuery(section: MovieSection.favorites),
      );
      expect(await count.first, 2);
    });

    test('source désactivée : ses films disparaissent', () async {
      await (db.update(db.sources)..where((s) => s.id.equals(source))).write(
        const SourcesCompanion(active: Value(false)),
      );
      expect(await repository.watchCatalog().first, MovieCatalog.empty);
      expect(await search('phare'), isEmpty);
    });

    test('pages : offset et limite', () async {
      final first = await repository.moviesPage(
        const MovieQuery(
          section: MovieSection.category,
          category: 'VOD Comédie',
        ),
        offset: 0,
        limit: 2,
      );
      final second = await repository.moviesPage(
        const MovieQuery(
          section: MovieSection.category,
          category: 'VOD Comédie',
        ),
        offset: 2,
        limit: 2,
      );
      expect([...first, ...second].map((m) => m.title), [
        'Basse saison 4K (2022)',
        'Remise 100%',
        'Remise 1000',
      ]);
    });

    test('même catégorie, sans le film lui-même', () async {
      final phare = (await repository.moviesPage(
        const MovieQuery(search: 'phare'),
        offset: 0,
        limit: 1,
      )).single;
      final related = await repository.sameCategory(phare);
      expect(related.map((m) => m.title), ["L'ÉTÉ INDIEN (2019)"]);
      expect(phare.key, ChannelKey(source, phare.streamUrl));
    });
  });

  test('« Tous » et « Ajoutés récemment » lus dans l\'index, sans trier tout '
      'le catalogue', () async {
    final spy = _SelectSpy();
    final spied = AppDatabase(NativeDatabase.memory().interceptWith(spy));
    addTearDown(spied.close);
    await DriftPlaylistImporter(spied).importNewSource(
      draft: const M3uSourceDraft(
        name: 'Maison',
        url: 'http://playlist.example.test/maison.m3u',
      ),
      bytes: Uint8List.fromList(utf8.encode(_playlist)),
      untitledName: 'Chaîne {n}',
    );
    final movies = DriftVodRepository(spied);
    for (final section in [MovieSection.all, MovieSection.recent]) {
      spy.selects.clear();
      await movies.moviesPage(
        MovieQuery(section: section),
        offset: 0,
        limit: 200,
      );
      final (sql, args) = spy.selects.single;
      final plan = await spied
          .customSelect(
            'EXPLAIN QUERY PLAN $sql',
            variables: [for (final arg in args) Variable(arg)],
          )
          .map((row) => row.read<String>('detail'))
          .get();
      expect(plan.join('\n'), contains('vod_items_latest'), reason: '$section');
      expect(
        plan.join('\n'),
        isNot(contains('TEMP B-TREE')),
        reason: '$section',
      );
    }
  });
}

/// Garde les requêtes de lecture, pour en lire le plan.
final class _SelectSpy extends QueryInterceptor {
  final List<(String, List<Object?>)> selects = [];

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    selects.add((statement, args));
    return super.runSelect(executor, statement, args);
  }
}
