import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

import '../network/secret_masker.dart';

/// Niveau d'une ligne de journal.
enum LogLevel { info, warning, error }

/// Seule entrée de journalisation de l'app (vérifié par
/// `test/architecture/logging_test.dart`).
///
/// Message, erreur et trace de pile passent par [maskSecrets] avant d'être
/// écrits : aucune URL complète ni aucun identifiant connu n'atteint le
/// journal (ADR 0002). Les rapports de plantage locaux (ADR 0005) s'y
/// brancheront.
abstract final class AppLog {
  /// Reçoit chaque ligne déjà masquée, en plus du journal du système.
  @visibleForTesting
  static void Function(LogLevel level, String line)? debugSink;

  static void info(String message, {Iterable<String> secrets = const []}) =>
      _write(LogLevel.info, message, secrets: secrets);

  static void warning(
    String message, {
    Object? error,
    Iterable<String> secrets = const [],
  }) => _write(LogLevel.warning, message, error: error, secrets: secrets);

  static void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Iterable<String> secrets = const [],
  }) => _write(
    LogLevel.error,
    message,
    error: error,
    stackTrace: stackTrace,
    secrets: secrets,
  );

  static void _write(
    LogLevel level,
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Iterable<String> secrets = const [],
  }) {
    final line = maskSecrets(
      [
        message,
        if (error != null) ': $error',
        if (stackTrace != null) '\n$stackTrace',
      ].join(),
      secrets: secrets,
    );
    developer.log(line, name: 'dastv', level: _severity(level));
    debugSink?.call(level, line);
  }

  /// Niveaux de `package:logging`, compris par les outils Dart.
  static int _severity(LogLevel level) => switch (level) {
    LogLevel.info => 800,
    LogLevel.warning => 900,
    LogLevel.error => 1000,
  };
}
