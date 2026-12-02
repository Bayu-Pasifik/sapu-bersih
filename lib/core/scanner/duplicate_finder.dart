import 'hasher.dart';
import 'models.dart';

typedef FindProgress = void Function(String stage, int done, int total);

/// Finds byte-identical files using staged hashing:
/// size, then partial hash, then full hash.
class DuplicateFinder {
  const DuplicateFinder({this.hasher = const FsHasher()});

  final FileHasher hasher;

  Future<FindResult> find(
    List<FileEntry> entries, {
    Map<String, CachedHash> cache = const {},
    FindProgress? onProgress,
    bool Function()? isCancelled,
  }) async {
    final newHashes = <String, CachedHash>{};
    final errors = <String>[];
    var cancelled = false;

    CachedHash? cachedFor(FileEntry e) {
      final c = newHashes[e.path] ?? cache[e.path];
      return (c != null && c.matches(e)) ? c : null;
    }

    // Stage 1: group by size, drop singletons and empty files.
    final bySize = <int, List<FileEntry>>{};
    for (final e in entries) {
      if (e.size <= 0) continue;
      (bySize[e.size] ??= []).add(e);
    }
    final sizeGroups = bySize.values.where((g) => g.length > 1).toList();

    // Stage 2: partial hash.
    final partialGroups = <List<FileEntry>>[];
    final partialTotal = sizeGroups.fold<int>(0, (a, g) => a + g.length);
    var partialDone = 0;
    for (final group in sizeGroups) {
      final byPartial = <String, List<FileEntry>>{};
      for (final e in group) {
        if (isCancelled?.call() ?? false) {
          cancelled = true;
          break;
        }
        try {
          var c = cachedFor(e);
          var h = c?.partial;
          if (h == null) {
            h = await hasher.partial(e);
            newHashes[e.path] = (c ??
                    CachedHash(size: e.size, mtime: e.mtime))
                .copyWith(partial: h);
          }
          (byPartial[h] ??= []).add(e);
        } on Exception {
          errors.add(e.path);
        }
        onProgress?.call('partial', ++partialDone, partialTotal);
      }
      if (cancelled) break;
      partialGroups.addAll(byPartial.values.where((g) => g.length > 1));
    }

    // Stage 3: full hash.
    final groups = <DuplicateGroup>[];
    if (!cancelled) {
      final fullTotal = partialGroups.fold<int>(0, (a, g) => a + g.length);
      var fullDone = 0;
      for (final group in partialGroups) {
        final byFull = <String, List<FileEntry>>{};
        for (final e in group) {
          if (isCancelled?.call() ?? false) {
            cancelled = true;
            break;
          }
          try {
            final c = cachedFor(e);
            var h = c?.full;
            if (h == null) {
              h = await hasher.full(e);
              newHashes[e.path] = (c ?? CachedHash(size: e.size, mtime: e.mtime))
                  .copyWith(full: h);
            }
            (byFull[h] ??= []).add(e);
          } on Exception {
            errors.add(e.path);
          }
          onProgress?.call('full', ++fullDone, fullTotal);
        }
        if (cancelled) break;
        for (final entry in byFull.entries) {
          if (entry.value.length > 1) {
            groups.add(DuplicateGroup(
              hash: entry.key,
              size: entry.value.first.size,
              files: entry.value,
            ));
          }
        }
      }
    }

    groups.sort((a, b) => b.wastedBytes.compareTo(a.wastedBytes));
    return FindResult(
      groups: groups,
      newHashes: newHashes,
      errors: errors,
      cancelled: cancelled,
    );
  }
}
