import 'dart:io';

import '../../../core/network/secret_masker.dart';
import '../../../core/utils/app_version.dart';
import '../domain/crash_report.dart';

/// Rapports de plantage dans des fichiers texte du dossier privé de l'app
/// (ADR 0005) : `crash-<microsecondes>.txt`, les
/// [CrashReportRepository.maxReports] derniers.
///
/// Erreur et pile passent par [maskSecrets] avant d'être écrites : aucune
/// URL complète ni aucun identifiant n'atteint le disque. Le texte est en
/// anglais, comme les tickets GitHub où l'utilisateur peut le coller.
final class FileCrashReportStore implements CrashReportRepository {
  FileCrashReportStore({
    required this._directory,
    DateTime Function()? clock,
    String? system,
  }) : _clock = clock ?? DateTime.now,
       _system =
           system ??
           '${Platform.operatingSystem} ${Platform.operatingSystemVersion}';

  final Future<Directory> Function() _directory;
  final DateTime Function() _clock;
  final String _system;

  /// Longueur maximale d'un rapport, pile comprise.
  static const int maxLength = 20000;

  static final _fileName = RegExp(r'^crash-(\d+)\.txt$');
  static const _errorPrefix = 'Error: ';

  late final Future<Directory> _folder = _directory().then(
    (dir) => dir.create(recursive: true),
  );

  @override
  Future<List<CrashReport>> list() async {
    final reports = <CrashReport>[];
    for (final (micros, file) in await _reportFiles()) {
      final String text;
      try {
        text = await file.readAsString();
      } on FileSystemException {
        continue;
      }
      reports.add(
        CrashReport(
          id: file.uri.pathSegments.last,
          createdAt: DateTime.fromMicrosecondsSinceEpoch(micros, isUtc: true),
          summary: _summary(text),
          text: text,
        ),
      );
    }
    return reports;
  }

  @override
  Future<void> record(Object error, StackTrace? stackTrace) async {
    final now = _clock().toUtc();
    final folder = await _folder;
    var micros = now.microsecondsSinceEpoch;
    var file = _fileFor(folder, micros);
    while (await file.exists()) {
      file = _fileFor(folder, ++micros);
    }
    var text = [
      'dastv $appVersion',
      'Date: ${now.toIso8601String()}',
      'System: $_system',
      '$_errorPrefix${maskSecrets('$error').trim()}',
      if (stackTrace != null) ...[
        '',
        'Stack trace:',
        maskSecrets('$stackTrace').trimRight(),
      ],
    ].join('\n');
    if (text.length > maxLength) text = '${text.substring(0, maxLength)}\n…';
    // Écriture puis renommage : un rapport à moitié écrit n'est jamais lu.
    final partial = File('${file.path}.part');
    await partial.writeAsString('$text\n', flush: true);
    await partial.rename(file.path);
    await _prune();
  }

  @override
  Future<void> deleteAll() async {
    final folder = await _folder;
    await for (final entity in folder.list()) {
      if (entity is File) {
        try {
          await entity.delete();
        } on FileSystemException {
          // Déjà supprimé.
        }
      }
    }
  }

  /// Garde les [CrashReportRepository.maxReports] plus récents.
  Future<void> _prune() async {
    final files = await _reportFiles();
    for (final (_, file) in files.skip(CrashReportRepository.maxReports)) {
      try {
        await file.delete();
      } on FileSystemException {
        // Déjà supprimé.
      }
    }
  }

  /// Fichiers de rapport, du plus récent au plus ancien.
  Future<List<(int, File)>> _reportFiles() async {
    final folder = await _folder;
    final files = <(int, File)>[];
    await for (final entity in folder.list()) {
      if (entity is! File) continue;
      final match = _fileName.firstMatch(entity.uri.pathSegments.last);
      if (match == null) continue;
      files.add((int.parse(match.group(1)!), entity));
    }
    files.sort((a, b) => b.$1.compareTo(a.$1));
    return files;
  }

  static File _fileFor(Directory folder, int micros) =>
      File('${folder.path}${Platform.pathSeparator}crash-$micros.txt');

  static String _summary(String text) {
    for (final line in text.split('\n')) {
      if (line.startsWith(_errorPrefix)) {
        return line.substring(_errorPrefix.length).trim();
      }
    }
    return text.split('\n').first;
  }
}
