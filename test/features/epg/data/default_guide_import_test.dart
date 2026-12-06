import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/core/network/network_client.dart';
import 'package:dastv/core/security/secure_vault.dart';
import 'package:dastv/core/utils/app_version.dart';
import 'package:dastv/features/channels/data/drift_channel_repository.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/epg/data/drift_default_guide_store.dart';
import 'package:dastv/features/epg/data/drift_epg_importer.dart';
import 'package:dastv/features/epg/domain/epg_importer.dart';
import 'package:dastv/features/sources/data/drift_playlist_importer.dart';
import 'package:dastv/features/sources/data/drift_source_repository.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../core/network/local_server.dart';

/// Guide par défaut (US04, ADR 0026) : repli pour les chaînes sans guide
/// propre, un seul guide gardé, fichier inchangé non relu, chaînes inutiles
/// retirées, place rendue à l'appareil.
void main() {
  late AppDatabase db;
  late LocalServer server;
  late NetworkClient client;
  late Directory temp;
  late List<int> sourceGuide;
  late List<int> defaultGuide;
  late String etag;
  late int downloads;
  late int maison;
  late int bureau;

  /// Midi le 27/11/2026 : fenêtre RG5 du 26 au 29 inclus.
  final now = DateTime(2026, 11, 27, 12);

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    sourceGuide = File('test/fixtures/xmltv/guide.xml').readAsBytesSync();
    defaultGuide = gzip.encode(
      File('test/fixtures/xmltv/guide_defaut.xml').readAsBytesSync(),
    );
  });

  DriftEpgImporter importer() => DriftEpgImporter(
    db,
    client,
    temporaryDirectory: () async => temp,
    clock: () => now,
  );

  String playlist(String header, List<String> entries) => [
    header,
    for (final (index, entry) in entries.indexed) ...[
      entry,
      'http://stream.example.test/$index.ts',
    ],
  ].join('\n');

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    temp = Directory.systemTemp.createTempSync('dastv-default-guide');
    etag = '"v1"';
    downloads = 0;
    // En-têtes des réglages : jamais envoyés au service tiers.
    client = NetworkClient(
      defaultHeaders: () => const SourceHeaders(
        userAgent: 'Lecteur-Perso/1.0',
        referer: 'http://portail.example.test/',
      ),
    );
    server = await LocalServer.start((request) async {
      final response = request.response;
      switch (request.uri.path) {
        case '/source.xml':
          response.add(sourceGuide);
        case '/defaut.xml.gz':
          if (request.headers.value('if-none-match') == etag) {
            response.statusCode = 304;
          } else {
            downloads++;
            response.headers.set('etag', etag);
            response.add(defaultGuide);
          }
        default:
          response.statusCode = 500;
      }
      await response.close();
    });
    final playlists = DriftPlaylistImporter(
      db,
      clock: () => now,
      epg: importer(),
    );
    // Maison a son propre guide ; Bureau n'en a pas.
    maison = (await playlists.importNewSource(
      draft: const M3uSourceDraft(
        name: 'Maison',
        url: 'http://maison.example.test/',
      ),
      bytes: utf8.encode(
        playlist('#EXTM3U url-tvg="${server.url('/source.xml')}"', [
          '#EXTINF:-1 tvg-id="canalnord.fr",Canal Nord',
        ]),
      ),
      untitledName: 'Chaîne {n}',
    )).sourceId;
    bureau = (await playlists.importNewSource(
      draft: const M3uSourceDraft(
        name: 'Bureau',
        url: 'http://bureau.example.test/',
      ),
      bytes: utf8.encode(
        playlist('#EXTM3U', [
          '#EXTINF:-1,Horizon Sport',
          '#EXTINF:-1,Méridien HD',
          '#EXTINF:-1 tvg-id="atlas.info",Atlas Info',
          '#EXTINF:-1 tvg-id="canalnord.fr",Canal Nord',
        ]),
      ),
      untitledName: 'Chaîne {n}',
    )).sourceId;
  });

  tearDown(() async {
    await server.close();
    client.close();
    await db.close();
    temp.deleteSync(recursive: true);
  });

  Uri guideUrl() => server.url('/defaut.xml.gz');

  Future<DefaultGuideImport> importDefault({String? withEtag}) =>
      importer().importDefaultGuide(url: guideUrl(), etag: withEtag);

  /// tvg-id de la chaîne de guide retenue par chaque chaîne, et la source
  /// de ce guide (`null` : guide par défaut).
  Future<Map<String, (String?, int?)>> matches() async {
    final guides = {
      for (final row in await db.select(db.epgChannels).get())
        row.id: (row.tvgId, row.sourceId),
    };
    return {
      for (final channel in await DriftChannelRepository(
        db,
      ).watchChannels(const AllChannels()).first)
        '${channel.sourceId == maison ? 'Maison' : 'Bureau'}:${channel.name}':
            channel.guideId == null ? (null, null) : guides[channel.guideId]!,
    };
  }

  Future<List<String>> titles() async => [
    for (final row in await (db.select(
      db.programmes,
    )..orderBy([(p) => OrderingTerm(expression: p.titre)])).get())
      row.titre,
  ];

  test('repli pour les chaînes sans guide propre ; le guide de la source '
      'passe d\'abord ; homonymes et chaînes inutiles retirés', () async {
    final result = await importDefault();

    expect(
      result,
      isA<DefaultGuideImported>()
          .having((r) => r.programmes, 'programmes', 4)
          .having((r) => r.etag, 'etag', '"v1"'),
    );
    expect(await matches(), {
      // Guide de sa source, pas celui par défaut.
      'Maison:Canal Nord': ('canalnord.fr', maison),
      // Sans pays de l'appareil : le premier homonyme du fichier.
      'Bureau:Horizon Sport': ('horizon.sport.be', null),
      'Bureau:Méridien HD': ('meridien.fr', null),
      'Bureau:Atlas Info': ('atlas.info', null),
      'Bureau:Canal Nord': ('canalnord.fr', null),
    });
    final defaults = await (db.select(
      db.epgChannels,
    )..where((e) => e.sourceId.isNull())).get();
    expect(defaults.map((e) => e.tvgId).toSet(), {
      'horizon.sport.be',
      'meridien.fr',
      'atlas.info',
      'canalnord.fr',
    }, reason: 'homonyme d\'un autre pays et chaîne inutile retirés');
    expect(
      await titles(),
      containsAll(['Le Journal du Nord', 'Méridien Soir']),
    );
    expect(await titles(), isNot(contains('Programme inutile')));
    expect(await titles(), isNot(contains('Sport français')));
    expect(await titles(), isNot(contains('Trop tard pour la fenêtre RG5')));

    // Horaires rangés comme ceux de drift.
    final soir = await (db.select(
      db.programmes,
    )..where((p) => p.titre.equals('Méridien Soir'))).getSingle();
    expect(soir.debutUtc.toUtc(), DateTime.utc(2026, 11, 27, 19));
    expect(soir.finUtc.toUtc(), DateTime.utc(2026, 11, 27, 20));
    expect(soir.titreNormalise, 'meridien soir');

    final sources = DriftSourceRepository(db, SecureVault());
    expect((await sources.find(bureau))?.usesDefaultGuide, isTrue);
    expect((await sources.find(bureau))?.hasGuide, isFalse);
    expect((await sources.find(maison))?.usesDefaultGuide, isFalse);

    // Service tiers : User-Agent générique de l'app, sans le Referer ni le
    // User-Agent des réglages.
    final request = server.requests.last;
    expect(request.value('user-agent'), defaultUserAgent);
    expect(request.value('referer'), isNull);
  });

  test('pays de l\'appareil : l\'homonyme de ce pays est préféré', () async {
    await DriftDefaultGuideStore(db).saveCountry('FR');
    await importDefault();
    expect((await matches())['Bureau:Horizon Sport'], (
      'horizon.sport.fr',
      null,
    ));
    expect(await titles(), contains('Sport français'));
    expect(await titles(), isNot(contains('Sport belge')));
  });

  test('un nouvel import remplace le précédent : rien ne s\'empile', () async {
    await importDefault();
    final first = await db.select(db.programmes).get();
    etag = '"v2"';
    await importDefault(withEtag: '"v1"');
    expect(downloads, 2);
    expect(await db.select(db.programmes).get(), hasLength(first.length));
    final defaults = await (db.select(
      db.epgChannels,
    )..where((e) => e.sourceId.isNull())).get();
    expect(defaults, hasLength(4));
  });

  test('progression suivie par l\'interface (objets non transférables '
      'entre isolates) : la lecture se lance quand même', () async {
    // Comme le contrôleur Riverpod : un écouteur qui tient des objets
    // qu'un isolate ne peut pas recevoir.
    final unsendable = ReceivePort();
    addTearDown(unsendable.close);
    final progress = <double?>[];
    final result = await importer().importDefaultGuide(
      url: guideUrl(),
      onProgress: (value) {
        unsendable.sendPort;
        progress.add(value);
      },
    );
    expect(result, isA<DefaultGuideImported>());
    expect(progress.last, 1);
    expect(progress.where((p) => p != null && p > 0.5), isNotEmpty);
  });

  test('deux imports simultanés : aucun ne casse l\'autre', () async {
    final results = await Future.wait([importDefault(), importDefault()]);
    expect(results, everyElement(isA<DefaultGuideImported>()));
    final defaults = await (db.select(
      db.epgChannels,
    )..where((e) => e.sourceId.isNull())).get();
    expect(defaults, hasLength(4));
  });

  test('fichier inchangé (304) : rien n\'est téléchargé ni relu', () async {
    await importDefault();
    final before = await titles();
    expect(await importDefault(withEtag: '"v1"'), isA<DefaultGuideUnchanged>());
    expect(downloads, 1);
    expect(await titles(), before);
  });

  test('fichier téléchargé supprimé, même en échec ; l\'ancien guide '
      'reste', () async {
    await importDefault();
    expect(temp.listSync(), isEmpty);
    final before = await titles();
    await expectLater(
      importer().importDefaultGuide(url: server.url('/absent.xml')),
      throwsA(
        isA<EpgImportException>().having(
          (e) => e.failure,
          'failure',
          EpgImportFailure.download,
        ),
      ),
    );
    expect(temp.listSync(), isEmpty);
    expect(await titles(), before);
  });

  test('retrait : guide par défaut effacé, chaînes sans programme, le '
      'guide des sources reste', () async {
    await importDefault();
    await importer().clearDefaultGuide();
    final matched = await matches();
    expect(matched['Maison:Canal Nord'], ('canalnord.fr', maison));
    expect(matched['Bureau:Méridien HD'], (null, null));
    expect(
      await (db.select(
        db.epgChannels,
      )..where((e) => e.sourceId.isNull())).get(),
      isEmpty,
    );
    expect(await titles(), isNot(contains('Méridien Soir')));
    expect(await titles(), contains('Le Journal du Nord'));
  });

  test('fichiers temporaires d\'un import interrompu supprimés, les autres '
      'gardés', () async {
    final left = File('${temp.path}/${epgTemporaryFilePrefix}default-1.xml')
      ..writeAsStringSync('<tv>');
    final other = File('${temp.path}/notes.txt')..writeAsStringSync('à garder');
    await importer().deleteTemporaryFiles();
    expect(left.existsSync(), isFalse);
    expect(other.existsSync(), isTrue);
  });

  test('place libre rendue à l\'appareil (VACUUM) au-delà d\'un quart de '
      'la base', () async {
    await importDefault();
    // Beaucoup de programmes, puis leur suppression : pages libres.
    final channel = (await (db.select(
      db.epgChannels,
    )..limit(1)).getSingle()).id;
    await db.batch((b) {
      for (var i = 0; i < 5000; i++) {
        b.insert(
          db.programmes,
          ProgrammesCompanion.insert(
            epgChannelId: channel,
            debutUtc: DateTime.utc(2026, 11, 27),
            finUtc: DateTime.utc(2026, 11, 27, 1),
            titre: 'Programme de remplissage $i ${'x' * 200}',
          ),
        );
      }
    });
    await db.customStatement(
      "DELETE FROM programmes WHERE titre LIKE 'Programme de remplissage%'",
    );
    Future<int> freePages() async =>
        (await db.customSelect('PRAGMA freelist_count').getSingle()).read<int>(
          'freelist_count',
        );
    expect(await freePages(), greaterThan(0));
    expect(await reclaimFreeSpace(db, minBytes: 1 << 40), isFalse);
    expect(await reclaimFreeSpace(db, minBytes: 0), isTrue);
    expect(await freePages(), 0);
    expect(await reclaimFreeSpace(db, minBytes: 0), isFalse);
  });
}
