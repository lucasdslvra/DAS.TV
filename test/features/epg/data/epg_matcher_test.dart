import 'dart:convert';
import 'dart:io';

import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/core/network/network_client.dart';
import 'package:dastv/core/security/secure_vault.dart';
import 'package:dastv/features/channels/data/drift_channel_repository.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/epg/data/drift_epg_importer.dart';
import 'package:dastv/features/sources/data/drift_playlist_importer.dart';
import 'package:dastv/features/sources/data/drift_source_repository.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:dastv/features/sources/domain/source_naming.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../core/network/local_server.dart';

/// Rapprochement RG3 des chaînes d'une playlist M3U avec le guide de sa
/// source (US04, ADR 0025), et import du guide `url-tvg` de la playlist.
void main() {
  late AppDatabase db;
  late LocalServer server;
  late NetworkClient client;
  late Directory temp;
  late List<int> guide;

  /// Midi le 27/11/2026 : fenêtre RG5 du 26 au 29 inclus.
  final now = DateTime(2026, 11, 27, 12);

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    guide = File('test/fixtures/xmltv/guide.xml').readAsBytesSync();
  });

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    temp = Directory.systemTemp.createTempSync('dastv-epg-matcher');
    client = NetworkClient(defaultHeaders: () => const SourceHeaders());
    server = await LocalServer.start((request) async {
      if (request.uri.path == '/guide.xml.gz') {
        request.response.add(gzip.encode(guide));
      } else {
        request.response.statusCode = 404;
      }
      await request.response.close();
    });
  });

  tearDown(() async {
    await server.close();
    client.close();
    await db.close();
    temp.deleteSync(recursive: true);
  });

  DriftPlaylistImporter importer() => DriftPlaylistImporter(
    db,
    clock: () => now,
    epg: DriftEpgImporter(
      db,
      client,
      temporaryDirectory: () async => temp,
      clock: () => now,
    ),
  );

  Future<ImportReport> import(
    String name,
    String playlist, {
    List<ImportProgress>? progress,
  }) => importer().importNewSource(
    draft: M3uSourceDraft(name: name, url: 'http://$name.example.test/'),
    bytes: utf8.encode(playlist),
    untitledName: 'Chaîne {n}',
    onProgress: progress?.add,
  );

  String playlist(String header, List<String> entries) => [
    header,
    for (final (index, entry) in entries.indexed) ...[
      entry,
      'http://stream.example.test/$index.ts',
    ],
  ].join('\n');

  /// `guideId` de chaque chaîne active, par nom, dans l'ordre des sources.
  Future<Map<String, int?>> guideIds() async => {
    for (final channel in await DriftChannelRepository(
      db,
    ).watchChannels(const AllChannels()).first)
      '${channel.sourceId}:${channel.name}': channel.guideId,
  };

  /// Id des chaînes du guide, par tvg-id.
  Future<Map<String, int>> guideChannels() async => {
    for (final row in await db.select(db.epgChannels).get()) row.tvgId: row.id,
  };

  test('M3U : le guide url-tvg est importé, chaque chaîne rapprochée par '
      'tvg-id puis par nom normalisé (RG3)', () async {
    final progress = <ImportProgress>[];
    final report = await import(
      'Maison',
      playlist('#EXTM3U url-tvg="${server.url('/guide.xml.gz')}"', [
        // tvg-id connu du guide.
        '#EXTINF:-1 tvg-id="canalnord.fr",Canal Nord HD',
        // Sans tvg-id : nom sans accent ni mention de qualité.
        '#EXTINF:-1,DECOUVERTE FHD',
        // tvg-id inconnu du guide : repli sur le nom (écart validé).
        '#EXTINF:-1 tvg-id="atlas.inconnu",Atlas-Info',
        // Aucune correspondance : rien, sans erreur.
        '#EXTINF:-1,Horizon Sport',
        // « +1 » gardé : chaîne décalée distincte de Canal Nord.
        '#EXTINF:-1,Canal Nord +1',
      ]),
      progress: progress,
    );

    expect(report.guide?.programmeCount, greaterThan(0));
    expect(progress.whereType<ImportGuide>(), isNotEmpty);
    final epg = await guideChannels();
    final source = report.sourceId;
    expect(await guideIds(), {
      '$source:Canal Nord HD': epg['canalnord.fr'],
      '$source:DECOUVERTE FHD': epg['decouverte.id'],
      '$source:Atlas-Info': epg['atlas.info'],
      '$source:Horizon Sport': null,
      '$source:Canal Nord +1': null,
    });
  });

  test('le guide d\'une source ne sert pas aux chaînes d\'une autre '
      'source', () async {
    final maison = await import(
      'Maison',
      playlist('#EXTM3U url-tvg="${server.url('/guide.xml.gz')}"', [
        '#EXTINF:-1 tvg-id="atlas.info",Atlas Info',
      ]),
    );
    final bureau = await import(
      'Bureau',
      playlist('#EXTM3U', ['#EXTINF:-1 tvg-id="atlas.info",Atlas Info']),
    );
    expect(bureau.guide, isNull);
    final ids = await guideIds();
    expect(ids['${maison.sourceId}:Atlas Info'], isNotNull);
    expect(ids['${bureau.sourceId}:Atlas Info'], isNull);
  });

  test('guide injoignable : la playlist est importée quand même, sans '
      'guide', () async {
    final report = await import(
      'Maison',
      playlist('#EXTM3U url-tvg="${server.url('/absent.xml')}"', [
        '#EXTINF:-1 tvg-id="canalnord.fr",Canal Nord',
      ]),
    );
    expect(report.channelCount, 1);
    expect(report.guide?.failed, isTrue);
    expect((await guideIds()).values, [null]);
  });

  test('rafraîchir la playlist garde le rapprochement', () async {
    final report = await import(
      'Maison',
      playlist('#EXTM3U url-tvg="${server.url('/guide.xml.gz')}"', [
        '#EXTINF:-1 tvg-id="canalnord.fr",Canal Nord',
      ]),
    );
    await importer().refreshSource(
      sourceId: report.sourceId,
      bytes: utf8.encode(
        playlist('#EXTM3U url-tvg="${server.url('/guide.xml.gz')}"', [
          '#EXTINF:-1 tvg-id="canalnord.fr",Canal Nord',
          '#EXTINF:-1,Atlas Info',
        ]),
      ),
      untitledName: 'Chaîne {n}',
    );
    final epg = await guideChannels();
    expect(await guideIds(), {
      '${report.sourceId}:Canal Nord': epg['canalnord.fr'],
      '${report.sourceId}:Atlas Info': epg['atlas.info'],
    });
  });

  test(
    'la source indique si elle a un guide (« Guide : fournisseur »)',
    () async {
      final maison = await import(
        'Maison',
        playlist('#EXTM3U url-tvg="${server.url('/guide.xml.gz')}"', [
          '#EXTINF:-1 tvg-id="canalnord.fr",Canal Nord',
        ]),
      );
      final bureau = await import(
        'Bureau',
        playlist('#EXTM3U', ['#EXTINF:-1,Atlas Info']),
      );
      final sources = DriftSourceRepository(db, SecureVault());
      expect((await sources.find(maison.sourceId))?.hasGuide, isTrue);
      expect((await sources.find(bureau.sourceId))?.hasGuide, isFalse);
    },
  );

  test('guide local (US04) : ni l\'ajout ni le rafraîchissement ne le '
      'remplacent par le url-tvg de la playlist', () async {
    final withTvg = playlist(
      '#EXTM3U url-tvg="${server.url('/guide.xml.gz')}"',
      ['#EXTINF:-1 tvg-id="canalnord.fr",Canal Nord'],
    );
    final report = await importer().importNewSource(
      draft: M3uSourceDraft(
        name: 'Maison',
        url: 'http://maison.example.test/',
        epgUrl: localFileSourceUrl('guide-maison.xml'),
      ),
      bytes: utf8.encode(withTvg),
      untitledName: 'Chaîne {n}',
    );
    expect(report.guide, isNull);
    final refreshed = await importer().refreshSource(
      sourceId: report.sourceId,
      bytes: utf8.encode(withTvg),
      untitledName: 'Chaîne {n}',
    );
    expect(refreshed.guide, isNull);
    expect(await db.select(db.epgChannels).get(), isEmpty);
    final source = await DriftSourceRepository(
      db,
      SecureVault(),
    ).find(report.sourceId);
    expect(source?.epgUrl, 'file:///guide-maison.xml');
    expect(source?.localGuideName, 'guide-maison.xml');
  });

  test('guideUrl : http et https seulement', () {
    expect(guideUrl('http://guide.example.test/a.xml'), isNotNull);
    expect(guideUrl('https://guide.example.test/a.xml.gz'), isNotNull);
    expect(guideUrl('file:///tmp/guide.xml'), isNull);
    expect(guideUrl('pas une url'), isNull);
    expect(guideUrl(null), isNull);
  });
}
