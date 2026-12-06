/// Programme du guide (spec § EPG), horaires en UTC.
final class Programme {
  const Programme({
    required this.title,
    required this.start,
    required this.end,
    this.description,
    this.category,
    this.image,
  });

  final String title;

  /// Début et fin, en UTC.
  final DateTime start;
  final DateTime end;

  final String? description;
  final String? category;

  /// URL de l'image du programme (`<icon>`), chargée à l'affichage.
  final String? image;

  Duration get duration => end.difference(start);

  /// En cours à [now] : commencé, pas encore fini.
  bool isLiveAt(DateTime now) => !now.isBefore(start) && now.isBefore(end);

  /// Fini à [now].
  bool isPastAt(DateTime now) => !end.isAfter(now);

  /// Avancement à [now], de 0 (pas commencé) à 1 (fini).
  double progressAt(DateTime now) {
    final total = duration.inSeconds;
    if (total <= 0) return isPastAt(now) ? 1 : 0;
    final elapsed = now.difference(start).inSeconds / total;
    return elapsed.clamp(0, 1).toDouble();
  }

  /// Temps restant à [now], jamais négatif.
  Duration remainingAt(DateTime now) {
    final left = end.difference(now);
    return left.isNegative ? Duration.zero : left;
  }

  @override
  bool operator ==(Object other) =>
      other is Programme &&
      other.title == title &&
      other.start == start &&
      other.end == end &&
      other.description == description &&
      other.category == category &&
      other.image == image;

  @override
  int get hashCode =>
      Object.hash(title, start, end, description, category, image);

  @override
  String toString() => 'Programme($title, $start – $end)';
}

/// Programme en cours et suivants d'une chaîne, à un instant donné.
final class ChannelSchedule {
  const ChannelSchedule({this.current, this.upcoming = const []});

  /// Programmes de [programmes] (triés par début) vus à [now] : celui en
  /// cours, puis ceux qui commencent après.
  factory ChannelSchedule.at(List<Programme> programmes, DateTime now) {
    Programme? current;
    final upcoming = <Programme>[];
    for (final programme in programmes) {
      if (programme.isPastAt(now)) continue;
      if (current == null && upcoming.isEmpty && programme.isLiveAt(now)) {
        current = programme;
      } else if (!programme.start.isBefore(now)) {
        upcoming.add(programme);
      }
    }
    return ChannelSchedule(current: current, upcoming: upcoming);
  }

  /// Aucun programme connu pour la chaîne.
  static const empty = ChannelSchedule();

  final Programme? current;
  final List<Programme> upcoming;

  /// Premier programme après [current].
  Programme? get next => upcoming.isEmpty ? null : upcoming.first;
}
