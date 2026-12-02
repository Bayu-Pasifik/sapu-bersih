/// Version of this build. Keep in sync with `version:` in pubspec.yaml
/// (a test fails when they differ).
const String appVersion = '1.0.0';

/// Repository the update check reads releases from.
const String releasesApi =
    'https://api.github.com/repos/Bayu-Pasifik/sapu-bersih/releases/latest';
const String releasesPage = 'https://github.com/Bayu-Pasifik/sapu-bersih/releases';

/// A semantic version such as `1.2.3` or `1.2.3-beta.1`.
class SemVer implements Comparable<SemVer> {
  const SemVer(this.major, this.minor, this.patch, [this.pre = '']);

  final int major, minor, patch;

  /// Pre-release label; empty for a normal release.
  final String pre;

  /// Parses `v1.2.3`, `1.2`, `1.2.3+4` and `1.2.3-rc.1`. Returns null when
  /// the text is not a version.
  static SemVer? tryParse(String text) {
    final m = RegExp(r'^\s*v?(\d+)(?:\.(\d+))?(?:\.(\d+))?(?:-([0-9A-Za-z.\-]+))?(?:\+.*)?\s*$')
        .firstMatch(text);
    if (m == null) return null;
    return SemVer(
      int.parse(m.group(1)!),
      int.parse(m.group(2) ?? '0'),
      int.parse(m.group(3) ?? '0'),
      m.group(4) ?? '',
    );
  }

  @override
  int compareTo(SemVer other) {
    for (final (a, b) in [
      (major, other.major),
      (minor, other.minor),
      (patch, other.patch),
    ]) {
      if (a != b) return a.compareTo(b);
    }
    // A release is newer than any of its pre-releases.
    if (pre.isEmpty && other.pre.isEmpty) return 0;
    if (pre.isEmpty) return 1;
    if (other.pre.isEmpty) return -1;
    return _comparePre(pre, other.pre);
  }

  static int _comparePre(String a, String b) {
    final pa = a.split('.'), pb = b.split('.');
    for (var i = 0; i < pa.length && i < pb.length; i++) {
      final na = int.tryParse(pa[i]), nb = int.tryParse(pb[i]);
      final c = (na != null && nb != null)
          ? na.compareTo(nb)
          : (na != null ? -1 : (nb != null ? 1 : pa[i].compareTo(pb[i])));
      if (c != 0) return c;
    }
    return pa.length.compareTo(pb.length);
  }

  bool operator >(SemVer o) => compareTo(o) > 0;

  @override
  bool operator ==(Object other) => other is SemVer && compareTo(other) == 0;

  @override
  int get hashCode => Object.hash(major, minor, patch, pre);

  @override
  String toString() => '$major.$minor.$patch${pre.isEmpty ? '' : '-$pre'}';
}
