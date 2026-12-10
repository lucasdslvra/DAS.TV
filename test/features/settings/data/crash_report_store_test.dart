import 'dart:io';

import 'package:dastv/app/crash_reporting.dart';
import 'package:dastv/core/utils/app_version.dart';
import 'package:dastv/features/settings/data/file_crash_report_store.dart';
import 'package:dastv/features/settings/domain/app_settings.dart';
import 'package:dastv/features/settings/domain/crash_report.dart';
import 'package:dastv/features/settings/presentation/crash_reports_screen.dart';
import 'package:dastv/features/settings/presentation/settings_providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../core/design/verre_harness.dart';
import '../../player/presentation/live_player_fakes.dart';
import '../presentation/settings_fakes.dart';
import '../presentation/settings_harness.dart';

/// Flux fictif avec identifiants, comme une URL Xtream.
const _secretUrl =
    'http://fournisseur.example.test:8080/live/jdupont/s3cr3t/1.ts';

void main() {
  setUpAll(loadInter);

  group('Rapports de plantage locaux (ADR 0005)', () {
    late Directory folder;
    late DateTime now;
    late FileCrashReportStore store;

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('dastv_crash_');
      addTearDown(() => folder.delete(recursive: true));
      now = DateTime.utc(2026, 12, 6, 10);
      store = FileCrashReportStore(
        directory: () async => folder,
        clock: () => now,
        system: 'linux test',
      );
    });

    test(
      'écrit version, date, système, erreur et pile, secrets masqués',
      () async {
        await store.record(
          StateError('ouverture impossible : $_secretUrl?password=s3cr3t'),
          StackTrace.fromString('#0 open ($_secretUrl)\n#1 main'),
        );
        final [report] = await store.list();
        expect(report.createdAt, now);
        expect(report.text, contains('DAStv $appVersion'));
        expect(report.text, contains('Date: 2026-12-06T10:00:00.000Z'));
        expect(report.text, contains('System: linux test'));
        expect(report.text, contains('Stack trace:'));
        expect(report.summary, startsWith('Bad state: ouverture impossible'));
        expect(report.text, contains('http://fournisseur.example.test:8080/…'));
        expect(report.text, isNot(contains('jdupont')));
        expect(report.text, isNot(contains('s3cr3t')));
      },
    );

    test('garde les 5 derniers, du plus récent au plus ancien', () async {
      for (var i = 0; i < 7; i++) {
        now = DateTime.utc(2026, 12, 6, 10, i);
        await store.record(StateError('panne $i'), null);
      }
      final reports = await store.list();
      expect(reports, hasLength(CrashReportRepository.maxReports));
      expect(reports.map((r) => r.summary), [
        for (var i = 6; i >= 2; i--) 'Bad state: panne $i',
      ]);
      expect(folder.listSync(), hasLength(5));
    });

    test('deux plantages à la même microseconde : deux rapports', () async {
      await store.record(StateError('a'), null);
      await store.record(StateError('b'), null);
      expect(await store.list(), hasLength(2));
    });

    test('rapport tronqué au-delà de la longueur maximale', () async {
      await store.record(StateError('x' * 50000), null);
      final [report] = await store.list();
      expect(
        report.text.length,
        lessThanOrEqualTo(FileCrashReportStore.maxLength + 3),
      );
    });

    test('deleteAll efface tout', () async {
      await store.record(StateError('a'), null);
      await store.deleteAll();
      expect(await store.list(), isEmpty);
    });
  });

  group('Réglage « Rapports de plantage »', () {
    late FakeSettings settings;
    late FakeCrashReports reports;
    late ProviderContainer container;

    setUp(() {
      settings = FakeSettings();
      reports = FakeCrashReports([testCrashReport(1)]);
      container = ProviderContainer(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(settings),
          initialSettingsProvider.overrideWith((ref) => settings.value),
          crashReportRepositoryProvider.overrideWithValue(reports),
        ],
      );
      addTearDown(container.dispose);
    });

    test('désactivé par défaut : aucune erreur enregistrée', () async {
      expect(AppSettings.defaults.crashReports, isFalse);
      reportUncaughtError(container, StateError('panne'), null);
      await pumpEventQueue();
      expect(reports.recorded, isEmpty);
    });

    test('activé : chaque erreur non rattrapée est enregistrée', () async {
      await container
          .read(settingsControllerProvider.notifier)
          .setCrashReports(true);
      reportUncaughtError(container, StateError('panne'), StackTrace.current);
      await pumpEventQueue();
      expect(reports.recorded, hasLength(1));
      expect(settings.saved.last.crashReports, isTrue);
    });

    test('désactivé de nouveau : les rapports gardés sont effacés', () async {
      final controller = container.read(settingsControllerProvider.notifier);
      await controller.setCrashReports(true);
      await controller.setCrashReports(false);
      expect(reports.deletions, 1);
      expect(reports.reports, isEmpty);
    });
  });

  group('Ticket GitHub pré-rempli', () {
    test('nouveau ticket du dépôt, titre et rapport pré-remplis', () {
      final url = githubIssueUrl(testCrashReport(1));
      expect(url.toString(), startsWith('$githubRepositoryUrl/issues/new?'));
      expect(url.queryParameters['title'], 'Crash: StateError: panne 1');
      expect(
        url.queryParameters['body'],
        contains('Error: StateError: panne 1'),
      );
    });

    test('rapport tronqué pour tenir dans l\'URL', () {
      final url = githubIssueUrl(
        testCrashReport(2, text: 'Error: é${' trace' * 4000}'),
      );
      expect(url.toString().length, lessThanOrEqualTo(githubIssueUrlMaxLength));
      expect(url.queryParameters['body'], contains('Error: é'));
    });
  });

  group('Écran des rapports', () {
    late SettingsAppHarness h;

    setUp(() {
      h = SettingsAppHarness();
      h.screen.settings.value = const AppSettings(crashReports: true);
      h.settings.crashReports.reports.addAll([
        testCrashReport(2),
        testCrashReport(1),
      ]);
    });

    Future<void> openReport(WidgetTester tester) async {
      await h.pump(tester);
      await tester.tap(find.text('Voir les rapports'));
      await tester.pumpAndSettle();
      expect(find.byType(CrashReportsScreen), findsOneWidget);
      await tester.tap(find.text('StateError: panne 2'));
      await tester.pumpAndSettle();
    }

    testWidgets('Réglages : interrupteur actif et nombre de rapports', (
      tester,
    ) async {
      await h.pump(tester);
      expect(find.text('2 rapports'), findsOneWidget);
    });

    testWidgets('désactivé : pas d\'accès aux rapports', (tester) async {
      h.screen.settings.value = AppSettings.defaults;
      await h.pump(tester);
      expect(find.text('Rapports de plantage'), findsOneWidget);
      expect(find.text('Voir les rapports'), findsNothing);
    });

    testWidgets('voir : liste puis texte du rapport', (tester) async {
      await openReport(tester);
      expect(find.text('Rapport de plantage'), findsOneWidget);
      expect(find.textContaining('System: linux'), findsOneWidget);
    });

    testWidgets('copier dans le presse-papiers', (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await openReport(tester);
      await tester.tap(find.text('Copier'));
      await tester.pump();
      expect(copied, testCrashReport(2).text);
      expect(find.text('Rapport copié'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('signaler sur GitHub : le navigateur s\'ouvre sur le ticket, '
        'rien n\'est envoyé par l\'app', (tester) async {
      await openReport(tester);
      await tester.tap(find.text('Signaler sur GitHub'));
      await tester.pumpAndSettle();
      expect(h.settings.urls.opened, [githubIssueUrl(testCrashReport(2))]);
    });

    testWidgets('navigateur indisponible : message', (tester) async {
      h.settings.urls.succeeds = false;
      await openReport(tester);
      await tester.tap(find.text('Signaler sur GitHub'));
      await tester.pump();
      await tester.pump();
      expect(
        find.text(
          'Impossible d\'ouvrir le navigateur. Copiez le rapport à la place.',
        ),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('PC : bouton rond « Retour » vers les Réglages', (
      tester,
    ) async {
      await h.pump(tester);
      await tester.tap(find.text('Voir les rapports'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Retour'));
      await tester.pumpAndSettle();
      expect(find.byType(CrashReportsScreen), findsNothing);
      expect(find.text('Voir les rapports'), findsOneWidget);
    });

    testWidgets('aucun rapport : état vide', (tester) async {
      h.settings.crashReports.reports.clear();
      await h.pump(tester);
      await tester.tap(find.text('Voir les rapports'));
      await tester.pumpAndSettle();
      expect(find.text('Aucun rapport'), findsOneWidget);
    });
  });
}
