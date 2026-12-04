import 'package:dastv/core/database/app_database.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime.utc(2026, 12, 4, 20);

Matcher _violates(String constraint) => throwsA(
  isA<SqliteException>().having(
    (e) => e.message,
    'message',
    contains(constraint),
  ),
);

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<int> addSource(String nom, {SourceKind type = SourceKind.m3u}) => db
      .into(db.sources)
      .insert(
        SourcesCompanion.insert(
          nom: nom,
          type: type,
          url: 'http://playlist.example.test/$nom.m3u',
        ),
      );

  Future<int> addChannel(int sourceId, String nom, {String? streamUrl}) => db
      .into(db.channels)
      .insert(
        ChannelsCompanion.insert(
          sourceId: sourceId,
          streamUrl: streamUrl ?? 'http://stream.example.test/$nom.m3u8',
          nom: nom,
          nomNormalise: nom.toLowerCase(),
          position: 0,
        ),
      );

  Future<List<String>> search(String query) async {
    final rows = await db
        .customSelect(
          'SELECT c.nom FROM channels_fts f '
          'JOIN channels c ON c.id = f.rowid '
          'WHERE channels_fts MATCH ? ORDER BY c.nom',
          variables: [Variable.withString(query)],
        )
        .get();
    return [for (final row in rows) row.read<String>('nom')];
  }

  group('schéma', () {
    test('crée les tables MVP, la table FTS5 et leurs index', () async {
      final rows = await db
          .customSelect(
            "SELECT type, name FROM sqlite_schema WHERE name NOT LIKE 'sqlite_%'",
          )
          .get();
      final objects = {
        for (final row in rows)
          '${row.read<String>('type')}:${row.read<String>('name')}',
      };
      expect(
        objects,
        containsAll([
          'table:sources',
          'table:channels',
          'table:favorites',
          'table:history',
          'table:settings',
          'table:channels_fts',
          'index:sources_nom_unique',
          'index:channels_tvg_id',
          'index:favorites_ajoute_le',
          'index:history_vu_le',
          'trigger:channels_fts_insert',
          'trigger:channels_fts_update',
          'trigger:channels_fts_delete',
        ]),
      );
    });

    test('active les clés étrangères à l\'ouverture', () async {
      final row = await db.customSelect('PRAGMA foreign_keys').getSingle();
      expect(row.read<int>('foreign_keys'), 1);
    });
  });

  group('sources (RG1)', () {
    test('valeurs par défaut : active, jamais rafraîchie', () async {
      final id = await addSource('Ma playlist', type: SourceKind.xtream);
      final source = await (db.select(
        db.sources,
      )..where((s) => s.id.equals(id))).getSingle();
      expect(source.type, SourceKind.xtream);
      expect(source.active, isTrue);
      expect(source.majLe, isNull);
      expect(source.epgUrl, isNull);
    });

    test('le nom est unique, sans tenir compte de la casse', () async {
      await addSource('Ma playlist');
      await expectLater(() => addSource('Ma playlist'), _violates('UNIQUE'));
      await expectLater(() => addSource('MA PLAYLIST'), _violates('UNIQUE'));
      await addSource('Autre playlist');
    });
  });

  group('chaînes (RG2)', () {
    test('source + URL de flux est unique', () async {
      final source = await addSource('A');
      await addChannel(source, 'Canal Nord', streamUrl: 'http://s.test/1');
      await expectLater(
        () =>
            addChannel(source, 'Canal Nord bis', streamUrl: 'http://s.test/1'),
        _violates('UNIQUE'),
      );
    });

    test('deux sources peuvent contenir la même chaîne', () async {
      final a = await addSource('A');
      final b = await addSource('B');
      await addChannel(a, 'Canal Nord', streamUrl: 'http://s.test/1');
      await addChannel(b, 'Canal Nord', streamUrl: 'http://s.test/1');
      expect(await db.select(db.channels).get(), hasLength(2));
    });

    test('une chaîne doit appartenir à une source existante', () async {
      await expectLater(
        () => addChannel(42, 'Atlas Info'),
        _violates('FOREIGN KEY'),
      );
    });

    test('en-têtes propres à la chaîne (#EXTVLCOPT)', () async {
      final source = await addSource('A');
      await db
          .into(db.channels)
          .insert(
            ChannelsCompanion.insert(
              sourceId: source,
              streamUrl: 'http://s.test/2',
              nom: 'Atlas Info',
              nomNormalise: 'atlas info',
              position: 1,
              userAgent: const Value('Lecteur/1.0'),
              referer: const Value('http://portail.example.test/'),
              catchupJours: const Value(7),
            ),
          );
      final channel = await db.select(db.channels).getSingle();
      expect(channel.userAgent, 'Lecteur/1.0');
      expect(channel.referer, 'http://portail.example.test/');
      expect(channel.catchupJours, 7);
    });
  });

  group('recherche FTS5 sur le nom', () {
    test('insensible à la casse et aux accents, par préfixe', () async {
      final source = await addSource('A');
      await addChannel(source, 'Télé Nord');
      await addChannel(source, 'Canal Été');
      await addChannel(source, 'Atlas Info');

      expect(await search('tele'), ['Télé Nord']);
      expect(await search('TÉLÉ'), ['Télé Nord']);
      expect(await search('ete'), ['Canal Été']);
      expect(await search('at*'), ['Atlas Info']);
    });

    test('suit les modifications et les suppressions', () async {
      final source = await addSource('A');
      final id = await addChannel(source, 'Canal Nord');

      await (db.update(db.channels)..where((c) => c.id.equals(id))).write(
        const ChannelsCompanion(nom: Value('Canal Sud')),
      );
      expect(await search('nord'), isEmpty);
      expect(await search('sud'), ['Canal Sud']);

      await (db.delete(db.channels)..where((c) => c.id.equals(id))).go();
      expect(await search('sud'), isEmpty);
    });

    test('l\'index reste cohérent avec la table', () async {
      final source = await addSource('A');
      for (var i = 0; i < 20; i++) {
        await addChannel(source, 'Chaîne $i');
      }
      await (db.delete(
        db.channels,
      )..where((c) => c.id.isSmallerThanValue(5))).go();
      await db.customStatement(
        "INSERT INTO channels_fts (channels_fts, rank) VALUES ('integrity-check', 1)",
      );
    });
  });

  group('favoris et historique (clé stable source + URL)', () {
    test('un favori par chaîne, indépendant de l\'id de la chaîne', () async {
      final source = await addSource('A');
      final url = 'http://s.test/1';
      await db
          .into(db.favorites)
          .insert(
            FavoritesCompanion.insert(
              sourceId: source,
              streamUrl: url,
              ajouteLe: _now,
            ),
          );
      await expectLater(
        () => db
            .into(db.favorites)
            .insert(
              FavoritesCompanion.insert(
                sourceId: source,
                streamUrl: url,
                ajouteLe: _now,
              ),
            ),
        _violates('UNIQUE'),
      );

      // Rafraîchissement complet : les chaînes sont recréées, le favori reste.
      await addChannel(source, 'Canal Nord', streamUrl: url);
      await db.delete(db.channels).go();
      await addChannel(source, 'Canal Nord', streamUrl: url);
      expect(await db.select(db.favorites).get(), hasLength(1));
    });

    test('l\'historique n\'a qu\'une ligne par chaîne', () async {
      final source = await addSource('A');
      Future<void> watch(DateTime at) => db
          .into(db.history)
          .insertOnConflictUpdate(
            HistoryCompanion.insert(
              sourceId: source,
              streamUrl: 'http://s.test/1',
              vuLe: at,
            ),
          );
      await watch(_now);
      await watch(_now.add(const Duration(hours: 1)));
      final rows = await db.select(db.history).get();
      expect(rows, hasLength(1));
      expect(rows.single.vuLe.toUtc(), _now.add(const Duration(hours: 1)));
    });

    test(
      'supprimer une source supprime ses chaînes, favoris et historique',
      () async {
        final a = await addSource('A');
        final b = await addSource('B');
        for (final source in [a, b]) {
          await addChannel(source, 'Canal Nord', streamUrl: 'http://s.test/1');
          await db
              .into(db.favorites)
              .insert(
                FavoritesCompanion.insert(
                  sourceId: source,
                  streamUrl: 'http://s.test/1',
                  ajouteLe: _now,
                ),
              );
          await db
              .into(db.history)
              .insert(
                HistoryCompanion.insert(
                  sourceId: source,
                  streamUrl: 'http://s.test/1',
                  vuLe: _now,
                ),
              );
        }

        await (db.delete(db.sources)..where((s) => s.id.equals(a))).go();

        expect((await db.select(db.channels).get()).map((c) => c.sourceId), [
          b,
        ]);
        expect((await db.select(db.favorites).get()).map((f) => f.sourceId), [
          b,
        ]);
        expect((await db.select(db.history).get()).map((h) => h.sourceId), [b]);
        expect(await search('nord'), ['Canal Nord']);
      },
    );
  });

  group('réglages (ADR 0003)', () {
    test('une valeur JSON par clé', () async {
      Future<void> put(String valeur) => db
          .into(db.settings)
          .insertOnConflictUpdate(
            SettingsCompanion.insert(cle: 'theme', valeur: valeur, majLe: _now),
          );
      await put('"dark"');
      await put('"light"');
      final rows = await db.select(db.settings).get();
      expect(rows, hasLength(1));
      expect(rows.single.valeur, '"light"');
      await expectLater(
        () => db
            .into(db.settings)
            .insert(
              SettingsCompanion.insert(
                cle: 'theme',
                valeur: '"dark"',
                majLe: _now,
              ),
            ),
        _violates('UNIQUE'),
      );
    });
  });
}
