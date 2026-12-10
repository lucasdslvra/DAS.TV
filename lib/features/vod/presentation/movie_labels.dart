import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/movie.dart';

/// Durée d'un film : « 1 h 48 », « 52 min ».
String movieDuration(AppLocalizations l10n, Duration duration) {
  final minutes = duration.inMinutes;
  if (minutes < 60) return l10n.movieDurationMinutes(minutes);
  return l10n.movieDurationHours(
    duration.inHours,
    (minutes % 60).toString().padLeft(2, '0'),
  );
}

/// Légende d'une affiche : « 2024 · 1 h 48 » ; `null` si rien n'est connu.
String? movieCaption(AppLocalizations l10n, Movie movie) {
  final parts = [
    if (movie.year case final year?) '$year',
    if (movie.duration case final duration?) movieDuration(l10n, duration),
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

/// Temps de lecture : « 42:10 », « 1:24:30 ».
String playbackTime(Duration value) {
  final seconds = value.inSeconds.abs();
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = (seconds % 60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
}

/// Nom d'un genre dans la langue de l'app.
String movieGenreLabel(AppLocalizations l10n, MovieGenre genre) =>
    switch (genre) {
      MovieGenre.action => l10n.genreAction,
      MovieGenre.adventure => l10n.genreAdventure,
      MovieGenre.animation => l10n.genreAnimation,
      MovieGenre.comedy => l10n.genreComedy,
      MovieGenre.crime => l10n.genreCrime,
      MovieGenre.documentary => l10n.genreDocumentary,
      MovieGenre.drama => l10n.genreDrama,
      MovieGenre.family => l10n.genreFamily,
      MovieGenre.fantasy => l10n.genreFantasy,
      MovieGenre.history => l10n.genreHistory,
      MovieGenre.horror => l10n.genreHorror,
      MovieGenre.music => l10n.genreMusic,
      MovieGenre.romance => l10n.genreRomance,
      MovieGenre.scienceFiction => l10n.genreScienceFiction,
      MovieGenre.thriller => l10n.genreThriller,
      MovieGenre.war => l10n.genreWar,
      MovieGenre.western => l10n.genreWestern,
    };

/// Note sur 10 : « Note 7,4 ».
String movieRating(AppLocalizations l10n, double rating) {
  final text = rating.toStringAsFixed(1);
  return l10n.movieRating(
    l10n.localeName.startsWith('fr') ? text.replaceAll('.', ',') : text,
  );
}

/// Adresse de la bande-annonce : identifiant YouTube (`youtube_trailer`)
/// ou URL YouTube ; `null` pour toute autre valeur (aucune autre adresse
/// n'est ouverte).
Uri? trailerUrl(String? value) {
  final text = value?.trim();
  if (text == null || text.isEmpty) return null;
  if (_youtubeId.hasMatch(text)) {
    return Uri.https('www.youtube.com', '/watch', {'v': text});
  }
  final uri = Uri.tryParse(text);
  if (uri == null || !(uri.isScheme('https') || uri.isScheme('http'))) {
    return null;
  }
  final host = uri.host.toLowerCase();
  final youtube =
      host == 'youtu.be' ||
      host == 'youtube.com' ||
      host.endsWith('.youtube.com');
  return youtube ? uri.replace(scheme: 'https') : null;
}

final RegExp _youtubeId = RegExp(r'^[A-Za-z0-9_-]{6,20}$');
