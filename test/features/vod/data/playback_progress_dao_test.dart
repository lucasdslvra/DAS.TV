import 'dart:convert';

import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/sources/data/drift_playlist_importer.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:dastv/features/vod/data/drift_playback_progress_repository.dart';
import 'package:dastv/features/vod/data/drift_series_repository.dart';
import 'package:dastv/features/vod/domain/playback_progress.dart';
import 'package:dastv/features/vod/domain/series.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// US08, critère 2 : la rangée « Reprendre » liste les contenus entamés,
/// du plus récent au plus ancien (RG9 : un contenu vu à 90 % la quitte).

const _playlist = '''
#EXTM3U
#EXTINF:-1 group-title="Info",Atlas Info
http://live.example.test/atlas.m3u8
#EXTINF:-1 group-title="Films",Le Dernier Phare
http://vod.example.test/movie/u/p/501.mkv
#EXTINF:-1 group-title="Films",Nuit blanche
http://vod.example.test/movie/u/p/502.mkv
#EXTINF:-1 group-title="Films",Basse saison
http://vod.example.test/movie/u/p/503.mkv
#EXTINF:-1 group-title="Séries",Kilomètre 0 S01E01 - Le départ
http://vod.example.test/series/u/p/901.mkv
#EXTINF:-1 group-title="Séries",Kilomètre 0 S01E02 - Le col
http://vod.example.test/series/u/p/902.mkv
#EXTINF:-1 group-title="Séries",Kilomètre 0 S02E01 - La côte
http://vod.example.test/series/u/p/911.mkv
#EXTINF:-1 group-title="Séries | Les Veilleurs",Pilote
http://vod.example.test/series/u/p/950.mkv
''';

const _phare = 'http://vod.example.test/movie/u/p/501.mkv';
const _nuit = 'http://vod.example.test/movie/u/p/502.mkv';
const _basse = 'http://vod.example.test/movie/u/p/503.mkv';
const _depart = 'http://vod.example.test/series/u/p/901.mkv';
const _col = 'http://vod.example.test/series/u/p/902.mkv';
const _cote = 'http://vod.example.test/series/u/p/911.mkv';
const _pilote = 'http://vod.example.test/series/u/p/950.mkv';

const _length = Duration(minutes: 104);

final _start = DateTime.utc(2026, 12, 10, 20);

void main() {
  late AppDatabase db;
  late DateTime now;
  late DriftPlaybackProgressRepository progress;
  late int sourceId;

  ChannelKey key(String url) => ChannelKey(sourceId, url);

  /// Enregistre [position] de [url], [minutes] après [_start].
  Future<void> save(
    String url,
    Duration position, {
    Duration? duration = _length,
    int minutes = 0,
  }) {
    now = _start.add(Duration(minutes: minutes));
    return progress.save(key(url), position: position, duration: duration);
  }

  /// Titres de la rangée : le film, ou la série et le numéro de l'épisode.
  Future<List<String>> rail([ResumeKind kind = ResumeKind.all]) async => [
    for (final entry in await progress.watchResume(kind: kind).first)
      switch (entry) {
        ResumeMovie(:final movie) => movie.title,
        ResumeEpisode(:final episode) =>
          '${episode.seriesTitle} É${episode.number}',
      },
  ];

  /// Saison, numéro et position de départ de la seule série de la rangée.
  Future<(int, int, Duration)> upNext() async {
    final entry = (await progress.watchResume().first).single as ResumeEpisode;
    return (
      entry.episode.season,
      entry.episode.number,
      entry.progress.position,
    );
  }

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    now = _start;
    progress = DriftPlaybackProgressRepository(db, clock: () => now);
    sourceId =
        (await DriftPlaylistImporter(db, clock: () => now).importNewSource(
          draft: const M3uSourceDraft(
            name: 'Maison',
            url: 'http://playlist.example.test/maison.m3u',
          ),
          bytes: utf8.encode(_playlist),
          untitledName: 'Chaîne {n}',
        )).sourceId;
  });
  tearDown(() => db.close());

  group('Rangée « Reprendre » (US08)', () {
    test('du plus récent au plus ancien', () async {
      await save(_phare, const Duration(minutes: 42));
      await save(_nuit, const Duration(minutes: 10), minutes: 5);
      await save(_depart, const Duration(minutes: 18), minutes: 10);
      expect(await rail(), [
        'Kilomètre 0 É1',
        'Nuit blanche',
        'Le Dernier Phare',
      ]);

      // Reprendre Le Dernier Phare le remet en tête.
      await save(_phare, const Duration(minutes: 50), minutes: 20);
      expect(await rail(), [
        'Le Dernier Phare',
        'Kilomètre 0 É1',
        'Nuit blanche',
      ]);
    });

    test('réémise à chaque enregistrement', () async {
      final emissions = progress.watchResume().map((entries) => entries.length);
      final expectation = expectLater(emissions, emitsInOrder([0, 1, 2]));
      await Future<void>.delayed(Duration.zero);
      await save(_phare, const Duration(minutes: 42));
      await Future<void>.delayed(Duration.zero);
      await save(_nuit, const Duration(minutes: 10), minutes: 1);
      await expectation;
    });

    test('position, durée et avancement du contenu', () async {
      await save(_phare, const Duration(minutes: 42, seconds: 10));
      final entry = (await progress.watchResume().first).single;
      expect(entry, isA<ResumeMovie>());
      expect(entry.progress.position, const Duration(minutes: 42, seconds: 10));
      expect(entry.progress.duration, _length);
      expect(
        entry.progress.remaining,
        const Duration(minutes: 61, seconds: 50),
      );
      expect(entry.progress.fraction, closeTo(2530 / 6240, 1e-9));
      expect(entry.progress.updatedAt, _start);
      expect(entry.item.key, key(_phare));
    });

    test('moins de 30 s : pas encore entamé ; 30 s : entamé', () async {
      await save(_phare, const Duration(seconds: 29));
      expect(await rail(), isEmpty);
      await save(_phare, const Duration(seconds: 30), minutes: 1);
      expect(await rail(), ['Le Dernier Phare']);
    });

    test('vu à plus de 90 % : quitte la rangée (RG9)', () async {
      await save(_phare, const Duration(minutes: 50));
      expect(await rail(), ['Le Dernier Phare']);
      await save(_phare, const Duration(minutes: 94), minutes: 1);
      expect(await rail(), isEmpty);
      // Juste avant 90 % : encore entamé.
      await save(_nuit, const Duration(minutes: 93), minutes: 2);
      expect(await rail(), ['Nuit blanche']);
    });

    test('durée inconnue : entamé dès 30 s', () async {
      await save(_basse, const Duration(minutes: 5), duration: null);
      final entry = (await progress.watchResume().first).single;
      expect(entry.progress.duration, isNull);
      expect(entry.progress.fraction, isNull);
    });

    test(
      'film déjà vu, revu jusqu\'à la moitié : revient (ADR 0029)',
      () async {
        await save(_phare, _length);
        expect(await rail(), isEmpty);
        await save(_phare, const Duration(minutes: 52), minutes: 1);
        expect(await rail(), ['Le Dernier Phare']);
      },
    );

    test('une entrée par série : son dernier épisode regardé', () async {
      await save(_depart, const Duration(minutes: 20));
      await save(_col, const Duration(minutes: 5), minutes: 1);
      await save(_pilote, const Duration(minutes: 7), minutes: 2);
      expect(await rail(), ['Les Veilleurs É1', 'Kilomètre 0 É2']);

      // L'épisode 2 fini : le suivant, pas l'épisode 1 resté entamé.
      await save(_col, _length, minutes: 3);
      expect(await rail(), ['Kilomètre 0 É1', 'Les Veilleurs É1']);
      final first = (await progress.watchResume().first).first;
      expect((first as ResumeEpisode).episode.season, 2);
    });

    test('épisode fini : le suivant, du début, jusqu\'au dernier', () async {
      await save(_depart, _length);
      expect(await upNext(), (1, 2, Duration.zero));
      final entry = (await progress.watchResume().first).single;
      expect(entry.isStarted, isFalse);
      expect(entry.progress.updatedAt, _start);

      // Vu à 90 % suffit (RG9), et la saison suivante s'enchaîne.
      await save(_col, const Duration(minutes: 94), minutes: 1);
      expect(await upNext(), (2, 1, Duration.zero));

      // Dernier épisode disponible fini : la série quitte la rangée.
      await save(_cote, _length, minutes: 2);
      expect(await rail(), isEmpty);
    });

    test('épisode suivant quitté avant 30 s : proposé du début', () async {
      await save(_depart, _length);
      await save(_col, const Duration(seconds: 12), minutes: 1);
      expect(await upNext(), (1, 2, Duration.zero));
    });

    test('épisode suivant déjà entamé : à sa position ; déjà vu : du '
        'début', () async {
      await save(_col, const Duration(minutes: 20));
      await save(_depart, _length, minutes: 1);
      expect(await upNext(), (1, 2, const Duration(minutes: 20)));
      await save(_col, _length, minutes: 2);
      await save(_depart, _length, minutes: 3);
      expect(await upNext(), (1, 2, Duration.zero));
    });

    test('nouvel épisode disponible : la série revient', () async {
      await save(_pilote, _length);
      expect(await rail(), isEmpty);
      await db.customInsert(
        'INSERT INTO vod_items (source_id, type, stream_url, titre, '
        'titre_normalise, series_id, saison, episode, position) '
        "SELECT source_id, type, stream_url || '2', 'Suite', 'suite', "
        'series_id, saison, episode + 1, position + 1 FROM vod_items '
        "WHERE stream_url = '$_pilote'",
        updates: {db.vodItems},
      );
      expect(await rail(), ['Les Veilleurs É2']);
    });

    test('épisode : titre, affiche et fond de la série', () async {
      await db.customStatement(
        "UPDATE series SET affiche = 'http://img.example.test/km.jpg', "
        "fond = 'http://img.example.test/km-fond.jpg' "
        "WHERE titre = 'Kilomètre 0'",
      );
      await save(_col, const Duration(minutes: 5));
      final entry = (await progress.watchResume().first).single;
      expect(entry, isA<ResumeEpisode>());
      final episode = entry as ResumeEpisode;
      expect(episode.episode.seriesTitle, 'Kilomètre 0');
      expect((episode.episode.season, episode.episode.number), (1, 2));
      expect(episode.seriesPoster, 'http://img.example.test/km.jpg');
      expect(episode.seriesBackdrop, 'http://img.example.test/km-fond.jpg');
    });

    test('films seuls (écran Films), séries seules (écran Séries)', () async {
      await save(_phare, const Duration(minutes: 42));
      await save(_depart, const Duration(minutes: 18), minutes: 1);
      expect(await rail(ResumeKind.movies), ['Le Dernier Phare']);
      expect(await rail(ResumeKind.series), ['Kilomètre 0 É1']);
    });

    test('source désactivée : ses contenus quittent la rangée', () async {
      await save(_phare, const Duration(minutes: 42));
      await (db.update(db.sources)..where((s) => s.id.equals(sourceId))).write(
        const SourcesCompanion(active: Value(false)),
      );
      expect(await rail(), isEmpty);
    });

    test('limitée à [limit] contenus', () async {
      await save(_phare, const Duration(minutes: 42));
      await save(_nuit, const Duration(minutes: 10), minutes: 1);
      await save(_basse, const Duration(minutes: 3), minutes: 2);
      final entries = await progress.watchResume(limit: 2).first;
      expect(entries.map((e) => e.item.title), [
        'Basse saison',
        'Nuit blanche',
      ]);
    });
  });

  group('Position d\'un contenu (US08)', () {
    test('watch : position enregistrée, sinon null', () async {
      expect(await progress.watch(key(_phare)).first, isNull);
      await save(_phare, const Duration(minutes: 42));
      final position = await progress.watch(key(_phare)).first;
      expect(position?.position, const Duration(minutes: 42));
      expect(position?.isResumable, isTrue);
    });

    test('épisodes de la série avec leur position', () async {
      await save(_col, const Duration(minutes: 5), minutes: 3);
      final repository = DriftSeriesRepository(db, clock: () => now);
      final km = (await repository.seriesPage(
        const SeriesQuery(search: 'kilometre'),
        offset: 0,
        limit: 1,
      )).single;
      final episodes = await repository.watchEpisodes(km.id).first;
      expect(episodes.first.progress, isNull);
      expect(episodes[1].progress?.position, const Duration(minutes: 5));
      expect(episodes[1].isResumable, isTrue);
      expect(episodes.resumeTarget?.number, 2);
    });
  });
}
