import 'dart:io';

import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/core/network/network_client.dart';
import 'package:dastv/core/security/secure_vault.dart';
import 'package:dastv/core/utils/app_log.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/epg/data/drift_epg_importer.dart';
import 'package:dastv/features/sources/data/drift_source_repository.dart';
import 'package:dastv/features/sources/data/drift_xtream_importer.dart';
import 'package:dastv/features/sources/data/source_stream_locator.dart';
import 'package:dastv/features/sources/data/xtream_api.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:dastv/features/sources/domain/source.dart';
import 'package:dastv/features/sources/domain/xtream_importer.dart';
import 'package:dastv/features/sources/domain/xtream_server.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../features/sources/data/xtream_fake_server.dart';

/// RG6 : les identifiants Xtream ne vont qu'au coffre. Ni la base ni le
/// journal ne les contiennent, après un ajout, un rafraîchissement, une
/// modification, des échecs et la préparation d'une lecture.
void main() {
  late AppDatabase db;
  late FakeXtreamServer server;
  late NetworkClient client;
  late SecureVault vault;
  late Directory temp;
  final logs = <String>[];
  const newPassword = 'Nouveau-Mdp_7';

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  setUp(() async {
    logs.clear();
    AppLog.debugSink = (level, line) => logs.add(line);
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    server = await FakeXtreamServer.start();
    client = NetworkClient(defaultHeaders: () => const SourceHeaders());
    vault = SecureVault();
    temp = Directory.systemTemp.createTempSync('dastv-rg6-test');
  });

  tearDown(() async {
    AppLog.debugSink = null;
    client.close();
    await server.close();
    await db.close();
    temp.deleteSync(recursive: true);
  });

  /// Toutes les valeurs de toutes les tables, en texte.
  Future<String> dumpDatabase() async {
    final tables = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name NOT LIKE 'sqlite_%'",
        )
        .get();
    final buffer = StringBuffer();
    for (final table in tables) {
      final name = table.read<String>('name');
      final rows = await db.customSelect('SELECT * FROM "$name"').get();
      for (final row in rows) {
        buffer.writeln('$name ${row.data.values.join(' | ')}');
      }
    }
    return buffer.toString();
  }

  void expectNoSecret(String text, {required String where}) {
    for (final secret in [fakeUsername, fakePassword, newPassword]) {
      expect(text, isNot(contains(secret)), reason: '$secret dans $where');
    }
  }

  test('ajout, rafraîchissement, modification, échecs et lecture', () async {
    final importer = DriftXtreamImporter(
      db,
      XtreamApi(client),
      vault,
      DriftEpgImporter(db, client, temporaryDirectory: () async => temp),
    );
    final draft = XtreamSourceDraft(
      name: 'Fournisseur',
      server: normalizeXtreamServer(server.base.toString())!,
      credentials: const SourceCredentials(
        username: fakeUsername,
        password: fakePassword,
      ),
    );

    // Ajout réussi (la réponse du compte recopie les identifiants).
    final report = await importer.importNewSource(
      draft: draft,
      untitledName: 'Chaîne {n}',
    );

    // Rafraîchissement réussi, puis en échec côté guide et côté chaînes.
    await importer.refreshSource(
      sourceId: report.sourceId,
      untitledName: 'Chaîne {n}',
    );
    server.xmltvStatus = 500;
    await importer.refreshSource(
      sourceId: report.sourceId,
      untitledName: 'Chaîne {n}',
    );
    server.streams = 'pas du JSON $fakePassword';
    await expectLater(
      importer.refreshSource(
        sourceId: report.sourceId,
        untitledName: 'Chaîne {n}',
      ),
      throwsA(isA<PlaylistImportException>()),
    );

    // Refus avec un message qui recopie les identifiants envoyés.
    const wrongPassword = 'Mauvais-Mdp_1';
    server.rejected =
        '{"user_info":{"auth":0,"message":"$fakeUsername / $wrongPassword"}}';
    Object? rejected;
    try {
      await importer.importNewSource(
        draft: XtreamSourceDraft(
          name: 'Autre',
          server: draft.server,
          credentials: const SourceCredentials(
            username: fakeUsername,
            password: wrongPassword,
          ),
        ),
        untitledName: 'Chaîne {n}',
      );
    } on PlaylistImportException catch (error) {
      rejected = error;
    }
    expect(rejected, isA<PlaylistImportException>());
    final message = (rejected! as PlaylistImportException).serverMessage;
    expect(message, '*** / ***');
    expect(logs.join('\n'), isNot(contains(wrongPassword)));
    expectNoSecret('$rejected', where: 'l\'exception');

    // Modification des identifiants dans « Modifier ».
    final repository = DriftSourceRepository(db, vault);
    await repository.update(
      report.sourceId,
      SourceEdit(
        name: 'Fournisseur',
        url: xtreamServerUrl(draft.server),
        username: fakeUsername,
        newPassword: newPassword,
      ),
    );
    expect((await vault.read(report.sourceId))?.password, newPassword);
    expect(await repository.xtreamUsername(report.sourceId), fakeUsername);

    // Préparation d'une lecture : l'URL contient les identifiants, mais ni
    // la chaîne, ni son toString, ni le journal.
    final row = await (db.select(db.channels)..limit(1)).getSingle();
    final channel = Channel(
      sourceId: row.sourceId,
      streamUrl: row.streamUrl,
      name: row.nom,
      position: row.position,
    );
    final located = await SourceStreamLocator(db, vault).locate(channel.key);
    expect(located.url.toString(), contains(newPassword));
    expect(located.secrets, containsAll([fakeUsername, newPassword]));
    expectNoSecret('$located $channel', where: 'toString');

    // Bilan.
    expectNoSecret(await dumpDatabase(), where: 'la base');
    expect(logs, isNotEmpty);
    expectNoSecret(logs.join('\n'), where: 'le journal');
    expect(temp.listSync(), isEmpty, reason: 'fichier temporaire du guide');
  });
}
