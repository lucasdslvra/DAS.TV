import 'dart:async';

import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/default_guide.dart';
import '../domain/epg_importer.dart';
import '../domain/epg_repository.dart';
import '../domain/programme.dart';

/// Fourni par `app/providers.dart` (drift), ou par une doublure en test.
final epgRepositoryProvider = Provider<EpgRepository>(
  (ref) => throw UnimplementedError(
    'epgRepositoryProvider : fourni par appProviderOverrides '
    '(app/providers.dart).',
  ),
);

/// Import des guides XMLTV (URL ou fichier local) ; fourni par
/// `app/providers.dart`.
final epgImporterProvider = Provider<EpgImporter>(
  (ref) => throw UnimplementedError(
    'epgImporterProvider : fourni par appProviderOverrides '
    '(app/providers.dart).',
  ),
);

/// Sélecteur de fichier du guide local (US04) ; fourni par
/// `app/providers.dart`.
final guideFilePickerProvider = Provider<GuideFilePicker>(
  (ref) => throw UnimplementedError(
    'guideFilePickerProvider : fourni par appProviderOverrides '
    '(app/providers.dart).',
  ),
);

/// Réglages et état du guide par défaut (ADR 0026) ; fourni par
/// `app/providers.dart`.
final defaultGuideStoreProvider = Provider<DefaultGuideStore>(
  (ref) => throw UnimplementedError(
    'defaultGuideStoreProvider : fourni par appProviderOverrides '
    '(app/providers.dart).',
  ),
);

/// Réseau permis pour le guide par défaut (Wi-Fi sur téléphone) ; fourni
/// par `app/providers.dart`, toujours permis par défaut.
final unmeteredNetworkCheckProvider = Provider<UnmeteredNetworkCheck>(
  (ref) =>
      () async => true,
);

/// Pays de l'appareil (`FR`), préféré entre chaînes de guide homonymes.
final deviceCountryProvider = Provider<String? Function()>(
  (ref) =>
      () => PlatformDispatcher.instance.locale.countryCode,
);

/// Heure courante ; remplacée dans les tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Heure courante, émise à chaque changement de minute : programmes en
/// cours et barres de progression suivent sans requête à chaque image.
final minuteProvider = StreamProvider.autoDispose<DateTime>((ref) {
  final clock = ref.watch(clockProvider);
  final controller = StreamController<DateTime>();
  Timer? timer;
  void schedule() {
    final now = clock();
    controller.add(now);
    final next = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
    ).add(const Duration(minutes: 1));
    timer = Timer(next.difference(now), schedule);
  }

  schedule();
  ref.onDispose(() {
    timer?.cancel();
    unawaited(controller.close());
  });
  return controller.stream;
});

/// Heure courante à la minute près (sans attendre le premier tic).
DateTime currentMinute(Ref ref) =>
    ref.watch(minuteProvider).value ?? ref.watch(clockProvider)();

/// Programme en cours et suivants de la chaîne du guide [guideId]
/// (`Channel.guideId`) ; vide sans guide ou tant que la base n'a pas
/// répondu.
final channelScheduleProvider = Provider.autoDispose
    .family<ChannelSchedule, int?>((ref, guideId) {
      if (guideId == null) return ChannelSchedule.empty;
      final now = currentMinute(ref);
      final programmes = ref.watch(_upcomingProvider(guideId)).value;
      if (programmes == null) return ChannelSchedule.empty;
      return ChannelSchedule.at(programmes, now);
    });

/// Programmes à venir d'une chaîne, relus à chaque minute.
final _upcomingProvider = StreamProvider.autoDispose
    .family<List<Programme>, int>((ref, guideId) {
      final now = currentMinute(ref);
      return ref
          .watch(epgRepositoryProvider)
          .watchUpcoming(guideId, now: now, limit: 4);
    });

/// Programmes d'une chaîne du guide sur une journée affichée (Guide).
final guideDayProvider = StreamProvider.autoDispose
    .family<List<Programme>, ({int guideId, DateTime from, DateTime to})>(
      (ref, key) => ref
          .watch(epgRepositoryProvider)
          .watchProgrammes(key.guideId, from: key.from, to: key.to),
    );

/// Vrai si au moins une chaîne active a un guide.
final hasGuideProvider = StreamProvider.autoDispose<bool>(
  (ref) => ref.watch(epgRepositoryProvider).watchHasGuide(),
);

/// Programmes en cours ou à venir dont le titre contient la recherche.
final programmeSearchProvider = StreamProvider.autoDispose
    .family<List<ProgrammeMatch>, String>((ref, query) {
      final now = currentMinute(ref);
      return ref.watch(epgRepositoryProvider).watchSearch(query, now: now);
    });
