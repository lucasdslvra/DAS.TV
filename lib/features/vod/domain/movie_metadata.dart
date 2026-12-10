import '../../../core/utils/name_normalizer.dart';

/// Définition d'image d'un film, affichée en badge sur la fiche (US06).
enum VideoQuality {
  uhd('4K'),
  fhd('FHD'),
  hd('HD'),
  sd('SD');

  const VideoQuality(this.label);

  /// Libellé du badge, le même dans toutes les langues.
  final String label;

  /// Valeur relue en base (`qualite`) ; `null` si inconnue.
  static VideoQuality? parse(String? stored) {
    for (final quality in values) {
      if (quality.name == stored) return quality;
    }
    return null;
  }

  /// Qualité d'après la hauteur de l'image (`get_vod_info` › `video`).
  static VideoQuality? fromHeight(int? height) {
    if (height == null || height <= 0) return null;
    if (height >= 1800) return uhd;
    if (height >= 1000) return fhd;
    if (height >= 700) return hd;
    return sd;
  }

  /// Qualité annoncée dans un titre ou un nom de catégorie (« Le Dernier
  /// Phare 4K », « FILMS FHD », « 1080p ») ; la plus haute trouvée.
  static VideoQuality? fromText(String? text) {
    if (text == null || text.isEmpty) return null;
    final tokens = _qualityToken.allMatches(text.toUpperCase());
    VideoQuality? best;
    for (final match in tokens) {
      final quality = switch (match.group(1)) {
        '4K' || 'UHD' || '2160P' => uhd,
        'FHD' || '1080P' || '1080I' => fhd,
        'HD' || '720P' => hd,
        'SD' || '480P' || '576P' => sd,
        _ => null,
      };
      if (quality != null && (best == null || quality.index < best.index)) {
        best = quality;
      }
    }
    return best;
  }
}

final RegExp _qualityToken = RegExp(
  r'(?<![A-Z0-9])(4K|UHD|2160P|FHD|1080P|1080I|HD|720P|SD|480P|576P)(?![A-Z0-9])',
);

/// Genres reconnus (filtre Genre de l'écran Films, US06).
///
/// Le catalogue Xtream ne donne pas le genre de chaque film (seul
/// `get_vod_info` le fait, film par film) : il est déduit du champ `genre`
/// quand le fournisseur le donne, des détails déjà chargés, puis du nom de
/// la catégorie (« Films | Action », « Comédies FR »). Mots comparés sans
/// accents ni casse, en français et en anglais (ADR 0027).
enum MovieGenre {
  action(['action']),
  adventure(['aventure', 'adventure']),
  animation(['animation', 'anime', 'dessin anime', 'cartoon']),
  comedy(['comedie', 'comedy', 'humour']),
  crime(['policier', 'crime', 'polar', 'gangster']),
  documentary(['documentaire', 'documentary', 'docu']),
  drama(['drame', 'drama', 'dramatique']),
  family(['famille', 'family', 'jeunesse', 'enfant', 'kids', 'children']),
  fantasy(['fantastique', 'fantasy', 'merveilleux']),
  history(['histoire', 'history', 'historique', 'historical']),
  horror(['horreur', 'horror', 'epouvante']),
  music(['musique', 'music', 'musical', 'concert']),
  romance(['romance', 'romantique', 'romantic']),
  scienceFiction([
    'science fiction',
    'science-fiction',
    'sci-fi',
    'scifi',
    'sf',
  ]),
  thriller(['thriller', 'suspense']),
  war(['guerre', 'war']),
  western(['western']);

  const MovieGenre(this._keywords);

  final List<String> _keywords;

  /// Genres reconnus dans [text] (genre du fournisseur ou nom de
  /// catégorie), dans l'ordre de l'énumération.
  static Set<MovieGenre> parse(String? text) {
    if (text == null || text.isEmpty) return const {};
    final words = ' ${normalizeName(text).replaceAll(_separators, ' ')} ';
    return {
      for (final genre in values)
        if (genre._keywords.any((keyword) {
          final normalized = normalizeName(keyword)
              .replaceAll(_separators, ' ');
          // Mot entier, au singulier ou au pluriel (« comedies »).
          return words.contains(' $normalized ') ||
              words.contains(' ${normalized}s ');
        }))
          genre,
    };
  }

  /// Genres enregistrés dans `vod_items.genres` : `,drama,thriller,`.
  static String? encode(Iterable<MovieGenre> genres) {
    final names = [for (final genre in genres) genre.name];
    return names.isEmpty ? null : ',${names.join(',')},';
  }

  static Set<MovieGenre> decode(String? stored) {
    if (stored == null || stored.isEmpty) return const {};
    return {
      for (final name in stored.split(','))
        for (final genre in values)
          if (genre.name == name) genre,
    };
  }
}

final RegExp _separators = RegExp(r'[^a-z0-9]+');

/// Année de sortie écrite en fin de titre : « Le Dernier Phare (2024) »,
/// « Fréquence [2023] », « Quai Ouest - 2022 ». `null` sinon.
int? yearFromTitle(String title) {
  final match = _titleYear.firstMatch(title.trim());
  return match == null ? null : int.parse(match.group(1)!);
}

final RegExp _titleYear = RegExp(r'[(\[\-–]\s*((?:19|20)\d{2})\s*[)\]]?$');

/// Saison et épisode lus dans un nom (RG8) : `S01E02`, `S1 E2`, `1x02`.
/// `null` si le nom ne porte aucun de ces motifs.
(int season, int episode)? parseEpisodeNumbers(String name) {
  final match =
      _seasonEpisode.firstMatch(name) ?? _crossEpisode.firstMatch(name);
  if (match == null) return null;
  return (int.parse(match.group(1)!), int.parse(match.group(2)!));
}

/// Nom d'épisode découpé autour de son motif RG8 : « Kilomètre 0 S01E04 -
/// La frontière » → série « Kilomètre 0 », saison 1, épisode 4, titre « La
/// frontière ». [series] et [title] sont vides si le nom n'a rien avant ou
/// après le motif. `null` si le nom ne porte pas de motif.
({String series, int season, int episode, String title})? splitEpisodeName(
  String name,
) {
  final match =
      _seasonEpisode.firstMatch(name) ?? _crossEpisode.firstMatch(name);
  if (match == null) return null;
  return (
    series: trimEpisodeSeparators(name.substring(0, match.start)),
    season: int.parse(match.group(1)!),
    episode: int.parse(match.group(2)!),
    title: trimEpisodeSeparators(name.substring(match.end)),
  );
}

/// [text] sans espaces ni séparateurs (« - », « | », « : », « . ») en bord.
String trimEpisodeSeparators(String text) =>
    text.replaceAll(_edgeSeparators, '');

final RegExp _edgeSeparators = RegExp(r'^[\s\-–—|:.·_]+|[\s\-–—|:.·_]+$');

final RegExp _seasonEpisode = RegExp(
  r'(?<![A-Za-z0-9])S(\d{1,2})\s*[ .\-]?\s*E(\d{1,3})(?![0-9])',
  caseSensitive: false,
);
final RegExp _crossEpisode = RegExp(
  r'(?<![A-Za-z0-9])(\d{1,2})x(\d{2,3})(?![0-9])',
  caseSensitive: false,
);
