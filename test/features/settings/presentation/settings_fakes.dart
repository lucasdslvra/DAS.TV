import 'dart:async';

import 'package:dastv/core/network/image_cache_budget.dart';
import 'package:dastv/core/network/network_provider.dart';
import 'package:dastv/features/settings/data/github_release_source.dart';
import 'package:dastv/features/settings/domain/crash_report.dart';
import 'package:dastv/features/settings/domain/image_cache_store.dart';
import 'package:dastv/features/settings/domain/update_checker.dart';
import 'package:dastv/features/settings/presentation/settings_providers.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

/// Cache d'images en mémoire : [bytes] occupés, remis à zéro par [clear].
final class FakeImageCache implements ImageCacheStore {
  FakeImageCache([this.bytes = 0]);

  int bytes;
  int clears = 0;

  @override
  Future<int> size() async => bytes;

  @override
  Future<int> clear() async {
    clears++;
    final freed = bytes;
    bytes = 0;
    return freed;
  }
}

/// Rapports de plantage en mémoire, du plus récent au plus ancien.
final class FakeCrashReports implements CrashReportRepository {
  FakeCrashReports([List<CrashReport>? reports]) : reports = reports ?? [];

  final List<CrashReport> reports;
  final List<Object> recorded = [];
  int deletions = 0;

  @override
  Future<List<CrashReport>> list() async => List.of(reports);

  @override
  Future<void> record(Object error, StackTrace? stackTrace) async =>
      recorded.add(error);

  @override
  Future<void> deleteAll() async {
    deletions++;
    reports.clear();
  }
}

/// Adresses ouvertes dans le navigateur.
final class FakeUrlOpener {
  final List<Uri> opened = [];
  bool succeeds = true;

  Future<bool> call(Uri url) async {
    opened.add(url);
    return succeeds;
  }
}

/// Release fictive [tag] (`v1.1.0`), page construite comme dans l'app.
AppRelease testRelease(String tag) => AppRelease(
  tag: tag,
  version: AppVersion.parse(tag),
  pageUrl: GitHubReleaseSource.releasePageUrl(tag),
);

/// Dernière release : [release] (la version de l'app par défaut : à jour),
/// ou [error] levée. Avec [gate], la réponse attend que le test la
/// complète.
final class FakeReleaseSource implements ReleaseSource {
  AppRelease release = testRelease('v1.0.0');
  Object? error;
  Completer<void>? gate;
  int calls = 0;

  @override
  Future<AppRelease> latest() async {
    calls++;
    await gate?.future;
    if (error case final error?) throw error;
    return release;
  }
}

/// Limite du cache sans dossier réel ; compte les applications de la
/// limite (RG11).
final class FakeImageCacheBudget extends ImageCacheBudget {
  FakeImageCacheBudget()
    : super(directories: () async => const [], maxBytes: () => 0);

  int enforced = 0;

  @override
  Future<void> enforce() async => enforced++;
}

/// Doublures des dépendances de l'écran Réglages.
final class SettingsTestBed {
  final cache = FakeImageCache(312 * 1024 * 1024);
  final budget = FakeImageCacheBudget();
  final crashReports = FakeCrashReports();
  final urls = FakeUrlOpener();
  final releases = FakeReleaseSource();

  List<Override> get overrides => [
    imageCacheStoreProvider.overrideWithValue(cache),
    imageCacheBudgetProvider.overrideWithValue(budget),
    crashReportRepositoryProvider.overrideWithValue(crashReports),
    urlOpenerProvider.overrideWithValue(urls.call),
    releaseSourceProvider.overrideWithValue(releases),
  ];
}

/// Rapport fictif.
CrashReport testCrashReport(int index, {String? text}) => CrashReport(
  id: 'crash-$index.txt',
  createdAt: DateTime.utc(2026, 12, 6, 10, index),
  summary: 'StateError: panne $index',
  text:
      text ??
      'dastv 1.0.0\nDate: 2026-12-06T10:0$index:00.000Z\n'
          'System: linux\nError: StateError: panne $index',
);
