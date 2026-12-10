import 'dart:async';
import 'dart:io';

import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/features/vod/data/drift_vod_details_repository.dart';
import 'package:dastv/features/vod/data/drift_vod_repository.dart';
import 'package:dastv/features/vod/data/xtream_vod_info_fetcher.dart';
import 'package:dastv/features/vod/domain/vod_repository.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

final _vodInfo = File('test/fixtures/xtream/vod_info.json').readAsStringSync();

/// Détails d'un film (RG10) : `get_vod_info` simulé, cache de 7 jours.
void main() {
  late AppDatabase db;
  late DateTime now;
  late int fetches;
  late Future<String> Function() answer;
  late DriftVodDetailsRepository repository;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 12, 8, 20);
    fetches = 0;
    answer = () async => _vodInfo;
    repository = DriftVodDetailsRepository(
      db,
      fetchInfo: (movie) {
        fetches++;
        return answer();
      },
      clock: () => now,
    );
  });
  tearDown(() => db.close());

  Future<Movie> insertMovie({required SourceKind kind, String? url}) async {
    final sourceId = await db
        .into(db.sources)
        .insert(
          SourcesCompanion.insert(
            nom: 'Fournisseur',
            type: kind,
            url: 'http://provider.example.test',
          ),
        );
    final streamUrl =
        url ??
        (kind == SourceKind.xtream
            ? '/movie/501.mkv'
            : 'http://vod.example.test/movie/501.mkv');
    await db
        .into(db.vodItems)
        .insert(
          VodItemsCompanion.insert(
            sourceId: sourceId,
            type: VodKind.movie,
            streamUrl: streamUrl,
            titre: 'Le Dernier Phare',
            titreNormalise: 'le dernier phare',
            position: 0,
            genres: const Value(',thriller,'),
          ),
        );
    final movie = await DriftVodRepository(db)
        .moviesPage(const MovieQuery(), offset: 0, limit: 1);
    return movie.single;
  }

  test('fiche : synopsis, casting, réalisation, durée, année', () async {
    final movie = await insertMovie(kind: SourceKind.xtream);
    final details = await repository.details(movie);
    expect(fetches, 1);
    expect(details?.synopsis, startsWith("Sur une île de la mer d'Iroise"));
    expect(details?.cast, 'Paul Rivière, Inès Morvan, Jo Calvez');
    expect(details?.director, 'Maëlle Kerjean');
    expect(details?.duration, const Duration(minutes: 104));
    expect(details?.year, 2024);
    expect(details?.trailer, 'aBcDeF12345');
    expect(details?.backdrop, 'http://images.example.test/phare-fond.jpg');
    expect(details?.quality, VideoQuality.uhd);
    expect(details?.releasedAt, DateTime.utc(2024, 11, 20));
  });

  test('ce que les détails apprennent est reporté sur le film', () async {
    final movie = await insertMovie(kind: SourceKind.xtream);
    await repository.details(movie);
    final updated = await DriftVodRepository(db).watchMovie(movie.id).first;
    expect(updated?.year, 2024);
    expect(updated?.duration, const Duration(minutes: 104));
    expect(updated?.quality, VideoQuality.uhd);
    expect(updated?.rating, 7.4);
    // Genre du catalogue gardé, genre des détails ajouté.
    expect(updated?.genres, {MovieGenre.drama, MovieGenre.thriller});
  });

  test('demandés deux fois pendant le chargement : un seul appel', () async {
    final movie = await insertMovie(kind: SourceKind.xtream);
    final body = Completer<String>();
    answer = () => body.future;
    final first = repository.details(movie);
    final second = repository.details(movie);
    await Future<void>.delayed(Duration.zero);
    body.complete(_vodInfo);
    final results = await Future.wait([first, second]);
    expect(fetches, 1);
    expect(results[0]?.director, isNotNull);
    expect(results[1]?.director, results[0]?.director);
    // Chargement terminé : une nouvelle demande lit la base.
    await repository.details(movie);
    expect(fetches, 1);
  });

  test('gardés 7 jours, puis relus', () async {
    final movie = await insertMovie(kind: SourceKind.xtream);
    await repository.details(movie);
    now = now.add(const Duration(days: 6, hours: 23));
    expect((await repository.details(movie))?.director, 'Maëlle Kerjean');
    expect(fetches, 1);
    now = now.add(const Duration(hours: 2));
    await repository.details(movie);
    expect(fetches, 2);
  });

  test('hors ligne : les détails anciens, sans exception', () async {
    final movie = await insertMovie(kind: SourceKind.xtream);
    await repository.details(movie);
    now = now.add(const Duration(days: 30));
    answer = () async => throw const SocketException('hors ligne');
    final details = await repository.details(movie);
    expect(fetches, 2);
    expect(details?.synopsis, isNotNull);
  });

  test('premier chargement en échec ou réponse illisible : null', () async {
    final movie = await insertMovie(kind: SourceKind.xtream);
    answer = () async => throw const SocketException('hors ligne');
    expect(await repository.details(movie), isNull);
    answer = () async => 'pas du JSON';
    expect(await repository.details(movie), isNull);
  });

  test('film M3U d\'un serveur Xtream : get_vod_info', () async {
    final movie = await insertMovie(
      kind: SourceKind.m3u,
      url: 'http://vod.example.test:8080/movie/demo/secret/501.mkv',
    );
    expect(movie.fromXtream, isTrue);
    expect((await repository.details(movie))?.director, isNotNull);
    expect(fetches, 1);
  });

  group('URL de film Xtream dans une playlist M3U', () {
    test('serveur, identifiants et vod_id, jamais affichés', () {
      final link = XtreamMovieLink.parse(
        'https://vod.example.test:8443/base/movie/demo/s%40cret/501.mkv',
      )!;
      expect(link.server.toString(), 'https://vod.example.test:8443/base');
      expect(link.credentials.username, 'demo');
      expect(link.credentials.password, 's@cret');
      expect(link.vodId, '501');
      expect('$link', isNot(contains('demo')));
      expect('$link', isNot(contains('cret')));
    });

    test('autres formes : null', () {
      for (final url in [
        'http://vod.example.test/movie/501.mkv',
        'http://vod.example.test/films/demo/secret/501.mkv',
        'http://vod.example.test/movie/demo/secret/bande.mkv',
        'ftp://vod.example.test/movie/demo/secret/501.mkv',
        '/movie/501.mkv',
      ]) {
        expect(XtreamMovieLink.parse(url), isNull, reason: url);
      }
    });
  });

  test('film M3U : jamais d\'appel réseau', () async {
    final movie = await insertMovie(kind: SourceKind.m3u);
    expect(await repository.details(movie), isNull);
    expect(fetches, 0);
  });
}
