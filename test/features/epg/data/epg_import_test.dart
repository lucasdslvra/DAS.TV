import 'dart:io';

import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/core/network/network_client.dart';
import 'package:dastv/core/utils/app_log.dart';
import 'package:dastv/core/utils/name_normalizer.dart';
import 'package:dastv/features/epg/data/drift_epg_importer.dart';
import 'package:dastv/features/epg/domain/epg_importer.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../core/network/local_server.dart';

/// Guide XMLTV d'une source (critère 3 d'US05 : `xmltv.php` parsé
/// localement) : téléchargement, isolate, gzip, filtre, RG5.
void main() {
  late AppDatabase db;
  late LocalServer server;
  late NetworkClient client;
  late Directory temp;
  late List<int> guide;
  late int sourceId;
  final logs = <String>[];

  /// Midi le 27/11/2026 : fenêtre RG5 du 26 au 29 inclus, heure locale.
  final now = DateTime(2026, 11, 27, 12);

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    guide = File('test/fixtures/xmltv/guide.xml').readAsBytesSync();
  });

  setUp(() async {
    logs.clear();
    AppLog.debugSink = (level, line) => logs.add(line);
    db = AppDatabase(NativeDatabase.memory());
    temp = Directory.systemTemp.createTempSync('dastv-epg-test');
    client = NetworkClient(defaultHeaders: () => const SourceHeaders());
    server = await LocalServer.start((request) async {
      final response = request.response;
      switch (request.uri.path) {
        case '/xmltv.php':
          response.add(guide);
        case '/guide.xml.gz':
          response.add(gzip.encode(guide));
        case '/tronque.xml':
          response.add(guide.sublist(0, guide.length ~/ 2));
        case '/page.html':
          response.write('<html><body>Maintenance');
        case '/vide':
          break;
        default:
          response.statusCode = 500;
      }
      await response.close();
    });
    sourceId = await db
        .into(db.sources)
        .insert(
          SourcesCompanion.insert(
            nom: 'Fournisseur',
            type: SourceKind.xtream,
            url: 'http://fournisseur.example.test',
          ),
        );
    var position = 0;
    for (final (name, tvgId) in [
      ('Canal Nord', 'canalnord.fr'),
      ('Atlas Info', 'atlas.info'),
      // Sans tvg-id : rapprochée par son nom normalisé.
      ('Découverte HD', null),
      ('Chaîne 4', 'non.declaree'),
    ]) {
      await db
          .into(db.channels)
          .insert(
            ChannelsCompanion.insert(
              sourceId: sourceId,
              streamUrl: '/live/${1001 + position}.ts',
              nom: name,
              nomNormalise: normalizeName(name),
              position: position++,
              tvgId: Value(tvgId),
            ),
          );
    }
  });

  tearDown(() async {
    AppLog.debugSink = null;
    await server.close();
    client.close();
    await db.close();
    temp.deleteSync(recursive: true);
  });

  DriftEpgImporter importer() => DriftEpgImporter(
    db,
    client,
    temporaryDirectory: () async => temp,
    clock: () => now,
  );

  Future<int> import(String path, {List<double?>? progress}) =>
      importer().importForSource(
        sourceId: sourceId,
        url: server.url(path),
        secrets: const ['lecteur42', 'Mdp-Secret_9'],
        onProgress: progress?.add,
      );

  Future<List<String>> titles() async {
    final rows = await (db.select(
      db.programmes,
    )..orderBy([(p) => OrderingTerm(expression: p.id)])).get();
    return [for (final row in rows) row.titre];
  }

  test('xmltv.php : programmes des chaînes de la source, dans la fenêtre RG5, '
      'lus dans un isolate', () async {
    final progress = <double?>[];
    final count = await import('/xmltv.php', progress: progress);

    expect(count, 6);
    expect(await titles(), [
      'Le Journal du Nord',
      'Soirée Cinéma & Débat',
      'Atlas Matin',
      'Documentaire',
      'Sans fin annoncée',
      'Chaîne non déclarée mais dans la playlist',
    ]);
    expect(progress, isNotEmpty);

    final channels = await db.select(db.epgChannels).get();
    expect(channels.map((c) => c.tvgId).toSet(), {
      'canalnord.fr',
      'atlas.info',
      'decouverte.id',
      'non.declaree',
    });
    expect(channels.every((c) => c.sourceId == sourceId), isTrue);
    expect(
      channels.firstWhere((c) => c.tvgId == 'canalnord.fr').logo,
      'http://logos.example.test/canalnord.png',
    );

    final journal = await (db.select(
      db.programmes,
    )..where((p) => p.titre.equals('Le Journal du Nord'))).getSingle();
    expect(journal.debutUtc.toUtc(), DateTime.utc(2026, 11, 27, 19));
    expect(journal.finUtc.toUtc(), DateTime.utc(2026, 11, 27, 20));
    expect(journal.description, 'Les nouvelles de la région.');
    expect(journal.categorie, 'Information');
    expect(journal.image, 'http://images.example.test/journal.jpg');

    // Fichier temporaire supprimé.
    expect(temp.listSync(), isEmpty);
  });

  test('.xml.gz décompressé', () async {
    expect(await import('/guide.xml.gz'), 6);
  });

  test('un nouvel import remplace le guide précédent de la source', () async {
    await import('/xmltv.php');
    await import('/xmltv.php');
    expect(await titles(), hasLength(6));
    expect(await db.select(db.epgChannels).get(), hasLength(4));
  });

  test('fichier tronqué : ce qui précède la coupure est gardé', () async {
    final count = await import('/tronque.xml');
    expect(count, greaterThan(0));
    expect(count, lessThan(6));
  });

  test('contenu illisible ou vide : échec, le guide précédent reste', () async {
    await import('/xmltv.php');
    for (final path in ['/page.html', '/vide']) {
      await expectLater(
        import(path),
        throwsA(
          isA<EpgImportException>().having(
            (e) => e.failure,
            'failure',
            EpgImportFailure.invalid,
          ),
        ),
        reason: path,
      );
    }
    expect(await titles(), hasLength(6));
  });

  test('serveur en erreur : échec de téléchargement, sans URL ni '
      'identifiants dans le journal', () async {
    await expectLater(
      import('/absent'),
      throwsA(
        isA<EpgImportException>().having(
          (e) => e.failure,
          'failure',
          EpgImportFailure.download,
        ),
      ),
    );
    expect(logs, isNotEmpty);
    for (final line in logs) {
      expect(line, isNot(contains('Mdp-Secret_9')));
      expect(line, isNot(contains('lecteur42')));
    }
  });

  test('purge RG5 après l\'import, toutes sources confondues', () async {
    // Guide public (sans source) avec un programme d'il y a un mois.
    final channel = await db
        .into(db.epgChannels)
        .insert(EpgChannelsCompanion.insert(tvgId: 'canalnord.fr'));
    await db
        .into(db.programmes)
        .insert(
          ProgrammesCompanion.insert(
            epgChannelId: channel,
            debutUtc: DateTime.utc(2026, 10, 27, 19),
            finUtc: DateTime.utc(2026, 10, 27, 20),
            titre: 'Ancien programme',
          ),
        );
    await import('/xmltv.php');
    expect(await titles(), isNot(contains('Ancien programme')));
  });

  test('source supprimée : le guide part avec elle', () async {
    await import('/xmltv.php');
    await db.customStatement('PRAGMA foreign_keys = ON');
    await (db.delete(db.sources)..where((s) => s.id.equals(sourceId))).go();
    expect(await db.select(db.epgChannels).get(), isEmpty);
    expect(await db.select(db.programmes).get(), isEmpty);
  });

  test('epgWindow : de minuit la veille à minuit dans 3 jours', () {
    final window = epgWindow(now);
    expect(window.from, DateTime(2026, 11, 26).toUtc());
    expect(window.to, DateTime(2026, 11, 30).toUtc());
  });
}
