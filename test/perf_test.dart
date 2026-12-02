@Tags(['perf'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sapubersih/core/scanner/duplicate_finder.dart';
import 'package:sapubersih/core/scanner/large_files.dart';
import 'package:sapubersih/core/scanner/walker.dart';

/// Run with: flutter test --run-skipped --tags perf
void main() {
  test('100,000 small files: walk under 30 s, whole duplicate scan under 60 s',
      () async {
    final tmp = Directory.systemTemp.createTempSync('sapu_perf_');
    addTearDown(() => tmp.deleteSync(recursive: true));

    const folders = 200, perFolder = 500; // 100,000 files
    final payloads = [for (var i = 0; i < 50; i++) List<int>.filled(64 + i, i)];
    for (var d = 0; d < folders; d++) {
      final dir = Directory('${tmp.path}\\d$d')..createSync();
      for (var f = 0; f < perFolder; f++) {
        File('${dir.path}\\f$f.bin')
            .writeAsBytesSync(payloads[(d + f) % payloads.length]);
      }
    }

    final walkWatch = Stopwatch()..start();
    final walk = await walkFolders([tmp.path]);
    walkWatch.stop();
    // ignore: avoid_print
    print('walk: ${walk.files.length} files in ${walkWatch.elapsedMilliseconds} ms');
    expect(walk.files.length, folders * perFolder);
    expect(walkWatch.elapsed, lessThan(const Duration(seconds: 30)));

    final findWatch = Stopwatch()..start();
    final found = await const DuplicateFinder().find(walk.files);
    findWatch.stop();
    // ignore: avoid_print
    print('find: ${found.groups.length} groups in ${findWatch.elapsedMilliseconds} ms');
    expect(found.groups, isNotEmpty);
    expect(walkWatch.elapsed + findWatch.elapsed,
        lessThan(const Duration(seconds: 60)));

    final treeWatch = Stopwatch()..start();
    final tree = buildFolderTree(walk.files, [tmp.path]);
    treeWatch.stop();
    // ignore: avoid_print
    print('tree: ${tree.fileCount} files in ${treeWatch.elapsedMilliseconds} ms');
    expect(treeWatch.elapsed, lessThan(const Duration(seconds: 10)));
  }, timeout: const Timeout(Duration(minutes: 5)));
}
