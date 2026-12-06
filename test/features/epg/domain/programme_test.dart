import 'package:dastv/core/l10n/generated/app_localizations_fr.dart';
import 'package:dastv/features/epg/domain/programme.dart';
import 'package:dastv/features/epg/presentation/programme_labels.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../epg_fakes.dart';

/// Programme en cours, avancement et libellés (US04).
void main() {
  final l10n = AppLocalizationsFr();
  setUpAll(() => initializeDateFormatting('fr'));

  final journal = testProgramme(
    'Journal',
    DateTime(2026, 11, 27, 19, 30),
    category: 'Information',
  );

  group('Programme', () {
    test('en cours, fini, avancement et temps restant', () {
      final at = DateTime(2026, 11, 27, 20, 15);
      expect(journal.isLiveAt(at), isTrue);
      expect(journal.isPastAt(at), isFalse);
      expect(journal.progressAt(at), closeTo(0.75, 0.001));
      expect(journal.remainingAt(at), const Duration(minutes: 15));

      final after = DateTime(2026, 11, 27, 21);
      expect(journal.isLiveAt(after), isFalse);
      expect(journal.isPastAt(after), isTrue);
      expect(journal.progressAt(after), 1);
      expect(journal.remainingAt(after), Duration.zero);

      final before = DateTime(2026, 11, 27, 19);
      expect(journal.progressAt(before), 0);
      expect(journal.isLiveAt(before), isFalse);
    });

    test('ChannelSchedule : en cours puis suivants, passés ignorés', () {
      final programmes = [
        testProgramme('Avant', DateTime(2026, 11, 27, 18, 30)),
        journal,
        testProgramme('Débat', DateTime(2026, 11, 27, 20, 30)),
        testProgramme('Film', DateTime(2026, 11, 27, 21, 30)),
      ];
      final schedule = ChannelSchedule.at(
        programmes,
        DateTime(2026, 11, 27, 20),
      );
      expect(schedule.current?.title, 'Journal');
      expect([for (final p in schedule.upcoming) p.title], ['Débat', 'Film']);
      expect(schedule.next?.title, 'Débat');

      // Trou dans le guide : rien en cours, les suivants restent.
      final gap = ChannelSchedule.at(
        programmes.skip(2).toList(),
        DateTime(2026, 11, 27, 20),
      );
      expect(gap.current, isNull);
      expect(gap.next?.title, 'Débat');

      expect(ChannelSchedule.empty.current, isNull);
      expect(ChannelSchedule.empty.next, isNull);
    });
  });

  group('Libellés', () {
    test('horaires, durée, temps restant, détails', () {
      expect(programmeRange(l10n, journal), '19:30 – 20:30');
      expect(programmeDuration(l10n, const Duration(minutes: 55)), '55 min');
      expect(
        programmeDuration(l10n, const Duration(hours: 1, minutes: 5)),
        '1 h 05',
      );
      expect(
        programmeRemaining(l10n, const Duration(minutes: 34)),
        '34 min restantes',
      );
      expect(
        programmeRemaining(l10n, const Duration(seconds: 30)),
        '1 min restante',
      );
      expect(programmeDetails(l10n, journal), 'Information · 1 h 00');
    });

    test('jours du guide et moment d\'un programme à venir', () {
      final now = DateTime(2026, 11, 27, 20);
      expect(guideDayLabel(l10n, DateTime(2026, 11, 26), now), 'Hier');
      expect(guideDayLabel(l10n, DateTime(2026, 11, 27), now), 'Aujourd\'hui');
      expect(guideDayLabel(l10n, DateTime(2026, 11, 28), now), 'Demain');
      expect(guideDayLabel(l10n, DateTime(2026, 11, 29), now), 'Dim. 29');

      expect(
        programmeWhen(
          l10n,
          testProgramme('A', DateTime(2026, 11, 27, 22, 10)),
          now,
        ),
        '22:10',
      );
      expect(
        programmeWhen(
          l10n,
          testProgramme('B', DateTime(2026, 11, 28, 14, 5)),
          now,
        ),
        'Demain 14:05',
      );
      expect(
        programmeWhen(
          l10n,
          testProgramme('C', DateTime(2026, 11, 29, 10)),
          now,
        ),
        'Dim. 10:00',
      );
    });
  });
}
