import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/core/utils/app_log.dart';
import 'package:dastv/features/sources/data/drift_playlist_importer.dart';
import 'package:dastv/features/sources/data/fake_playlist_generator.dart';
import 'package:dastv/features/sources/data/import_prototype_runner.dart';
import 'package:dastv/features/sources/data/m3u_parser.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'm3u_fixtures.dart';

/// Compte les appels puis délègue au vrai `computeWithDatabase`.
final class _SpyCompute {
  int calls = 0;

  Future<R> call<R>(
    AppDatabase db,
    FutureOr<R> Function(AppDatabase db) computation,
  ) {
    calls++;
    return db.computeWithDatabase(
      computation: computation,
      connect: AppDatabase.new,
    );
  }
}

const _draft = M3uSourceDraft(
  name: 'Maison',
  url: 'http://playlist.example.test/user/pass/liste.m3u',
);

Uint8List _generated(int count) => utf8.encode(generateFakePlaylist(count));

void main() {
  late AppDatabase db;
  final importedAt = DateTime.utc(2026, 12, 5, 20, 30);

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  DriftPlaylistImporter importer({DatabaseCompute? compute}) =>
      DriftPlaylistImporter(db, compute: compute, clock: () => importedAt);

  Future<ImportReport> import(
    Uint8List bytes, {
    M3uSourceDraft draft = _draft,
    List<ImportProgress>? progress,
    DatabaseCompute? compute,
  }) => importer(compute: compute).importNewSource(
    draft: draft,
    bytes: bytes,
    untitledName: 'Chaîne {n}',
    onProgress: progress?.add,
  );

  Future<int> channelCount() => db.channels.count().getSingle();
  Future<int> sourceCount() => db.sources.count().getSingle();

  Matcher failsWith(PlaylistImportFailure failure) => throwsA(
    isA<PlaylistImportException>().having((e) => e.failure, 'failure', failure),
  );

  group('Playlist générée (T07)', () {
    test('10 000 entrées aux noms fictifs de la charte, URL uniques', () {
      final prepared = preparePlaylist(
        parseM3u(generateFakePlaylist(10000)),
        untitledName: 'Chaîne {n}',
      );
      expect(prepared.channels, hasLength(10000));
      expect(
        prepared.channels.every(
          (entry) => fakeChannelNames.any(entry.name.startsWith),
        ),
        isTrue,
      );
      expect(
        prepared.channels.every(
          (entry) => Uri.parse(entry.url).host == 'stream.example.test',
        ),
        isTrue,
      );
      expect(prepared.duplicateCount, 0);
    });
  });

  group('Import hors de l\'isolate principal (US01)', () {
    test('passe par computeWithDatabase au-delà de 1 000 lignes', () async {
      final spy = _SpyCompute();
      final report = await import(_generated(10000), compute: spy.call);
      expect(spy.calls, 1);
      expect(report.channelCount, 10000);
      expect(await channelCount(), 10000);
    });

    test('reste sur place sous 1 000 lignes', () async {
      final spy = _SpyCompute();
      await import(_generated(50), compute: spy.call);
      expect(spy.calls, 0);
      expect(await channelCount(), 50);
    });

    test('compte les lignes sans parcourir toute la playlist', () {
      expect(
        exceedsLines(utf8.encode('a\n' * 999), isolateLineThreshold),
        isFalse,
      );
      expect(
        exceedsLines(utf8.encode('a\n' * 1000), isolateLineThreshold),
        isTrue,
      );
    });

    test('avancement : chaînes à insérer, puis un message par lot', () {
      for (final progress in [
        const ImportParsed(10000),
        const ImportInserted(500, 10000),
      ]) {
        final decoded = decodeProgress(encodeProgress(progress));
        expect(decoded.runtimeType, progress.runtimeType);
      }
      expect(decodeProgress('inconnu'), isNull);
    });
  });

  group('Insertion par lots de 500 (T07, US01)', () {
    test(
      '20 lots pour 10 000 entrées, toutes en base et cherchables',
      () async {
        final progress = <ImportProgress>[];
        final report = await import(_generated(10000), progress: progress);

        expect(progress.first, isA<ImportParsed>());
        expect((progress.first as ImportParsed).total, 10000);
        expect(
          [
            for (final event in progress.skip(1))
              (event as ImportInserted).inserted,
          ],
          [for (var i = 1; i <= 20; i++) i * 500],
        );
        expect(await channelCount(), 10000);
        expect(
          report.totalDuration,
          report.parseDuration + report.insertDuration,
        );

        // Entrée 150 : en-têtes #EXTVLCOPT (1 sur 50) et catchup (1 sur 10).
        final row = await (db.select(
          db.channels,
        )..where((c) => c.position.equals(149))).getSingle();
        expect(row.nom, 'Découverte HD 150');
        expect(row.nomNormalise, 'decouverte hd 150');
        expect(row.groupe, 'Régions');
        expect(row.userAgent, 'Lecteur-Test/1.0');
        expect(row.referer, 'http://portail.example.test/');
        expect(row.catchupJours, 7);
      },
    );

    test('dernier lot partiel', () async {
      final progress = <ImportProgress>[];
      await import(_generated(1234), progress: progress);
      expect(progress.whereType<ImportInserted>().map((e) => e.inserted), [
        500,
        1000,
        1234,
      ]);
      expect(await channelCount(), 1234);
    });

    test('tout ou rien : un lot en échec annule la source et les lots '
        'précédents, sans URL dans l\'exception ni le journal', () async {
      final logs = <(LogLevel, String)>[];
      AppLog.debugSink = (level, line) => logs.add((level, line));
      addTearDown(() => AppLog.debugSink = null);

      // Échec voulu dans le deuxième lot, avec une URL dans le message.
      await db.customStatement('''
        CREATE TRIGGER echec_test BEFORE INSERT ON channels
        WHEN new.position = 700
        BEGIN
          SELECT RAISE(ABORT, 'refus de http://stream.example.test/live/user/pass/700.ts');
        END
      ''');
      final progress = <ImportProgress>[];

      await expectLater(
        import(_generated(1000), progress: progress),
        throwsA(
          isA<PlaylistImportException>()
              .having(
                (e) => e.failure,
                'failure',
                PlaylistImportFailure.storage,
              )
              .having((e) => e.toString(), 'toString', isNot(contains('pass'))),
        ),
      );
      expect(progress.whereType<ImportInserted>().map((e) => e.inserted), [
        500,
      ]);
      expect(await channelCount(), 0);
      expect(await sourceCount(), 0);
      expect(logs.map((log) => log.$1), contains(LogLevel.error));
      expect(logs.map((log) => log.$2).join('\n'), contains('refus de'));
      expect(
        logs.map((log) => log.$2).join('\n'),
        isNot(contains('user/pass')),
      );
    });
  });

  group('Source créée avec ses chaînes (US01)', () {
    test(
      'playlist valide : source M3U, chaînes groupées dans l\'ordre',
      () async {
        final report = await import(fixtureBytes('valide.m3u'));

        final source = await db.select(db.sources).getSingle();
        expect(source.id, report.sourceId);
        expect(source.nom, 'Maison');
        expect(source.type, SourceKind.m3u);
        expect(
          source.url,
          _draft.url,
          reason: 'stockée telle quelle, ADR 0002',
        );
        expect(source.epgUrl, 'http://epg.example.test/guide.xml');
        expect(source.majLe!.isAtSameMomentAs(importedAt), isTrue);
        expect(source.active, isTrue);

        final rows = await (db.select(
          db.channels,
        )..orderBy([(c) => OrderingTerm.asc(c.position)])).get();
        expect(rows.map((r) => (r.position, r.nom, r.groupe)), [
          (0, 'Canal Nord HD', 'Généralistes'),
          (1, 'Atlas Info', 'Info'),
          (2, 'Horizon Sport', 'Sport'),
          (3, 'Découverte HD', 'Généralistes'),
          (4, 'Méridien', null),
          (5, 'Atlas Info Régions', 'Info'),
        ]);
        expect(rows.every((r) => r.sourceId == report.sourceId), isTrue);
        expect(rows[2].userAgent, 'Lecteur-Test/1.0');
        expect(report.epgUrl, 'http://epg.example.test/guide.xml');
      },
    );

    test('URL du guide saisie : prioritaire sur celle de la playlist; '
        'en-têtes de la source enregistrés', () async {
      await import(
        fixtureBytes('valide.m3u'),
        draft: const M3uSourceDraft(
          name: 'Maison',
          url: 'http://playlist.example.test/liste.m3u',
          epgUrl: 'http://epg.example.test/perso.xml',
          userAgent: 'Lecteur-Test/2.0',
          referer: 'http://portail.example.test/',
        ),
      );
      final source = await db.select(db.sources).getSingle();
      expect(source.epgUrl, 'http://epg.example.test/perso.xml');
      expect(source.userAgent, 'Lecteur-Test/2.0');
      expect(source.referer, 'http://portail.example.test/');
    });

    test('films et séries importés à part (RG7, RG8, US06, US07)', () async {
      final report = await import(fixtureBytes('mixte.m3u'));
      expect(report.channelCount, 3);
      expect(report.movieCount, 4);
      expect(report.seriesCount, 2);
      final names = await db.select(db.channels).map((r) => r.nom).get();
      expect(names, ['Atlas Info', 'Horizon Sport', 'Kids Planète']);
      final series = await db.select(db.series).map((r) => r.titre).get();
      expect(series, ['Les Sommets du monde', 'jeunesse']);
      final movies = await (db.select(
        db.vodItems,
      )..where((v) => v.type.equalsValue(VodKind.movie))).get();
      expect(
        [for (final movie in movies) (movie.titre, movie.categorie)],
        [
          ('Marée basse', 'Cinéma'),
          ('Planète océan', 'Docs'),
          ('Course de nuit', 'VOD Action'),
          ('Docs de minuit', 'FILMS 2026'),
        ],
      );
      expect(movies.every((m) => m.type == VodKind.movie), isTrue);
      expect(movies[2].genres, ',action,');
      expect(movies.first.extension, 'mp4');
    });

    test(
      'doublons d\'URL : première occurrence gardée, doublons comptés',
      () async {
        final report = await import(fixtureBytes('doublons.m3u'));
        expect(report.channelCount, 3);
        expect(report.duplicateCount, 1);
        expect(report.skippedCount, 1);
        final names = await db.select(db.channels).map((r) => r.nom).get();
        expect(names, ['Atlas Info', 'Horizon Sport', 'Canal Nord']);
      },
    );

    test(
      'entrées sans URL ignorées et comptées ; « Chaîne N » sans nom',
      () async {
        final report = await import(fixtureBytes('entree_sans_url.m3u'));
        expect(report.ignoredCount, 3);
        final names =
            await (db.select(db.channels)
                  ..orderBy([(c) => OrderingTerm.asc(c.position)]))
                .map((r) => r.nom)
                .get();
        expect(names, ['Canal Nord', 'kids.example', 'Chaîne 3']);
      },
    );

    test('BOM, CRLF et guillemets manquants importés', () async {
      expect((await import(fixtureBytes('bom_crlf.m3u'))).channelCount, 2);
      final report = await import(
        fixtureBytes('guillemets_manquants.m3u'),
        draft: const M3uSourceDraft(
          name: 'Autre',
          url: 'http://playlist.example.test/autre.m3u',
        ),
      );
      expect(report.channelCount, 3);
    });

    test('deux sources peuvent contenir la même chaîne (RG2)', () async {
      await import(fixtureBytes('valide.m3u'));
      await import(
        fixtureBytes('valide.m3u'),
        draft: const M3uSourceDraft(
          name: 'Bureau',
          url: 'http://playlist.example.test/liste.m3u',
        ),
      );
      expect(await sourceCount(), 2);
      expect(await channelCount(), 12);
    });
  });

  group('Refus sans plantage (US01)', () {
    test('page HTML : contenu non M3U, rien en base', () async {
      await expectLater(
        import(fixtureBytes('page.html')),
        failsWith(PlaylistImportFailure.notM3u),
      );
      expect(await sourceCount(), 0);
    });

    test('octets invalides : contenu non M3U', () async {
      await expectLater(
        import(Uint8List.fromList([0xFF, 0xFE, 0x00, 0x81, 0x0A])),
        failsWith(PlaylistImportFailure.notM3u),
      );
    });

    test('playlist sans chaîne : vide', () async {
      await expectLater(
        import(fixtureBytes('vide.m3u')),
        failsWith(PlaylistImportFailure.empty),
      );
      expect(await sourceCount(), 0);
    });

    test('films sans chaîne : acceptée (US06)', () async {
      final report = await import(fixtureBytes('films_seulement.m3u'));
      expect(report.channelCount, 0);
      expect(report.movieCount, 1);
      expect(report.seriesCount, 1);
      expect(await sourceCount(), 1);
    });

    test('séries seulement : acceptée (US07)', () async {
      final report = await import(fixtureBytes('series_seulement.m3u'));
      expect(report.channelCount, 0);
      expect(report.seriesCount, 1);
      expect(await sourceCount(), 1);
      final episodes = await db.select(db.vodItems).get();
      expect(
        [for (final e in episodes) (e.saison, e.episode)],
        [(1, 1), (1, 2)],
      );
    });

    test('nom déjà pris, sans tenir compte de la casse (RG1)', () async {
      await import(fixtureBytes('valide.m3u'));
      await expectLater(
        import(
          fixtureBytes('bom_crlf.m3u'),
          draft: const M3uSourceDraft(
            name: 'MAISON',
            url: 'http://playlist.example.test/autre.m3u',
          ),
        ),
        failsWith(PlaylistImportFailure.nameTaken),
      );
      expect(await sourceCount(), 1);
      expect(await channelCount(), 6);
      expect(await isSourceNameTaken(db, 'maison'), isTrue);
      expect(await isSourceNameTaken(db, 'Bureau'), isFalse);
    });

    test(
      'nom déjà pris dans une grosse playlist : refusé dans l\'isolate',
      () async {
        await import(fixtureBytes('valide.m3u'));
        await expectLater(
          import(_generated(2000)),
          failsWith(PlaylistImportFailure.nameTaken),
        );
        expect(await channelCount(), 6);
      },
    );
  });

  group('Essai du prototype (T07)', () {
    test('importe dans une base temporaire puis la supprime', () async {
      // Seconde base voulue (fichier temporaire), distincte de celle du
      // setUp : pas de risque de partage d'exécuteur.
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      addTearDown(
        () => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false,
      );
      final folder = await Directory.systemTemp.createTemp('dastv_t07_');
      addTearDown(() => folder.delete(recursive: true));

      final progress = <int>[];
      final report = await runImportPrototype(
        1200,
        (inserted, _) => progress.add(inserted),
        directory: () async => folder,
      );

      expect(report.channelCount, 1200);
      expect(progress, [500, 1000, 1200]);
      expect(folder.listSync(), isEmpty);
    });
  });
}
