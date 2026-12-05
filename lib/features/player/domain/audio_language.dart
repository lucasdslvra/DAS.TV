import 'media_track.dart';

/// Codes ISO 639-2 (bibliographiques et terminologiques) des langues
/// courantes, ramenés à ISO 639-1.
const Map<String, String> _iso639_2to1 = {
  'ara': 'ar', 'bul': 'bg', 'cat': 'ca', 'ces': 'cs', 'cze': 'cs', //
  'chi': 'zh', 'zho': 'zh', 'dan': 'da', 'deu': 'de', 'ger': 'de', //
  'ell': 'el', 'gre': 'el', 'eng': 'en', 'spa': 'es', 'baq': 'eu', //
  'eus': 'eu', 'fas': 'fa', 'per': 'fa', 'fin': 'fi', 'fra': 'fr', //
  'fre': 'fr', 'heb': 'he', 'hin': 'hi', 'hrv': 'hr', 'hun': 'hu', //
  'ind': 'id', 'ita': 'it', 'jpn': 'ja', 'kor': 'ko', 'may': 'ms', //
  'msa': 'ms', 'dut': 'nl', 'nld': 'nl', 'nor': 'no', 'nob': 'no', //
  'nb': 'no', 'pol': 'pl', 'por': 'pt', 'ron': 'ro', 'rum': 'ro', //
  'rus': 'ru', 'slk': 'sk', 'slo': 'sk', 'slv': 'sl', 'srp': 'sr', //
  'swe': 'sv', 'tha': 'th', 'tur': 'tr', 'ukr': 'uk', 'vie': 'vi', //
};

/// Code de langue d'une piste ramené à ISO 639-1 en minuscules (`fre`,
/// `fra`, `FR`, `fr-CA` → `fr`). Un code inconnu est rendu en minuscules,
/// sans région ; vide ou indéfini (`und`) → `null`.
String? normalizeLanguageCode(String? code) {
  if (code == null) return null;
  final base = code.trim().toLowerCase().split(RegExp('[-_]')).first;
  if (base.isEmpty || base == 'und' || base == 'mul' || base == 'zxx') {
    return null;
  }
  return _iso639_2to1[base] ?? base;
}

/// Piste audio de la langue [preferred] (US02, US15), ou `null` si le flux
/// ne la propose pas : la piste par défaut du flux reste alors choisie.
///
/// Comparaison sur le code de langue (ISO 639-1 ou 639-2) ; une piste sans
/// code n'est jamais retenue.
MediaTrack? preferredAudioTrack(List<MediaTrack> tracks, String? preferred) {
  final wanted = normalizeLanguageCode(preferred);
  if (wanted == null) return null;
  for (final track in tracks) {
    if (track.kind == MediaTrackKind.audio &&
        normalizeLanguageCode(track.language) == wanted) {
      return track;
    }
  }
  return null;
}
