import 'hasher.dart';
import 'models.dart';

typedef FindProgress = void Function(String stage, int done, int total);

/// Runs [action] over [items] with at most [limit] running at once.
Future<void> forEachLimited<T>(
  List<T> items,
  int limit,
  Future<void> Function(T item) action, {
  bool Function()? isCancelled,
}) async {
  var next = 0;
  Future<void> worker() async {
    while (true) {
      if (isCancelled?.call() ?? false) return;
      final i = next++;
      if (i >= items.length) return;
      await action(items[i]);
    }
  }

  await Future.wait([for (var i = 0; i < limit && i < items.length; i++) worker()]);
}

/// Finds byte-identical files using staged hashing:
/// size, then partial hash, then full hash.
///
/// Files up to two partial chunks are fully covered by the partial hash, so
/// they skip the third stage. Hashing runs [concurrency] files at a time.
class DuplicateFinder {
  const DuplicateFinder({this.hasher = const FsHasher(), this.concurrency = 8});

  final FileHasher hasher;
  final int concurrency;

  Future<FindResult> find(
    List<FileEntry> entries, {
    Map<String, CachedHash> cache = const {},
    FindProgress? onProgress,
    bool Function()? isCancelled,
  }) async {
    final newHashes = <String, CachedHash>{};
    final errors = <String>[];

    CachedHash? cachedFor(FileEntry e) {
      final c = newHashes[e.path] ?? cache[e.path];
      return (c != null && c.matches(e)) ? c : null;
    }

    bool cancelled() => isCancelled?.call() ?? false;

    // Stage 1: group by size, drop singletons and empty files.
    final bySize = <int, List<FileEntry>>{};
    for (final e in entries) {
      if (e.size <= 0) continue;
      (bySize[e.size] ??= []).add(e);
    }
    final candidates = [
      for (final g in bySize.values)
        if (g.length > 1) ...g,
    ];

    // Stage 2: partial hash.
    final partialOf = <String, String>{};
    var done = 0;
    await forEachLimited<FileEntry>(candidates, concurrency, (e) async {
      try {
        final c = cachedFor(e);
        var h = c?.partial;
        if (h == null) {
          h = await hasher.partial(e);
          newHashes[e.path] =
              (c ?? CachedHash(size: e.size, mtime: e.mtime)).copyWith(partial: h);
        }
        partialOf[e.path] = h;
      } on Exception {
        errors.add(e.path);
      }
      onProgress?.call('partial', ++done, candidates.length);
    }, isCancelled: isCancelled);
    if (cancelled()) return _result(const [], newHashes, errors, true);

    final byPartial = <String, List<FileEntry>>{};
    for (final e in candidates) {
      final h = partialOf[e.path];
      if (h != null) (byPartial['${e.size}|$h'] ??= []).add(e);
    }
    final partialGroups = byPartial.values.where((g) => g.length > 1).toList();

    // Stage 3: full hash, skipped for files the partial hash already covers.
    final fullOf = <String, String>{};
    final needFull = <FileEntry>[];
    for (final g in partialGroups) {
      for (final e in g) {
        if (e.size <= partialChunk * 2) {
          fullOf[e.path] = 'p:${partialOf[e.path]}';
        } else {
          needFull.add(e);
        }
      }
    }
    done = 0;
    await forEachLimited<FileEntry>(needFull, concurrency, (e) async {
      try {
        final c = cachedFor(e);
        var h = c?.full;
        if (h == null) {
          h = await hasher.full(e);
          newHashes[e.path] =
              (c ?? CachedHash(size: e.size, mtime: e.mtime)).copyWith(full: h);
        }
        fullOf[e.path] = h;
      } on Exception {
        errors.add(e.path);
      }
      onProgress?.call('full', ++done, needFull.length);
    }, isCancelled: isCancelled);
    if (cancelled()) return _result(const [], newHashes, errors, true);

    final groups = <DuplicateGroup>[];
    for (final g in partialGroups) {
      final byFull = <String, List<FileEntry>>{};
      for (final e in g) {
        final h = fullOf[e.path];
        if (h != null) (byFull[h] ??= []).add(e);
      }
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
    return _result(groups, newHashes, errors, false);
  }

  FindResult _result(List<DuplicateGroup> groups, Map<String, CachedHash> hashes,
      List<String> errors, bool cancelled) {
    final sorted = [...groups]..sort((a, b) => b.wastedBytes.compareTo(a.wastedBytes));
    return FindResult(
        groups: sorted, newHashes: hashes, errors: errors, cancelled: cancelled);
  }
}
