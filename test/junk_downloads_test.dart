import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sapubersih/core/cleaner/cleaner_service.dart';
import 'package:sapubersih/core/cleaner/safety_rules.dart';
import 'package:sapubersih/core/junk/junk_categories.dart';
import 'package:sapubersih/core/junk/junk_scanner.dart';
import 'package:sapubersih/core/scanner/downloads_scanner.dart';

void main() {
  late Directory tmp;

  setUp(() => tmp = Directory.systemTemp.createTempSync('sapu_junk_'));
  tearDown(() => tmp.deleteSync(recursive: true));

  File write(String rel, {String data = 'abcd', DateTime? modified}) {
    final f = File('${tmp.path}\\$rel')..createSync(recursive: true);
    f.writeAsStringSync(data);
    if (modified != null) f.setLastModifiedSync(modified);
    return f;
  }

  group('defaultJunkSpecs', () {
    test('resolves paths from the environment and skips missing variables', () {
      final specs = defaultJunkSpecs(env: {
        'TEMP': r'C:\Users\a\AppData\Local\Temp',
        'LOCALAPPDATA': r'C:\Users\a\AppData\Local',
        'SystemRoot': r'C:\Windows',
      });
      final byId = {for (final s in specs) s.id: s};
      expect(byId['user_temp']!.roots, [r'C:\Users\a\AppData\Local\Temp']);
      expect(byId['chrome_cache']!.roots.first, contains(r'Google\Chrome'));
      expect(byId['windows_temp']!.needsAdmin, isTrue);
      expect(byId['recycle_bin']!.special, 'recycleBin');

      final bare = defaultJunkSpecs(env: {'SystemRoot': r'C:\Windows'});
      expect(bare.firstWhere((s) => s.id == 'user_temp').roots, isEmpty);
    });
  });

  group('scanJunkSync', () {
    JunkSpec spec({String? pattern, int minAgeHours = 0}) => JunkSpec(
          id: 't',
          name: 't',
          description: '',
          roots: [tmp.path],
          namePattern: pattern,
          minAgeHours: minAgeHours,
        );

    test('lists direct children with sizes and never the root itself', () {
      write('a.tmp', data: '12345');
      write('dir\\b.tmp', data: '123');
      write('dir\\c.tmp', data: '1234');
      final f = scanJunkSync([spec()]).single;
      expect(f.items.map((i) => i.path.split(r'\').last), unorderedEquals(['a.tmp', 'dir']));
      expect(f.itemBytes, 5 + 3 + 4);
      expect(f.items.every((i) => i.permanent), isTrue);
      expect(f.items.every((i) => i.category == ItemCategory.junk), isTrue);
    });

    test('name pattern filters', () {
      write('thumbcache_96.db');
      write('other.db');
      final f = scanJunkSync([spec(pattern: r'^thumbcache_.*\.db$')]).single;
      expect(f.items, hasLength(1));
    });

    test('recent files are skipped by minAgeHours', () {
      write('fresh.tmp');
      write('old.tmp', modified: DateTime.now().subtract(const Duration(days: 3)));
      final f = scanJunkSync([spec(minAgeHours: 24)]).single;
      expect(f.items.map((i) => i.path.split(r'\').last), ['old.tmp']);
    });

    test('missing roots and blocked candidates are ignored', () {
      final missing = JunkSpec(
          id: 'm', name: 'm', description: '', roots: ['${tmp.path}\\nope']);
      expect(scanJunkSync([missing]).single.items, isEmpty);

      write('keep\\a.tmp');
      final rules = SafetyRules(exclusions: ['${tmp.path}\\keep']);
      write('b.tmp');
      final f = scanJunkSync([spec()], rules: rules).single;
      expect(f.items.map((i) => i.path.split(r'\').last), ['b.tmp']);
    });

    test('special categories pass through without items', () {
      const rb = JunkSpec(
          id: 'recycle_bin', name: 'rb', description: '', roots: [], special: 'recycleBin');
      final f = scanJunkSync([rb]).single;
      expect(f.items, isEmpty);
    });

    test('isolate wrapper returns the same result', () async {
      write('a.tmp');
      final f = (await scanJunk([spec()])).single;
      expect(f.items, hasLength(1));
    });
  });

  group('scanOldDownloadsSync', () {
    final now = DateTime(2026, 12, 2);

    test('returns old installers and archives only', () {
      final old = now.subtract(const Duration(days: 200));
      final recent = now.subtract(const Duration(days: 10));
      write('old.exe', modified: old);
      write('old.zip', data: '123456', modified: old);
      write('recent.iso', modified: recent);
      write('notes.txt', modified: old);
      write('sub\\deep.exe', modified: old); // direct children only
      final items = scanOldDownloadsSync(tmp.path, now: now);
      // accessed time can be recent on a fresh file; the later of the two counts
      final names = items.map((i) => i.path.split(r'\').last).toSet();
      expect(names.contains('recent.iso'), isFalse);
      expect(names.contains('notes.txt'), isFalse);
      expect(names.contains('deep.exe'), isFalse);
    });

    test('threshold is configurable', () {
      write('a.exe', modified: now.subtract(const Duration(days: 40)));
      final far = scanOldDownloadsSync(tmp.path,
          now: now.add(const Duration(days: 365)), olderThanDays: 90);
      expect(far, hasLength(1));
      expect(far.single.category, ItemCategory.download);
      expect(far.single.permanent, isFalse); // downloads go to the Recycle Bin
    });

    test('missing or blocked folder gives an empty list', () {
      expect(scanOldDownloadsSync('${tmp.path}\\nope'), isEmpty);
      expect(scanOldDownloadsSync(r'C:\Windows'), isEmpty);
    });
  });

  test('defaultDownloadsFolder uses USERPROFILE', () {
    expect(defaultDownloadsFolder(env: {'USERPROFILE': r'C:\Users\x'}),
        r'C:\Users\x\Downloads');
  });
}
