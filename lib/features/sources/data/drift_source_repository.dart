import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/security/secure_vault.dart';
import '../../../core/utils/app_log.dart';
import '../domain/playlist_importer.dart';
import '../domain/source.dart';
import '../domain/source_repository.dart';
import '../domain/xtream_account.dart';
import 'drift_playlist_importer.dart' show isSourceNameTaken;

/// Sources dans drift (RG1), identifiants Xtream dans le coffre (RG6).
final class DriftSourceRepository implements SourceRepository {
  DriftSourceRepository(this._db, this._vault);

  final AppDatabase _db;
  final SecureVault _vault;

  @override
  Future<bool> isNameTaken(String name) => isSourceNameTaken(_db, name);

  @override
  Future<String> availableName(String base) async {
    if (!await isNameTaken(base)) return base;
    for (var n = 2; ; n++) {
      final candidate = '$base ($n)';
      if (!await isNameTaken(candidate)) return candidate;
    }
  }

  @override
  Stream<bool> watchHasSources() =>
      _db.sources.count().watchSingle().map((count) => count > 0);

  @override
  Stream<int> watchActiveCount() =>
      _db.sources.count(where: (s) => s.active.equals(true)).watchSingle();

  Selectable<Source> _sources({int? id}) => _db
      .customSelect(
        'SELECT s.*, '
        '(SELECT COUNT(*) FROM channels c WHERE c.source_id = s.id) '
        'AS nb_chaines, '
        // Guide importé (US04) : au moins un programme pour la source.
        'EXISTS (SELECT 1 FROM programmes p '
        'JOIN epg_channels e ON e.id = p.epg_channel_id '
        'WHERE e.source_id = s.id) AS a_guide, '
        // Guide par défaut (ADR 0026) : une chaîne au moins y est rapprochée.
        'EXISTS (SELECT 1 FROM channels c '
        'JOIN epg_channels e ON e.id = c.epg_channel_id '
        'WHERE c.source_id = s.id AND e.source_id IS NULL) AS guide_defaut '
        'FROM sources s '
        '${id == null ? '' : 'WHERE s.id = ?1 '}'
        'ORDER BY s.id',
        variables: [if (id != null) Variable.withInt(id)],
        readsFrom: {_db.sources, _db.channels, _db.epgChannels, _db.programmes},
      )
      .asyncMap((row) async {
        final source = await _db.sources.mapFromRow(row);
        return _toSource(
          source,
          row.read<int>('nb_chaines'),
          hasGuide: row.read<bool>('a_guide'),
          usesDefaultGuide: row.read<bool>('guide_defaut'),
        );
      });

  @override
  Stream<List<Source>> watchSources() => _sources().watch();

  @override
  Future<Source?> find(int id) => _sources(id: id).getSingleOrNull();

  @override
  Future<void> setActive(int id, {required bool active}) =>
      (_db.update(_db.sources)..where((s) => s.id.equals(id))).write(
        SourcesCompanion(active: Value(active)),
      );

  @override
  Future<String?> xtreamUsername(int id) async {
    try {
      return (await _vault.read(id))?.username;
    } on VaultException catch (error) {
      AppLog.warning(
        'Lecture des identifiants : coffre inaccessible',
        error: error,
      );
      return null;
    }
  }

  @override
  Future<void> update(int id, SourceEdit edit) async {
    // Nom vérifié d'abord : un nom déjà pris ne touche pas au coffre.
    await _updateRow(id, edit);
    final username = edit.username;
    if (username != null) await _storeCredentials(id, username, edit);
  }

  /// Range les identifiants de « Modifier » : le mot de passe du coffre est
  /// gardé si aucun nouveau n'est saisi.
  Future<void> _storeCredentials(
    int id,
    String username,
    SourceEdit edit,
  ) async {
    try {
      final password = edit.newPassword ?? (await _vault.read(id))?.password;
      if (password == null) {
        throw const PlaylistImportException(
          PlaylistImportFailure.credentialsMissing,
        );
      }
      await _vault.write(
        id,
        SourceCredentials(username: username, password: password),
      );
    } on VaultException catch (error) {
      AppLog.warning(
        'Modification des identifiants : coffre inaccessible',
        error: error,
      );
      throw const PlaylistImportException(PlaylistImportFailure.vault);
    }
  }

  Future<void> _updateRow(int id, SourceEdit edit) => _db.transaction(() async {
    final taken = await _db
        .customSelect(
          'SELECT COUNT(*) AS n FROM sources '
          'WHERE nom = ?1 COLLATE NOCASE AND id <> ?2',
          variables: [Variable.withString(edit.name), Variable.withInt(id)],
          readsFrom: {_db.sources},
        )
        .getSingle();
    if (taken.read<int>('n') > 0) throw const SourceNameTakenException();
    await (_db.update(_db.sources)..where((s) => s.id.equals(id))).write(
      SourcesCompanion(
        nom: Value(edit.name),
        url: Value(edit.url),
        epgUrl: Value(edit.epgUrl),
        userAgent: Value(edit.userAgent),
        referer: Value(edit.referer),
      ),
    );
  });

  @override
  Future<void> delete(int id) async {
    final source = await (_db.select(
      _db.sources,
    )..where((s) => s.id.equals(id))).getSingleOrNull();
    if (source == null) return;
    // Chaînes, favoris et historique partent en cascade.
    await (_db.delete(_db.sources)..where((s) => s.id.equals(id))).go();
    if (source.type != SourceKind.xtream) return;
    try {
      await _vault.delete(id);
    } on VaultException catch (error) {
      // La source est supprimée : des identifiants restés dans le coffre ne
      // sont plus lus par personne. L'exception ne porte aucun secret.
      AppLog.warning(
        'Suppression de la source : coffre inaccessible',
        error: error,
      );
    }
  }
}

Source _toSource(
  SourceRow row,
  int channelCount, {
  required bool hasGuide,
  bool usesDefaultGuide = false,
}) => Source(
  id: row.id,
  name: row.nom,
  type: switch (row.type) {
    SourceKind.m3u => SourceType.m3u,
    SourceKind.xtream => SourceType.xtream,
  },
  url: row.url,
  epgUrl: row.epgUrl,
  userAgent: row.userAgent,
  referer: row.referer,
  updatedAt: row.majLe,
  active: row.active,
  channelCount: channelCount,
  hasGuide: hasGuide,
  usesDefaultGuide: usesDefaultGuide,
  accountStatus: XtreamAccountStatus.fromStored(row.statutCompte),
  expiresAt: row.expireLe,
  maxConnections: row.connexionsMax,
);
