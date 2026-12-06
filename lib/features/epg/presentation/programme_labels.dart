import 'package:intl/intl.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/programme.dart';

/// Heure locale `HH:mm` de [utc] (« 20:50 »).
String programmeTime(AppLocalizations l10n, DateTime utc) =>
    DateFormat.Hm(l10n.localeName).format(utc.toLocal());

/// Horaires « 20:50 – 21:45 » de [programme].
String programmeRange(AppLocalizations l10n, Programme programme) =>
    '${programmeTime(l10n, programme.start)} – '
    '${programmeTime(l10n, programme.end)}';

/// Durée « 55 min » ou « 1 h 05 ».
String programmeDuration(AppLocalizations l10n, Duration duration) {
  final minutes = (duration.inSeconds / 60).round();
  if (minutes < 60) return l10n.programmeMinutes(minutes);
  return l10n.programmeHours(
    minutes ~/ 60,
    (minutes % 60).toString().padLeft(2, '0'),
  );
}

/// Temps restant « 34 min restantes » ou « 1 h 05 restantes ».
String programmeRemaining(AppLocalizations l10n, Duration remaining) {
  final minutes = (remaining.inSeconds / 60).ceil();
  if (minutes < 60) return l10n.programmeRemainingMinutes(minutes);
  return l10n.programmeRemainingHours(
    minutes ~/ 60,
    (minutes % 60).toString().padLeft(2, '0'),
  );
}

/// Ligne secondaire d'un programme : « Documentaire · 55 min ».
String programmeDetails(AppLocalizations l10n, Programme programme) => [
  ?programme.category,
  programmeDuration(l10n, programme.duration),
].join(' · ');

/// Jour local de [utc], à minuit.
DateTime localDay(DateTime utc) {
  final local = utc.toLocal();
  return DateTime(local.year, local.month, local.day);
}

/// Nom d'un jour du guide vu de [now] : « Hier », « Aujourd'hui »,
/// « Demain », sinon jour abrégé et date (« Dim. 29 »).
String guideDayLabel(AppLocalizations l10n, DateTime day, DateTime now) {
  final today = localDay(now.toUtc());
  final difference = DateTime.utc(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
  return switch (difference) {
    -1 => l10n.guideYesterday,
    0 => l10n.guideToday,
    1 => l10n.guideTomorrow,
    _ => _capitalized(DateFormat('E d', l10n.localeName).format(day)),
  };
}

/// Moment d'un programme à venir dans la recherche : heure seule
/// aujourd'hui, « Demain 14:05 », sinon « Sam. 10:00 ».
String programmeWhen(AppLocalizations l10n, Programme programme, DateTime now) {
  final day = localDay(programme.start);
  final today = localDay(now.toUtc());
  final time = programmeTime(l10n, programme.start);
  final difference = DateTime.utc(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
  return switch (difference) {
    <= 0 => time,
    1 => '${l10n.guideTomorrow} $time',
    _ => '${_capitalized(DateFormat.E(l10n.localeName).format(day))} $time',
  };
}

String _capitalized(String text) =>
    text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';
