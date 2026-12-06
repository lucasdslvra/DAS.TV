import 'dart:convert';

import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/core/security/secure_vault.dart';
import 'package:dastv/core/utils/app_log.dart';
import 'package:dastv/features/channels/data/drift_favorites_repository.dart';
import 'package:dastv/features/channels/data/drift_history_repository.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/sources/data/drift_playlist_importer.dart';
import 'package:dastv/features/sources/data/drift_source_repository.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

const _playlist = '''
#EXTM3U
#EXTINF:-1 group-title="Info",Canal Nord
http://stream.example.test/1.ts
#EXTINF:-1 group-title="Info",Atlas Info
http://stream.example.test/2.ts
''';

const _credentials = SourceCredentials(
  username: 'lecteur',
  password: 'motdepasse-secret',
);

/// Coffre dont la suppression échoue, avec un message qui cite un secret.
class _FailingDelete extends FlutterSecureStorage {
  const _FailingDelete();

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => throw PlatformException(
    code: 'failure',
    message: 'cannot delete motdepasse-secret',
  );
}

/// US11 : supprimer une source efface ses chaînes, ses favoris, son
/// historique et ses identifiants du coffre.
void main() {
  late AppDatabase db;
  late SecureVault vault;
  late DriftSourceRepository sources;

  Future<int> import(String name) async =>
      (await DriftPlaylistImporter(db).importNewSource(
        draft: M3uSourceDraft(name: name, url: 'http://$name.example.test/'),
        bytes: utf8.encode(_playlist),
        untitledName: 'Chaîne {n}',
      )).sourceId;

  Future<void> watchAndFavorite(int sourceId) async {
    final key = ChannelKey(sourceId, 'http://stream.example.test/1.ts');
    final at = DateTime.utc(2026, 12, 6);
    await DriftFavoritesRepository(db).add(key, at: at);
    await DriftHistoryRepository(db).recordView(key, at: at);
  }

  Future<int> count(TableInfo<Table, Object?> table, int sourceId) async {
    final row = await db
        .customSelect(
          'SELECT COUNT(*) AS n FROM ${table.actualTableName} '
          'WHERE ${table.actualTableName == 'sources' ? 'id' : 'source_id'} '
          '= ?1',
          variables: [Variable.withInt(sourceId)],
        )
        .getSingle();
    return row.read<int>('n');
  }

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    vault = SecureVault();
    db = AppDatabase(NativeDatabase.memory());
    sources = DriftSourceRepository(db, vault);
  });
  tearDown(() => db.close());

  test('efface la source, ses chaînes, ses favoris et son historique ; '
      'les autres sources restent', () async {
    final maison = await import('Maison');
    final bureau = await import('Bureau');
    await watchAndFavorite(maison);
    await watchAndFavorite(bureau);

    await sources.delete(maison);

    for (final table in <TableInfo<Table, Object?>>[
      db.sources,
      db.channels,
      db.favorites,
      db.history,
    ]) {
      expect(await count(table, maison), 0, reason: table.actualTableName);
      expect(await count(table, bureau), greaterThan(0));
    }
    expect(
      [for (final s in await sources.watchSources().first) s.name],
      ['Bureau'],
    );
    // Le nom est libre de nouveau.
    expect(await sources.isNameTaken('Maison'), isFalse);
  });

  test('source Xtream : ses identifiants quittent le coffre', () async {
    final id = await db
        .into(db.sources)
        .insert(
          SourcesCompanion.insert(
            nom: 'Fournisseur',
            type: SourceKind.xtream,
            url: 'http://serveur.example.test:8080',
          ),
        );
    await vault.write(id, _credentials);
    await vault.write(id + 1, _credentials);

    await sources.delete(id);

    expect(await vault.read(id), isNull);
    expect(await vault.read(id + 1), _credentials);
    expect(await count(db.sources, id), 0);
  });

  test('coffre inaccessible : la source est quand même supprimée, aucun '
      'secret dans le journal', () async {
    final logs = <String>[];
    AppLog.debugSink = (level, line) => logs.add(line);
    addTearDown(() => AppLog.debugSink = null);
    final failing = DriftSourceRepository(
      db,
      SecureVault(const _FailingDelete()),
    );
    final id = await db
        .into(db.sources)
        .insert(
          SourcesCompanion.insert(
            nom: 'Fournisseur',
            type: SourceKind.xtream,
            url: 'http://serveur.example.test:8080',
          ),
        );

    await failing.delete(id);

    expect(await count(db.sources, id), 0);
    expect(logs.join('\n'), contains('coffre inaccessible'));
    expect(logs.join('\n'), isNot(contains('motdepasse-secret')));
  });

  test('source M3U : le coffre n\'est pas sollicité', () async {
    final id = await import('Maison');
    final untouched = DriftSourceRepository(
      db,
      SecureVault(const _FailingDelete()),
    );
    final logs = <String>[];
    AppLog.debugSink = (level, line) => logs.add(line);
    addTearDown(() => AppLog.debugSink = null);

    await untouched.delete(id);

    expect(await count(db.sources, id), 0);
    expect(logs.join('\n'), isNot(contains('coffre')));
  });

  test('source déjà supprimée : sans effet', () async {
    await sources.delete(42);
    expect(await sources.watchSources().first, isEmpty);
  });
}
