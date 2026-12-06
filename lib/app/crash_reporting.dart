import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/app_log.dart';
import '../features/settings/presentation/settings_providers.dart';

/// Branche les erreurs non rattrapées (Flutter et Dart) : journal masqué
/// dans tous les cas, rapport local si « Rapports de plantage » est actif
/// (ADR 0005). Rien n'est envoyé.
void installCrashReporting(ProviderContainer container) {
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    previous?.call(details);
    reportUncaughtError(container, details.exception, details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    AppLog.error('Erreur non rattrapée', error: error, stackTrace: stackTrace);
    reportUncaughtError(container, error, stackTrace);
    return true;
  };
}

/// Écrit le rapport de [error] si le réglage est actif. Un échec d'écriture
/// est journalisé, sans nouvelle erreur.
@visibleForTesting
void reportUncaughtError(
  ProviderContainer container,
  Object error,
  StackTrace? stackTrace,
) {
  if (!container.read(settingsControllerProvider).crashReports) return;
  unawaited(
    container
        .read(crashReportRepositoryProvider)
        .record(error, stackTrace)
        .catchError((Object failure) {
          AppLog.warning('Rapport de plantage non écrit', error: failure);
        }),
  );
}
