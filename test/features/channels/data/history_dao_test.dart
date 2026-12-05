import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/features/channels/data/drift_history_repository.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/channels/domain/history_repository.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DriftHistoryRepository history;
  late int sourceId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    history = DriftHistoryRepository(db);
    sourceId = await db
        .into(db.sources)
        .insert(
          SourcesCompanion.insert(
            nom: 'Maison',
            type: SourceKind.m3u,
            url: 'http://playlist.example.test/maison.m3u',
          ),
        );
  });
  tearDown(() => db.close());

  ChannelKey key(int n) =>
      ChannelKey(sourceId, 'http://stream.example.test/live/$n.ts');

  DateTime at(int minute) =>
      DateTime.utc(2026, 12, 5, 20).add(Duration(minutes: minute));

  Future<List<HistoryRow>> rows() => (db.select(
    db.history,
  )..orderBy([(h) => OrderingTerm.desc(h.vuLe)])).get();

  group('Historique de lecture (US02)', () {
    test('une lecture ajoute la clé stable source + URL', () async {
      await history.recordView(key(1), at: at(0));
      final all = await rows();
      expect(all, hasLength(1));
      expect(all.single.sourceId, sourceId);
      expect(all.single.streamUrl, key(1).streamUrl);
      expect(all.single.vuLe.isAtSameMomentAs(at(0)), isTrue);
    });

    test('sans doublon : revoir une chaîne met sa date à jour', () async {
      await history.recordView(key(1), at: at(0));
      await history.recordView(key(2), at: at(1));
      await history.recordView(key(1), at: at(2));
      final all = await rows();
      expect(all, hasLength(2));
      expect(all.first.streamUrl, key(1).streamUrl);
      expect(all.first.vuLe.isAtSameMomentAs(at(2)), isTrue);
    });

    test('50 entrées au plus : les plus anciennes partent', () async {
      for (var i = 0; i < maxHistoryEntries + 5; i++) {
        await history.recordView(key(i), at: at(i));
      }
      final all = await rows();
      expect(all, hasLength(maxHistoryEntries));
      expect(all.first.streamUrl, key(54).streamUrl);
      expect(all.last.streamUrl, key(5).streamUrl);
    });

    test('une chaîne ancienne revue reste dans les 50', () async {
      for (var i = 0; i < maxHistoryEntries; i++) {
        await history.recordView(key(i), at: at(i));
      }
      await history.recordView(key(0), at: at(100));
      await history.recordView(key(999), at: at(101));
      final urls = (await rows()).map((r) => r.streamUrl).toList();
      expect(urls, hasLength(maxHistoryEntries));
      expect(urls, contains(key(0).streamUrl));
      expect(urls, isNot(contains(key(1).streamUrl)));
    });

    test('supprimer la source vide son historique', () async {
      await history.recordView(key(1), at: at(0));
      await (db.delete(db.sources)..where((s) => s.id.equals(sourceId))).go();
      expect(await rows(), isEmpty);
    });
  });
}
