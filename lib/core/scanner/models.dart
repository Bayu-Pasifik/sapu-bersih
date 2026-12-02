/// A file found while walking the disk.
class FileEntry {
  const FileEntry({
    required this.path,
    required this.size,
    required this.mtime,
  });

  final String path;
  final int size;

  /// Last modified, milliseconds since epoch.
  final int mtime;

  String get name {
    final i = path.lastIndexOf(r'\');
    return i < 0 ? path : path.substring(i + 1);
  }

  String get folder {
    final i = path.lastIndexOf(r'\');
    return i < 0 ? '' : path.substring(0, i);
  }

  @override
  String toString() => 'FileEntry($path, $size)';
}

/// Hash cache entry. Valid only while [size] and [mtime] still match.
class CachedHash {
  const CachedHash({
    required this.size,
    required this.mtime,
    this.partial,
    this.full,
  });

  final int size;
  final int mtime;
  final String? partial;
  final String? full;

  bool matches(FileEntry e) => e.size == size && e.mtime == mtime;

  CachedHash copyWith({String? partial, String? full}) => CachedHash(
        size: size,
        mtime: mtime,
        partial: partial ?? this.partial,
        full: full ?? this.full,
      );
}

/// A set of byte-identical files.
class DuplicateGroup {
  const DuplicateGroup({
    required this.hash,
    required this.size,
    required this.files,
  });

  final String hash;
  final int size;
  final List<FileEntry> files;

  /// Space that would be freed by keeping only one copy.
  int get wastedBytes => size * (files.length - 1);
}

/// Outcome of walking folders.
class WalkResult {
  const WalkResult({
    required this.files,
    required this.skippedPaths,
    required this.cancelled,
  });

  final List<FileEntry> files;

  /// Folders or files that could not be read (access denied, locked, ...).
  final List<String> skippedPaths;
  final bool cancelled;
}

/// Outcome of duplicate detection.
class FindResult {
  const FindResult({
    required this.groups,
    required this.newHashes,
    required this.errors,
    required this.cancelled,
  });

  final List<DuplicateGroup> groups;

  /// Hashes computed in this run; the caller can persist them.
  final Map<String, CachedHash> newHashes;
  final List<String> errors;
  final bool cancelled;

  int get wastedBytes => groups.fold(0, (a, g) => a + g.wastedBytes);
}
