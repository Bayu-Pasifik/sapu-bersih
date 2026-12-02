import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sapubersih/core/scanner/duplicate_finder.dart';
import 'package:sapubersih/core/scanner/hasher.dart';
import 'package:sapubersih/core/scanner/models.dart';
import 'package:sapubersih/core/scanner/scan_worker.dart';
import 'package:sapubersih/core/scanner/walker.dart';

void main() {
  late Directory tmp;

  setUp(() => tmp = Directory.systemTemp.createTempSync('sapu_test_'));
  tearDown(() => tmp.deleteSync(recursive: true));

  File write(String rel, List<int> bytes) {
    final f = File('${tmp.path}\\$rel')..createSync(recursive: true);
    f.writeAsBytesSync(bytes);
    return f;
  }

  FileEntry entry(File f) {
    final st = f.statSync();
    return FileEntry(
        path: f.path, size: st.size, mtime: st.modified.millisecondsSinceEpoch);
  }

  group('hasher', () {
    test('same content gives the same hash, different gives different', () async {
      final a = entry(write('a.bin', List.filled(1000, 7)));
      final b = entry(write('b.bin', List.filled(1000, 7)));
      final c = entry(write('c.bin', List.filled(1000, 8)));
      const h = FsHasher();
      expect(await h.full(a), await h.full(b));
      expect(await h.full(a), isNot(await h.full(c)));
      expect(await h.partial(a), await h.partial(b));
    });

    test('partial hash is equal when only the middle differs, full hash is not',
        () async {
      final base = List<int>.filled(partialChunk * 3, 1);
      final other = List<int>.of(base)..[partialChunk + 10] = 9;
      final a = entry(write('a.bin', base));
      final b = entry(write('b.bin', other));
      const h = FsHasher();
      expect(await h.partial(a), await h.partial(b));
      expect(await h.full(a), isNot(await h.full(b)));
    });

    test('streams large files without error', () async {
      final big = entry(write('big.bin', List.filled(5 * 1024 * 1024, 3)));
      expect(await const FsHasher().full(big), isNotEmpty);
    });
  });

  group('DuplicateFinder', () {
    test('finds identical files', () async {
      final a = entry(write('a.txt', 'hello world'.codeUnits));
      final b = entry(write('sub\\b.txt', 'hello world'.codeUnits));
      final c = entry(write('c.txt', 'different!!'.codeUnits)); // same size
      final r = await const DuplicateFinder().find([a, b, c]);
      expect(r.groups, hasLength(1));
      expect(r.groups.single.files.map((e) => e.path), containsAll([a.path, b.path]));
      expect(r.groups.single.wastedBytes, a.size);
    });

    test('ignores empty files', () async {
      final a = entry(write('a.txt', []));
      final b = entry(write('b.txt', []));
      final r = await const DuplicateFinder().find([a, b]);
      expect(r.groups, isEmpty);
    });

    test('same size, same first/last bytes but different middle is not a duplicate',
        () async {
      final base = List<int>.filled(partialChunk * 3, 1);
      final other = List<int>.of(base)..[partialChunk + 5] = 2;
      final a = entry(write('a.bin', base));
      final b = entry(write('b.bin', other));
      final r = await const DuplicateFinder().find([a, b]);
      expect(r.groups, isEmpty);
    });

    test('reuses cache and invalidates when file changes', () async {
      final f1 = write('a.txt', 'same content'.codeUnits);
      final f2 = write('b.txt', 'same content'.codeUnits);
      final e1 = entry(f1), e2 = entry(f2);
      final first = await const DuplicateFinder().find([e1, e2]);
      expect(first.newHashes, hasLength(2));

      final second =
          await const DuplicateFinder().find([e1, e2], cache: first.newHashes);
      expect(second.newHashes, isEmpty);
      expect(second.groups, hasLength(1));

      f2.writeAsStringSync('changed!!!!!');
      f2.setLastModifiedSync(DateTime.now().add(const Duration(seconds: 5)));
      final e2b = entry(f2);
      final third = await const DuplicateFinder()
          .find([e1, e2b], cache: first.newHashes);
      expect(third.groups, isEmpty);
    });

    test('unreadable file is reported, not thrown', () async {
      final a = entry(write('a.txt', 'abc'.codeUnits));
      final ghost = FileEntry(path: '${tmp.path}\\gone.txt', size: a.size, mtime: 0);
      final r = await const DuplicateFinder().find([a, ghost]);
      expect(r.errors, contains(ghost.path));
    });

    test('cancel stops early', () async {
      final a = entry(write('a.txt', 'abc'.codeUnits));
      final b = entry(write('b.txt', 'abc'.codeUnits));
      final r = await const DuplicateFinder().find([a, b], isCancelled: () => true);
      expect(r.cancelled, isTrue);
      expect(r.groups, isEmpty);
    });
  });

  group('walkFolders', () {
    test('collects files recursively and respects minSize', () async {
      write('a.txt', [1, 2, 3]);
      write('x\\y\\b.txt', [1]);
      write('x\\empty.txt', []);
      final r = await walkFolders([tmp.path]);
      expect(r.files, hasLength(2));
      final big = await walkFolders([tmp.path], minSize: 2);
      expect(big.files, hasLength(1));
    });

    test('skips blocked roots and reports them', () async {
      final r = await walkFolders([r'C:\Windows']);
      expect(r.files, isEmpty);
      expect(r.skippedPaths, contains(r'C:\Windows'));
    });

    test('missing folder does not throw', () async {
      final r = await walkFolders(['${tmp.path}\\nope']);
      expect(r.files, isEmpty);
      expect(r.skippedPaths, hasLength(1));
    });
  });

  test('startScan runs in an isolate and returns duplicates', () async {
    write('a.txt', 'dup data here'.codeUnits);
    write('d\\b.txt', 'dup data here'.codeUnits);
    final handle = startScan(ScanRequest(roots: [tmp.path]));
    final events = await handle.events.toList();
    final done = events.whereType<ScanDone>().single;
    expect(done.result.groups, hasLength(1));
    expect(done.cancelled, isFalse);
  });
}
