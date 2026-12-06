import 'dart:async';

import 'package:dastv/core/utils/name_normalizer.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/epg/domain/default_guide.dart';
import 'package:dastv/features/epg/domain/epg_repository.dart';
import 'package:dastv/features/epg/domain/programme.dart';
import 'package:flutter_test/flutter_test.dart';

/// Heure des tests d'écran : vendredi 27/11/2026, 20:00 (heure locale).
final testNow = DateTime(2026, 11, 27, 20);

/// Laisse arriver l'heure, puis les programmes de chaque ligne : chaque
/// flux répond dans une microtâche, chaque provider dépendant au rendu
/// suivant.
Future<void> settleGuide(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump();
  }
}

/// Programme de [minutes] minutes commençant à [start] (heure locale).
Programme testProgramme(
  String title,
  DateTime start, {
  int minutes = 60,
  String? description,
  String? category,
  String? image,
}) => Programme(
  title: title,
  start: start.toUtc(),
  end: start.add(Duration(minutes: minutes)).toUtc(),
  description: description,
  category: category,
  image: image,
);

/// Guide en mémoire : programmes par chaîne du guide (`Channel.guideId`).
///
/// Modifier [programmes] ou [channels] puis appeler [notify] réémet les
/// flux ouverts. La recherche parcourt les programmes des [channels].
final class FakeEpgRepository implements EpgRepository {
  final Map<int, List<Programme>> programmes = {};

  /// Chaînes des sources actives, pour la recherche et [watchHasGuide].
  List<Channel> channels = [];

  final List<DateTime> purges = [];
  final _changes = StreamController<void>.broadcast();

  void notify() => _changes.add(null);

  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    await for (final _ in _changes.stream) {
      yield read();
    }
  }

  List<Programme> _of(int guideId) =>
      [...?programmes[guideId]]..sort((a, b) => a.start.compareTo(b.start));

  @override
  Stream<List<Programme>> watchProgrammes(
    int guideId, {
    required DateTime from,
    required DateTime to,
  }) => _watch(
    () => [
      for (final p in _of(guideId))
        if (p.end.isAfter(from) && p.start.isBefore(to)) p,
    ],
  );

  @override
  Stream<List<Programme>> watchUpcoming(
    int guideId, {
    required DateTime now,
    int limit = 3,
  }) => _watch(
    () => [
      for (final p in _of(guideId))
        if (p.end.isAfter(now)) p,
    ].take(limit).toList(),
  );

  @override
  Stream<bool> watchHasGuide() => _watch(
    () => channels.any(
      (c) => c.guideId != null && programmes.containsKey(c.guideId),
    ),
  );

  @override
  Stream<List<ProgrammeMatch>> watchSearch(
    String query, {
    required DateTime now,
    int limit = 30,
  }) => _watch(() {
    final needle = normalizeName(query);
    final matches = [
      for (final channel in channels)
        if (channel.guideId case final guideId?)
          for (final p in _of(guideId))
            if (p.end.isAfter(now) && normalizeName(p.title).contains(needle))
              ProgrammeMatch(channel: channel, programme: p),
    ]..sort((a, b) => a.programme.start.compareTo(b.programme.start));
    return matches.take(limit).toList();
  });

  /// Erreur levée par [purge], pour simuler une base inaccessible.
  Object? purgeError;

  @override
  Future<void> purge(DateTime now) async {
    purges.add(now);
    if (purgeError case final error?) throw error;
  }
}

/// État du guide par défaut en mémoire.
final class FakeDefaultGuideStore implements DefaultGuideStore {
  FakeDefaultGuideStore([this.status = DefaultGuideStatus.initial]);

  DefaultGuideStatus status;
  final List<DefaultGuideStatus> saved = [];
  String? country;

  @override
  Future<DefaultGuideStatus> load() async => status;

  @override
  Future<void> save(DefaultGuideStatus status) async {
    saved.add(status);
    this.status = status;
  }

  @override
  Future<void> saveCountry(String? country) async => this.country = country;
}
