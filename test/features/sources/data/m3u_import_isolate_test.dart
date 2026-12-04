import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/core/utils/app_log.dart';
import 'package:dastv/features/sources/data/drift_playlist_importer.dart';
import 'package:dastv/features/sources/data/fake_playlist_generator.dart';
import 'package:dastv/features/sources/data/import_prototype_runner.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Compte les appels puis délègue au vrai `Isolate.run`.
final class _SpyRunner {
  int calls = 0;

  Future<R> call<R>(FutureOr<R> Function() task) {
    calls++;
    return Isolate.run(task);
  }
}

void main() {
  late AppDatabase db;
  late int sourceId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    sourceId = await db
        .into(db.sources)
        .insert(
          SourcesCompanion.insert(
            nom: 'Canal Test',
            type: SourceKind.m3u,
            url: 'http://playlist.example.test/canal.m3u',
          ),
        );
  });
  tearDown(() => db.close());

  Future<int> channelCount() => db.channels.count().getSingle();

  group('Playlist générée (T07)', () {
    test('10 000 entrées aux noms fictifs de la charte', () {
      final rows = prepareChannels(generateFakePlaylist(10000), 1);
      expect(rows, hasLength(10000));
      expect(
        rows.every(
          (row) =>
              fakeChannelNames.any((name) => row.nom.value.startsWith(name)),
        ),
        isTrue,
      );
      expect(
        rows.every(
          (row) => Uri.parse(row.streamUrl.value).host == 'stream.example.test',
        ),
        isTrue,
      );
      expect({for (final row in rows) row.streamUrl.value}, hasLength(10000));
    });
  });

  group('Parsing dans un isolate (T07)', () {
    test('passe par Isolate.run pour 10 000 entrées', () async {
      final spy = _SpyRunner();
      final report = await DriftPlaylistImporter(
        db,
        runIsolate: spy.call,
      ).importM3u(sourceId: sourceId, content: generateFakePlaylist(10000));
      expect(spy.calls, 1);
      expect(report.channelCount, 10000);
    });

    test('reste sur place sous 1 000 lignes', () async {
      final spy = _SpyRunner();
      await DriftPlaylistImporter(
        db,
        runIsolate: spy.call,
      ).importM3u(sourceId: sourceId, content: generateFakePlaylist(50));
      expect(spy.calls, 0);
      expect(await channelCount(), 50);
    });

    test('compte les lignes sans parcourir toute la playlist', () {
      expect(exceedsLines('a\n' * 999, isolateLineThreshold), isFalse);
      expect(exceedsLines('a\n' * 1000, isolateLineThreshold), isTrue);
    });
  });

  group('Insertion par lots de 500 (T07)', () {
    test(
      '20 lots pour 10 000 entrées, toutes en base et cherchables',
      () async {
        final progress = <(int, int)>[];
        final report = await DriftPlaylistImporter(db).importM3u(
          sourceId: sourceId,
          content: generateFakePlaylist(10000),
          onProgress: (inserted, total) => progress.add((inserted, total)),
        );

        expect(progress, [for (var i = 1; i <= 20; i++) (i * 500, 10000)]);
        expect(await channelCount(), 10000);
        expect(
          report.totalDuration,
          report.parseDuration + report.insertDuration,
        );

        // Les triggers FTS5 de T04 suivent l'import.
        final hits = await db
            .customSelect(
              "SELECT rowid FROM channels_fts WHERE channels_fts MATCH 'decouverte'",
            )
            .get();
        expect(hits, hasLength(2500));

        // Entrée 150 : en-têtes #EXTVLCOPT (1 sur 50) et catchup (1 sur 10).
        final first = await (db.select(
          db.channels,
        )..where((c) => c.position.equals(149))).getSingle();
        expect(first.nom, 'Découverte HD 150');
        expect(first.nomNormalise, 'decouverte hd 150');
        expect(first.groupe, 'Régions');
        expect(first.userAgent, 'Lecteur-Test/1.0');
        expect(first.referer, 'http://portail.example.test/');
        expect(first.catchupJours, 7);
      },
    );

    test('dernier lot partiel', () async {
      final progress = <int>[];
      await DriftPlaylistImporter(db).importM3u(
        sourceId: sourceId,
        content: generateFakePlaylist(1234),
        onProgress: (inserted, _) => progress.add(inserted),
      );
      expect(progress, [500, 1000, 1234]);
      expect(await channelCount(), 1234);
    });

    test('tout ou rien : un lot en échec annule les précédents, sans URL '
        'dans l\'exception', () async {
      final lines = <LogLevel>[];
      final logs = <String>[];
      AppLog.debugSink = (level, line) {
        lines.add(level);
        logs.add(line);
      };
      addTearDown(() => AppLog.debugSink = null);

      // Doublon de l'URL de l'entrée 1 en position 700 : contrainte
      // (source_id, stream_url) violée dans le deuxième lot.
      final playlist = generateFakePlaylist(1000)
          .replaceFirst('/live/user/pass/700.ts', '/live/user/pass/1.ts');
      final progress = <int>[];

      await expectLater(
        DriftPlaylistImporter(db).importM3u(
          sourceId: sourceId,
          content: playlist,
          onProgress: (inserted, _) => progress.add(inserted),
        ),
        throwsA(
          isA<PlaylistImportException>()
              .having((e) => e.stage, 'stage', ImportStage.insert)
              .having((e) => e.toString(), 'toString', isNot(contains('pass'))),
        ),
      );
      expect(progress, [500]);
      expect(await channelCount(), 0);
      expect(lines, contains(LogLevel.error));
      expect(logs.join('\n'), isNot(contains('user/pass')));
    });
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
