import 'dart:convert';

import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/features/player/domain/audio_language.dart';
import 'package:dastv/features/player/domain/player_service.dart';
import 'package:dastv/features/player/presentation/live_player_controller.dart';
import 'package:dastv/features/settings/data/drift_settings_repository.dart';
import 'package:dastv/features/settings/presentation/settings_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../data/player_fakes.dart';
import 'live_player_fakes.dart';

const _fre = MediaTrack(id: '1', kind: MediaTrackKind.audio, language: 'fre');
const _eng = MediaTrack(id: '2', kind: MediaTrackKind.audio, language: 'eng');
const _none = MediaTrack(id: '3', kind: MediaTrackKind.audio);

void main() {
  group('Codes de langue ISO 639', () {
    test('639-1, 639-2/B, 639-2/T et région ramenés à 639-1', () {
      for (final code in ['fr', 'fre', 'fra', 'FR', 'fr-CA', 'fr_BE']) {
        expect(normalizeLanguageCode(code), 'fr', reason: code);
      }
      expect(normalizeLanguageCode('ger'), 'de');
      expect(normalizeLanguageCode('deu'), 'de');
      expect(normalizeLanguageCode('eng'), 'en');
      expect(normalizeLanguageCode('qaa'), 'qaa');
    });

    test('code vide ou indéterminé : aucune langue', () {
      for (final code in [null, '', '  ', 'und', 'mul', 'zxx']) {
        expect(normalizeLanguageCode(code), isNull, reason: '$code');
      }
    });
  });

  group('Piste de la langue préférée', () {
    test('trouvée quel que soit le format du code', () {
      expect(preferredAudioTrack([_fre, _eng], 'en'), _eng);
      expect(preferredAudioTrack([_fre, _eng], 'fra'), _fre);
    });

    test('absente, ou piste sans code : aucune sélection forcée', () {
      expect(preferredAudioTrack([_fre, _eng], 'de'), isNull);
      expect(preferredAudioTrack([_none], 'fr'), isNull);
      expect(preferredAudioTrack([_fre], null), isNull);
    });
  });

  group('Au démarrage de la lecture (décision US02)', () {
    late PlayerTestBed bed;

    setUp(() => bed = PlayerTestBed());

    Future<void> startWith(MediaTracks tracks, {String app = 'fr'}) async {
      final container = bed.container();
      await container
          .read(livePlayerProvider.notifier)
          .start(testGroup, 0, appLanguage: app);
      await flush();
      bed.engine.emitTracks(tracks);
      await flush();
    }

    test('réglage « anglais » : la piste anglaise est choisie', () async {
      bed.settings.audio = 'en';
      await startWith(
        const MediaTracks(audio: [_fre, _eng], selectedAudioId: '1'),
      );
      expect(bed.engine.audioSelections, ['2']);
    });

    test(
      'réglage changé dans Réglages (US15) : vaut au démarrage suivant',
      () async {
        final container = bed.container();
        await container
            .read(settingsControllerProvider.notifier)
            .setAudioLanguage('en');
        await container
            .read(livePlayerProvider.notifier)
            .start(testGroup, 0, appLanguage: 'fr');
        await flush();
        bed.engine.emitTracks(
          const MediaTracks(audio: [_fre, _eng], selectedAudioId: '1'),
        );
        await flush();
        expect(bed.engine.audioSelections, ['2']);
        expect(bed.settings.saved.last.audioLanguage, 'en');
      },
    );

    test('piste sans code de langue : aucune sélection forcée', () async {
      bed.settings.audio = 'fr';
      await startWith(const MediaTracks(audio: [_none], selectedAudioId: '3'));
      expect(bed.engine.audioSelections, isEmpty);
    });

    test('sans réglage : la langue de l\'app', () async {
      await startWith(
        const MediaTracks(audio: [_eng, _fre], selectedAudioId: '2'),
      );
      expect(bed.engine.audioSelections, ['1']);
    });

    test('langue déjà choisie par le flux : rien à faire', () async {
      await startWith(
        const MediaTracks(audio: [_fre, _eng], selectedAudioId: '1'),
      );
      expect(bed.engine.audioSelections, isEmpty);
    });

    test('langue absente du flux : piste par défaut du flux', () async {
      bed.settings.audio = 'de';
      await startWith(
        const MediaTracks(audio: [_fre, _eng], selectedAudioId: '1'),
        app: 'en',
      );
      expect(bed.engine.audioSelections, isEmpty);
    });

    test('appliquée une fois : un choix manuel n\'est pas annulé', () async {
      bed.settings.audio = 'en';
      await startWith(
        const MediaTracks(audio: [_fre, _eng], selectedAudioId: '1'),
      );
      bed.engine.emitTracks(
        const MediaTracks(audio: [_fre, _eng], selectedAudioId: '1'),
      );
      await flush();
      expect(bed.engine.audioSelections, ['2']);
    });
  });

  group('Réglage enregistré (table settings, clé audio_language)', () {
    late AppDatabase db;
    late DriftSettingsRepository settings;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      settings = DriftSettingsRepository(db);
    });
    tearDown(() => db.close());

    Future<void> store(String value) => db
        .into(db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(
            cle: SettingKeys.audioLanguage,
            valeur: value,
            majLe: DateTime.utc(2026, 12, 5),
          ),
        );

    test('absent : langue de l\'app', () async {
      expect((await settings.load()).audioLanguage, isNull);
    });

    test('code enregistré en JSON', () async {
      await store(jsonEncode('en'));
      expect((await settings.load()).audioLanguage, 'en');
    });

    test('valeur illisible ou vide : langue de l\'app', () async {
      await store('pas du json');
      expect((await settings.load()).audioLanguage, isNull);
      await store(jsonEncode(''));
      expect((await settings.load()).audioLanguage, isNull);
      await store(jsonEncode(42));
      expect((await settings.load()).audioLanguage, isNull);
    });
  });
}
