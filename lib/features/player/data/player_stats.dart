/// Mesures d'une lecture en cours, affichées par la version d'essai TV
/// (T12, ADR 0035).
final class PlayerStats {
  const PlayerStats({
    required this.engine,
    this.decoder,
    this.width,
    this.height,
    this.fps,
    this.dropped,
    this.buffer,
    this.memoryMb,
  });

  final String engine;
  final String? decoder;
  final int? width;
  final int? height;
  final double? fps;

  /// Images perdues depuis l'ouverture du flux.
  final int? dropped;
  final Duration? buffer;

  /// Mémoire de toute l'app.
  final int? memoryMb;

  PlayerStats withMemory(int? memoryMb) => PlayerStats(
    engine: engine,
    decoder: decoder,
    width: width,
    height: height,
    fps: fps,
    dropped: dropped,
    buffer: buffer,
    memoryMb: memoryMb,
  );
}
