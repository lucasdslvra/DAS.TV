/// Version `X.Y.Z[-suffixe][+build]` (semver), avec ou sans `v` devant
/// (tags des releases, US17).
///
/// Ordre semver : `1.0.0-rc3` < `1.0.0` < `1.0.1` ; le numéro de build
/// (`+2`) est ignoré.
final class AppVersion implements Comparable<AppVersion> {
  const AppVersion(
    this.major,
    this.minor,
    this.patch, [
    this.prerelease = const [],
  ]);

  /// Version lue dans [text] (`1.2.3`, `v1.2.3`, `1.2.3-rc.1+4`) ; `null` si
  /// elle n'en est pas une.
  static AppVersion? tryParse(String text) {
    final match = _pattern.firstMatch(text.trim());
    if (match == null) return null;
    final suffix = match.group(4);
    return AppVersion(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
      suffix == null ? const [] : suffix.split('.'),
    );
  }

  /// Version lue dans [text] ; lève une [FormatException] si elle n'en est
  /// pas une.
  static AppVersion parse(String text) =>
      tryParse(text) ??
      (throw FormatException('Version invalide', text.trim()));

  static final RegExp _pattern = RegExp(
    r'^v?(0|[1-9]\d{0,8})\.(0|[1-9]\d{0,8})\.(0|[1-9]\d{0,8})'
    r'(?:-([0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*))?'
    r'(?:\+[0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*)?$',
  );

  final int major;
  final int minor;
  final int patch;

  /// Identifiants du suffixe (`rc3`, ou `rc` et `1` pour `rc.1`) ; vide pour
  /// une version finale.
  final List<String> prerelease;

  bool get isPrerelease => prerelease.isNotEmpty;

  @override
  int compareTo(AppVersion other) {
    for (final (a, b) in [
      (major, other.major),
      (minor, other.minor),
      (patch, other.patch),
    ]) {
      if (a != b) return a.compareTo(b);
    }
    // Une version finale passe après ses préversions.
    if (prerelease.isEmpty) return other.prerelease.isEmpty ? 0 : 1;
    if (other.prerelease.isEmpty) return -1;
    for (var i = 0; i < prerelease.length && i < other.prerelease.length; i++) {
      final order = _compareIdentifier(prerelease[i], other.prerelease[i]);
      if (order != 0) return order;
    }
    return prerelease.length.compareTo(other.prerelease.length);
  }

  /// Identifiants numériques comparés en nombres, avant les autres, eux
  /// comparés en ASCII (semver).
  static int _compareIdentifier(String a, String b) {
    final x = int.tryParse(a);
    final y = int.tryParse(b);
    if (x != null && y != null) return x.compareTo(y);
    if (x != null) return -1;
    if (y != null) return 1;
    return a.compareTo(b);
  }

  bool operator >(AppVersion other) => compareTo(other) > 0;

  @override
  bool operator ==(Object other) =>
      other is AppVersion && compareTo(other) == 0;

  @override
  int get hashCode => Object.hash(major, minor, patch, prerelease.join('.'));

  @override
  String toString() => [
    '$major.$minor.$patch',
    if (isPrerelease) '-${prerelease.join('.')}',
  ].join();
}

/// Release publiée sur GitHub (US17).
final class AppRelease {
  const AppRelease({
    required this.tag,
    required this.version,
    required this.pageUrl,
  });

  /// Tag de la release, `vX.Y.Z`.
  final String tag;
  final AppVersion version;

  /// Page de la release, ouverte dans le navigateur.
  final Uri pageUrl;

  @override
  String toString() => 'AppRelease($tag)';
}
