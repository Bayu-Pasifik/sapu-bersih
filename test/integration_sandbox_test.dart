import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sapubersih/core/db/database.dart';
import 'package:sapubersih/core/db/providers.dart';
import 'package:sapubersih/core/dev/dev_folder_detector.dart';
import 'package:sapubersih/features/cleanup/cleanup_common.dart';
import 'package:sapubersih/features/dev/dev_controller.dart';
import 'package:sapubersih/features/large/large_controller.dart';
import 'package:sapubersih/features/scan/scan_controller.dart';

/// End-to-end checks against a throw-away sandbox folder (TEST-PLAN section 3).
/// Controllers run for real, including isolates, SQLite and the Recycle Bin.
void main() {
  late Directory sandbox;
  late AppDatabase db;
  late ProviderContainer container;

  File write(String rel, String content, {DateTime? modified}) {
    final f = File('${sandbox.path}\\$rel')..createSync(recursive: true);
    f.writeAsStringSync(content);
    if (modified != null) f.setLastModifiedSync(modified);
    return f;
  }

  Future<void> waitForScan() async {
    final done = Completer<void>();
    final sub = container.listen(scanControllerProvider, (_, next) {
      if (next.phase == ScanPhase.done || next.phase == ScanPhase.failed) {
        if (!done.isCompleted) done.complete();
      }
    }, fireImmediately: true);
    await done.future.timeout(const Duration(seconds: 60));
    sub.close();
  }

  setUp(() {
    sandbox = Directory.systemTemp.createTempSync('sapu_sandbox_');
    db = AppDatabase.inMemory();
    container = ProviderContainer(overrides: [databaseProvider.overrideWithValue(db)]);

    write('docs\\a.txt', 'same content here',
        modified: DateTime.now().subtract(const Duration(days: 5)));
    write('docs\\copy\\a-copy.txt', 'same content here');
    write('docs\\unique.txt', 'only one of me');
    write('app\\package.json', '{}');
    write('app\\node_modules\\dep\\index.js', 'x' * 500);
    write('big\\movie.mkv', 'v' * 20000);
  });

  tearDown(() {
    container.dispose();
    db.close();
    if (sandbox.existsSync()) sandbox.deleteSync(recursive: true);
  });

  test('scan finds exactly the planted duplicate and caches hashes', () async {
    final ctl = container.read(scanControllerProvider.notifier);
    ctl.addRoot(sandbox.path);
    ctl.start();
    await waitForScan();

    final s = container.read(scanControllerProvider);
    expect(s.phase, ScanPhase.done);
    expect(s.groups, hasLength(1));
    expect(s.groups.single.files, hasLength(2));
    expect(s.files.length, greaterThanOrEqualTo(6));
    expect(db.cacheCount, greaterThan(0));

    // The tree used by the treemap and the large files list see the same data.
    expect(container.read(folderTreeProvider)!.size, greaterThan(20000));
    expect(container.read(topFilesProvider).first.name, 'movie.mkv');
  });

  test('simulation changes nothing on disk but is recorded in history', () async {
    final ctl = container.read(scanControllerProvider.notifier);
    ctl.addRoot(sandbox.path);
    ctl.start();
    await waitForScan();
    ctl.autoSelect(KeepStrategy.newest);
    final before = sandbox.listSync(recursive: true).length;

    expect(container.read(simulateProvider), isTrue); // simulation is the default
    final report = await ctl.runClean();

    expect(report.touchedDisk, isFalse);
    expect(report.processed, hasLength(1));
    expect(sandbox.listSync(recursive: true).length, before);
    expect(db.listSessions().single.isSimulation, isTrue);
  });

  test('real clean sends the older copy to the Recycle Bin and keeps the newest',
      () async {
    final ctl = container.read(scanControllerProvider.notifier);
    ctl.addRoot(sandbox.path);
    ctl.start();
    await waitForScan();
    ctl.autoSelect(KeepStrategy.newest);

    container.read(simulateProvider.notifier).set(false);
    final report = await ctl.runClean();

    expect(report.failed, isEmpty);
    expect(report.processed, hasLength(1));
    // 'a-copy.txt' was modified later, so the older 'a.txt' is the one removed.
    expect(File('${sandbox.path}\\docs\\a.txt').existsSync(), isFalse);
    expect(File('${sandbox.path}\\docs\\copy\\a-copy.txt').existsSync(), isTrue);
    expect(File('${sandbox.path}\\docs\\unique.txt').existsSync(), isTrue);
    expect(container.read(scanControllerProvider).groups, isEmpty);

    final session = db.listSessions().single;
    expect(session.isSimulation, isFalse);
    expect(db.sessionItems(session.id).single.deleted, isTrue);
  });

  test('a group can never be emptied: toggling the last copy is refused', () async {
    final ctl = container.read(scanControllerProvider.notifier);
    ctl.addRoot(sandbox.path);
    ctl.start();
    await waitForScan();

    final group = container.read(scanControllerProvider).groups.single;
    expect(ctl.toggle(group, group.files[0]), isTrue);
    expect(ctl.toggle(group, group.files[1]), isFalse);
    expect(container.read(scanControllerProvider).selected, hasLength(1));
  });

  test('second scan reuses the hash cache and gives the same result', () async {
    final ctl = container.read(scanControllerProvider.notifier);
    ctl.addRoot(sandbox.path);
    ctl.start();
    await waitForScan();
    final cached = db.cacheCount;
    final firstGroups = container.read(scanControllerProvider).groups.length;

    ctl.reset();
    ctl.addRoot(sandbox.path);
    ctl.start();
    await waitForScan();

    expect(db.cacheCount, cached);
    expect(container.read(scanControllerProvider).groups.length, firstGroups);
  });

  test('dev folders: finds node_modules and cleaning simulation keeps it', () async {
    final dev = container.read(devControllerProvider.notifier);
    dev.removeRoot(r'D:\Coding'); // default root on the developer machine
    dev.addRoot(sandbox.path);
    await dev.scan();

    final state = container.read(devControllerProvider);
    final nm = state.folders.singleWhere((f) => f.path.endsWith('node_modules'));
    expect(nm.status, DevStatus.safe);
    expect(nm.size, 500);

    dev.toggle(nm);
    final report = await dev.runClean(); // simulation
    expect(report.processed, hasLength(1));
    expect(Directory(nm.path).existsSync(), isTrue);
  });

  test('exclusions keep a folder out of every scan', () async {
    container.read(exclusionsProvider.notifier).add('${sandbox.path}\\docs');
    final ctl = container.read(scanControllerProvider.notifier);
    ctl.addRoot(sandbox.path);
    ctl.start();
    await waitForScan();
    expect(container.read(scanControllerProvider).groups, isEmpty);
  });
}
