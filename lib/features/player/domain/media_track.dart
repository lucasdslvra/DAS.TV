/// Type de piste sélectionnable dans le lecteur.
enum MediaTrackKind { audio, subtitle }

/// Piste audio ou de sous-titres proposée par le flux.
final class MediaTrack {
  const MediaTrack({
    required this.id,
    required this.kind,
    this.title,
    this.language,
  });

  /// Identifiant opaque, propre au moteur, à repasser à `PlayerService`.
  final String id;
  final MediaTrackKind kind;
  final String? title;

  /// Code de langue tel que fourni par le flux (`fra`, `en`…), s'il existe.
  final String? language;

  @override
  bool operator ==(Object other) =>
      other is MediaTrack &&
      other.id == id &&
      other.kind == kind &&
      other.title == title &&
      other.language == language;

  @override
  int get hashCode => Object.hash(id, kind, title, language);

  @override
  String toString() => 'MediaTrack($kind, $id, $language)';
}

/// Pistes disponibles et pistes sélectionnées.
final class MediaTracks {
  const MediaTracks({
    this.audio = const [],
    this.subtitles = const [],
    this.selectedAudioId,
    this.selectedSubtitleId,
  });

  static const MediaTracks empty = MediaTracks();

  final List<MediaTrack> audio;
  final List<MediaTrack> subtitles;
  final String? selectedAudioId;

  /// `null` : sous-titres désactivés.
  final String? selectedSubtitleId;
}
