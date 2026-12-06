import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/core/database/migrations.dart';
import 'package:dastv/core/utils/epg_key.dart';
import 'package:dastv/core/utils/name_normalizer.dart';
import 'package:dastv/features/epg/data/drift_epg_repository.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Lecture du guide en base (US04) : journée d'une chaîne, programme en
/// cours, recherche, purge RG5, et temps de la journée en cache.
void main() {
  late AppDatabase db;
  late DriftEpgRepository repository;
  late int maison;

  /// 20:00 heure locale, le 27/11/2026.
  final now = DateTime(2026, 11, 27, 20);
  final today = DateTime(2026, 11, 27);

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repository = DriftEpgRepository(db);
    maison = await _source(db, 'Maison');
  });
  tearDown(() => db.close());

  /// Chaîne de playlist et chaîne du guide de même tvg-id, rapprochées ;
  /// renvoie l'id de la chaîne du guide.
  Future<int> channel(int sourceId, String name, int position) async {
    final tvgId = '${epgNameKey(name)}.test';
    await db
        .into(db.channels)
        .insert(
          ChannelsCompanion.insert(
            sourceId: sourceId,
            streamUrl: 'http://stream.example.test/$sourceId/$position.ts',
            nom: name,
            nomNormalise: normalizeName(name),
            cleEpg: Value(epgNameKey(name)),
            position: position,
            tvgId: Value(tvgId),
          ),
        );
    final guideId = await db
        .into(db.epgChannels)
        .insert(
          EpgChannelsCompanion.insert(
            tvgId: tvgId,
            sourceId: Value(sourceId),
            cle: Value(epgNameKey(name)),
          ),
        );
    await db.customStatement(matchChannelsToGuideSql());
    return guideId;
  }

  Future<void> programme(
    int guideId,
    String title,
    DateTime start, {
    int minutes = 60,
  }) => db
      .into(db.programmes)
      .insert(
        ProgrammesCompanion.insert(
          epgChannelId: guideId,
          debutUtc: start.toUtc(),
          finUtc: start.add(Duration(minutes: minutes)).toUtc(),
          titre: title,
          titreNormalise: Value(normalizeName(title)),
        ),
      );

  group('Journée et programme en cours', () {
    test('journée d\'une chaîne : programmes qui chevauchent la journée, '
        'triés par début', () async {
      final canal = await channel(maison, 'Canal Nord', 0);
      await programme(canal, 'Nuit', today.subtract(const Duration(hours: 1)));
      await programme(canal, 'Matin', today.add(const Duration(hours: 8)));
      await programme(canal, 'Journal', today.add(const Duration(hours: 20)));
      await programme(canal, 'Demain', today.add(const Duration(hours: 25)));

      final day = await repository
          .watchProgrammes(
            canal,
            from: today.toUtc(),
            to: today.add(const Duration(days: 1)).toUtc(),
          )
          .first;
      // « Nuit » finit à minuit pile : hors de la journée.
      expect([for (final p in day) p.title], ['Matin', 'Journal']);
      expect(day.first.start, today.add(const Duration(hours: 8)).toUtc());
      expect(day.first.start.isUtc, isTrue);
    });

    test('programme en cours puis suivants, au plus limit', () async {
      final canal = await channel(maison, 'Canal Nord', 0);
      for (var hour = 17; hour < 24; hour++) {
        await programme(
          canal,
          '$hour h',
          today.add(Duration(hours: hour, minutes: 30)),
        );
      }
      final upcoming = await repository
          .watchUpcoming(canal, now: now.toUtc(), limit: 3)
          .first;
      expect([for (final p in upcoming) p.title], ['19 h', '20 h', '21 h']);
      expect(upcoming.first.isLiveAt(now.toUtc()), isTrue);
    });

    test('chaîne sans programme : liste vide, sans erreur', () async {
      final canal = await channel(maison, 'Canal Nord', 0);
      expect(
        await repository.watchUpcoming(canal, now: now.toUtc()).first,
        isEmpty,
      );
      expect(
        await repository
            .watchProgrammes(canal, from: today.toUtc(), to: now.toUtc())
            .first,
        isEmpty,
      );
    });
  });

  group('Guide présent', () {
    test('vrai seulement si une chaîne d\'une source active a des '
        'programmes', () async {
      expect(await repository.watchHasGuide().first, isFalse);
      final canal = await channel(maison, 'Canal Nord', 0);
      expect(await repository.watchHasGuide().first, isFalse);
      await programme(canal, 'Journal', now);
      expect(await repository.watchHasGuide().first, isTrue);
      await (db.update(db.sources)..where((s) => s.id.equals(maison))).write(
        const SourcesCompanion(active: Value(false)),
      );
      expect(await repository.watchHasGuide().first, isFalse);
    });
  });

  group('Recherche des programmes (US16)', () {
    test('en cours ou à venir, casse et accents ignorés, par début', () async {
      final canal = await channel(maison, 'Canal Nord', 0);
      final atlas = await channel(maison, 'Atlas Info', 1);
      await programme(canal, 'Les Sommets du monde', now);
      await programme(
        atlas,
        'Sommeil, le grand mystère',
        now.add(const Duration(hours: 18)),
      );
      await programme(
        canal,
        'Sommets passés',
        now.subtract(const Duration(hours: 3)),
      );
      await programme(canal, 'Autre chose', now);

      final found = await repository
          .watchSearch('SOMMÈ', now: now.toUtc())
          .first;
      expect(
        [for (final m in found) m.programme.title],
        ['Les Sommets du monde', 'Sommeil, le grand mystère'],
      );
      expect(
        [for (final m in found) m.channel.name],
        ['Canal Nord', 'Atlas Info'],
      );
    });

    test('sources désactivées exclues ; % et _ cherchés tels quels', () async {
      final bureau = await _source(db, 'Bureau');
      final canal = await channel(bureau, 'Canal Nord', 0);
      await programme(canal, 'Taux à 100 %', now);
      await programme(canal, 'Taux à 1000', now);
      expect(
        [
          for (final m
              in await repository.watchSearch('100 %', now: now.toUtc()).first)
            m.programme.title,
        ],
        ['Taux à 100 %'],
      );
      await (db.update(db.sources)..where((s) => s.id.equals(bureau))).write(
        const SourcesCompanion(active: Value(false)),
      );
      expect(
        await repository.watchSearch('taux', now: now.toUtc()).first,
        isEmpty,
      );
    });
  });

  test('purge RG5 : seuls la veille, le jour et les 2 jours suivants '
      'restent', () async {
    final canal = await channel(maison, 'Canal Nord', 0);
    for (final (title, day) in [
      ('Avant-hier', -2),
      ('Hier', -1),
      ('Aujourd\'hui', 0),
      ('Dans 2 jours', 2),
      ('Dans 3 jours', 3),
    ]) {
      await programme(canal, title, today.add(Duration(days: day, hours: 12)));
    }
    await repository.purge(now);
    final titles = [
      for (final row in await db.select(db.programmes).get()) row.titre,
    ];
    expect(titles, ['Hier', 'Aujourd\'hui', 'Dans 2 jours']);
  });

  test('journée d\'une chaîne en moins de 1 s, 300 chaînes × 4 jours en '
      'cache', () async {
    final guideIds = <int>[];
    for (var i = 0; i < 300; i++) {
      guideIds.add(await channel(maison, 'Chaîne $i', i));
    }
    // 4 jours de programmes de 30 min : 192 par chaîne, 57 600 en tout.
    final first = today.subtract(const Duration(days: 1));
    await db.batch((batch) {
      for (final guideId in guideIds) {
        for (var slot = 0; slot < 4 * 48; slot++) {
          final start = first.add(Duration(minutes: 30 * slot));
          batch.insert(
            db.programmes,
            ProgrammesCompanion.insert(
              epgChannelId: guideId,
              debutUtc: start.toUtc(),
              finUtc: start.add(const Duration(minutes: 30)).toUtc(),
              titre: 'Programme $slot',
              titreNormalise: Value('programme $slot'),
            ),
          );
        }
      }
    });

    // Le Guide charge une journée par ligne affichée : on mesure toutes les
    // chaînes, bien plus qu'un écran n'en montre.
    final watch = Stopwatch()..start();
    var total = 0;
    for (final guideId in guideIds) {
      total +=
          (await repository
                  .watchProgrammes(
                    guideId,
                    from: today.toUtc(),
                    to: today.add(const Duration(days: 1)).toUtc(),
                  )
                  .first)
              .length;
    }
    watch.stop();
    expect(total, 300 * 48);
    expect(watch.elapsed, lessThan(const Duration(seconds: 1)));
  });
}

Future<int> _source(AppDatabase db, String name) => db
    .into(db.sources)
    .insert(
      SourcesCompanion.insert(
        nom: name,
        type: SourceKind.m3u,
        url: 'http://$name.example.test/',
      ),
    );
