import 'package:flutter_test/flutter_test.dart';
import 'package:sapubersih/core/cleaner/cleaner_service.dart';
import 'package:sapubersih/core/db/database.dart';
import 'package:sapubersih/core/scanner/models.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  test('migration sets schema version once', () {
    expect(db.version, AppDatabase.schemaVersion);
  });

  group('hash cache', () {
    test('saves, loads by root prefix and upserts', () {
      db.saveHashes({
        r'D:\Coding\a.txt': const CachedHash(size: 1, mtime: 2, partial: 'p1'),
        r'D:\Coding\sub\b.txt': const CachedHash(size: 3, mtime: 4, partial: 'p2', full: 'f2'),
        r'E:\Other\c.txt': const CachedHash(size: 5, mtime: 6, partial: 'p3'),
      });
      final loaded = db.loadHashCache([r'D:\Coding']);
      expect(loaded.keys, unorderedEquals([r'D:\Coding\a.txt', r'D:\Coding\sub\b.txt']));
      expect(loaded[r'D:\Coding\sub\b.txt']!.full, 'f2');

      db.saveHashes({
        r'D:\Coding\a.txt': const CachedHash(size: 9, mtime: 9, partial: 'new', full: 'nf'),
      });
      final again = db.loadHashCache([r'D:\Coding']);
      expect(again[r'D:\Coding\a.txt']!.partial, 'new');
      expect(db.cacheCount, 3);
    });

    test('prefix does not leak into sibling folders or treat % and _ as wildcards', () {
      db.saveHashes({
        r'D:\Coding2\x.txt': const CachedHash(size: 1, mtime: 1),
        r'D:\a_b\x.txt': const CachedHash(size: 1, mtime: 1),
        r'D:\aXb\x.txt': const CachedHash(size: 1, mtime: 1),
      });
      expect(db.loadHashCache([r'D:\Coding']), isEmpty);
      expect(db.loadHashCache([r'D:\a_b']).keys, [r'D:\a_b\x.txt']);
    });

    test('clear empties the cache', () {
      db.saveHashes({r'D:\a': const CachedHash(size: 1, mtime: 1)});
      db.clearHashCache();
      expect(db.cacheCount, 0);
    });
  });

  group('history', () {
    CleanItem item(String p, int size) =>
        CleanItem(path: p, size: size, category: ItemCategory.duplicate);

    test('records sessions with items and lists newest first', () {
      final first = db.recordSession(
        CleanReport(
            mode: CleanMode.clean,
            processed: [item('a', 10), item('b', 20)],
            blocked: const [],
            failed: [item('c', 5)]),
        now: DateTime(2026, 1, 1),
      );
      db.recordSession(
        CleanReport(
            mode: CleanMode.simulate,
            processed: [item('z', 7)],
            blocked: const [],
            failed: const []),
        now: DateTime(2026, 2, 1),
      );
      final list = db.listSessions();
      expect(list, hasLength(2));
      expect(list.first.isSimulation, isTrue);
      expect(list.last.filesCount, 2);
      expect(list.last.bytesFreed, 30);

      final items = db.sessionItems(first!);
      expect(items.map((i) => i.path), ['b', 'a', 'c']); // by size desc
      expect(items.where((i) => i.deleted), hasLength(2)); // failed one is not deleted
    });

    test('empty runs are not recorded; history can be cleared', () {
      expect(
          db.recordSession(const CleanReport(
              mode: CleanMode.clean, processed: [], blocked: [], failed: [])),
          isNull);
      db.recordSession(CleanReport(
          mode: CleanMode.clean,
          processed: [item('a', 1)],
          blocked: const [],
          failed: const []));
      db.clearHistory();
      expect(db.listSessions(), isEmpty);
    });
  });

  test('exclusions are unique and removable', () {
    db.addExclusion(r'D:\Foto');
    db.addExclusion(r'D:\Foto');
    db.addExclusion(r'D:\Arsip');
    expect(db.exclusions(), [r'D:\Arsip', r'D:\Foto']);
    db.removeExclusion(r'D:\Foto');
    expect(db.exclusions(), [r'D:\Arsip']);
  });

  test('settings upsert and read back', () {
    expect(db.getSetting('lang'), isNull);
    db.setSetting('lang', 'id');
    db.setSetting('lang', 'en');
    expect(db.getSetting('lang'), 'en');
    expect(db.allSettings(), {'lang': 'en'});
  });
}
